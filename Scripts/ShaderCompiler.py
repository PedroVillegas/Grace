import argparse
import re
import subprocess
from pathlib import Path
from timeit import default_timer as timer


SLANG_EXTENSIONS = {".slang"}
HLSL_EXTENSIONS = {".hlsl"}
GLSL_EXTENSIONS = {
    ".glsl", ".vert", ".vs", ".frag", ".fs", ".comp", ".geom", ".gs",
    ".tesc", ".tese", ".mesh", ".task", ".rgen", ".rmiss", ".rahit",
    ".rchit", ".rint", ".rcall",
}

GRACE_ENTRY_RE = re.compile(r"//\s*grace\s+entry\s+(.+?)(?:, .+)?$")
GRACE_STAGE_RE = re.compile(r"//\s*grace\s+entry\s+[\w]+,\s+([\w]+)")
GRACE_NO_COMPILE_RE = re.compile(r"//\s*grace\s+no_compile")
WINDOWS_PATH_START_RE = re.compile(r"[A-Za-z](?:\\:|:)[/\\]")


def _rule_separator(text):
    """Find the rule colon, excluding Windows drive-letter colons."""
    match = re.search(r":(?=\s)", text)
    return match.start() if match else None


def _slang_dependencies(text):
    """Split Slang prerequisites, decoding Makefile escapes."""
    dependencies = []
    word = []
    i = 0

    while i < len(text):
        char = text[i]

        if char == "\\" and i + 1 < len(text):
            next_char = text[i + 1]

            if next_char == "\\":
                word.append("\\")
                i += 2
            elif next_char.isspace() or next_char == ":":
                word.append(next_char)
                i += 2
            else:
                # An ordinary Windows path separator.
                word.append("\\")
                i += 1
        elif char.isspace():
            if word:
                dependencies.append("".join(word))
                word.clear()
            i += 1
        else:
            word.append(char)
            i += 1

    if word:
        dependencies.append("".join(word))

    return dependencies


def _unescaped_dependencies(text):
    """Split unescaped dependencies at the start of each absolute path."""
    starts = [
        match.start()
        for match in WINDOWS_PATH_START_RE.finditer(text)
        if match.start() == 0 or text[match.start() - 1].isspace()
    ]

    dependencies = []
    for index, start in enumerate(starts):
        end = starts[index + 1] if index + 1 < len(starts) else len(text)
        path = text[start:end].strip()
        if path:
            dependencies.append(path)

    return dependencies


def parse_dependency_file(filename, shader_format):
    text = Path(filename).read_text(encoding="utf-8")
    text = re.sub(r"\\\r?\n", " ", text)

    separator = _rule_separator(text)
    if separator is None:
        return []

    prerequisites = text[separator + 1:].strip()

    if shader_format.lower() == "slang":
        dependencies = _slang_dependencies(prerequisites)
    elif shader_format.lower() in {"glsl", "hlsl"}:
        dependencies = _unescaped_dependencies(prerequisites)
    else:
        raise ValueError(f"Unsupported shader format: {shader_format}")

    # Decode escaped spaces, colons, and backslashes; retain absolute Windows paths.
    result = []
    for path in dependencies:
        path = path.replace(r"\\", "\\").replace(r"\ ", " ").replace(r"\:", ":")
        if re.match(r"^[A-Za-z]:[\\/]", path):
            result.append(path)

    return result


class ShaderCompilationManager:
    def __init__(
        self,
        shaders,
        slangc,
        slangc_args,
        hlslc,
        hlslc_args,
        glslc,
        glslc_args,
        spirv_dir,
    ):
        if not shaders or not spirv_dir:
            raise ValueError("Provide at least one shader and a SPIR-V output directory.")
        if not any((slangc, hlslc, glslc)):
            raise ValueError("Provide at least one compiler: --slangc, --hlslc, or --glslc.")

        self.shaders = shaders
        self.slangc = slangc
        self.slangc_args = slangc_args
        self.hlslc = hlslc
        self.hlslc_args = hlslc_args
        self.glslc = glslc
        self.glslc_args = glslc_args
        self.spirv_dir = Path(spirv_dir)

    def compile(self):
        for shader in self.shaders:
            shader_path = Path(shader)
            extension = shader_path.suffix.lower()
            basename = shader_path.name
            start_time = timer()

            entries = []
            stage_versions = []
            should_compile = True

            with shader_path.open(encoding="utf-8") as source:
                for line in source:
                    entry_match = GRACE_ENTRY_RE.search(line)
                    if entry_match:
                        entries.append(entry_match.group(1))

                    stage_match = GRACE_STAGE_RE.search(line)
                    if stage_match:
                        stage_versions.append(stage_match.group(1))

                    if GRACE_NO_COMPILE_RE.search(line):
                        should_compile = False
                        break

            if not should_compile:
                continue

            if not entries:
                entries = ["main"]

            for index, entry in enumerate(entries):
                output = self.spirv_dir / (
                    f"{basename}.{entry}.spv" if entry != "main" or len(entries) > 1
                    else f"{basename}.spv"
                )

                if not dependencies_modified(output, extension):
                    continue

                if extension in SLANG_EXTENSIONS:
                    compile_slang(
                        self.slangc, self.slangc_args, entry, str(shader_path), str(output)
                    )
                elif extension in GLSL_EXTENSIONS:
                    compile_glsl(
                        self.glslc, self.glslc_args, str(shader_path), str(output)
                    )
                elif extension in HLSL_EXTENSIONS:
                    if index >= len(stage_versions):
                        raise ValueError(
                            f"No stage version found for entry {entry!r} in {shader_path}"
                        )
                    compile_hlsl(
                        self.hlslc, self.hlslc_args, entry, stage_versions[index],
                        str(shader_path), str(output),
                    )
                else:
                    print(f"Unknown shader extension -- {shader_path}")

            elapsed_ms = (timer() - start_time) * 1000
            print(f"Compiled '{basename}' in {elapsed_ms:.1f}ms")


def dependencies_modified(spv, extension):
    spv = Path(spv)
    depfile = Path(f"{spv}.d")

    if not depfile.exists() or not spv.exists():
        return True

    if extension in SLANG_EXTENSIONS:
        shader_format = "slang"
    elif extension in GLSL_EXTENSIONS:
        shader_format = "glsl"
    elif extension in HLSL_EXTENSIONS:
        shader_format = "hlsl"
    else:
        return True

    spv_mtime = spv.stat().st_mtime

    for filename in parse_dependency_file(depfile, shader_format):
        dependency = Path(filename)

        # Don't crash if a dependency was removed or is inaccessible.
        try:
            if dependency.stat().st_mtime > spv_mtime:
                return True
        except OSError:
            return True

    return False


def compile_slang(compiler, extra_args, entry, filepath, outputfile):
    command = [
        compiler, filepath,
        "-target", "spirv",
        "-profile", "spirv_1_6",
        "-g0",
        "-o", outputfile,
        "-entry", entry,
        "-depfile", f"{outputfile}.d",
    ]

    if extra_args:
        command += extra_args[0].rstrip("'").lstrip("'").split(" ~ ")

    subprocess.run(command)


def compile_glsl(compiler, extra_args, filepath, outputfile):
    command = [
        compiler, filepath,
        "-g",
        "-o", outputfile,
        "--target-env=vulkan1.3",
        "-MD",
    ]

    if extra_args:
        command += extra_args[0].rstrip("'").lstrip("'").split(" ~ ")

    subprocess.run(command)


def compile_hlsl(compiler, extra_args, entry, stage_version, filepath, outputfile):
    command = [
        compiler,
        "-spirv",
        "-fspv-target-env=vulkan1.3",
        "-fspv-use-vulkan-memory-model",
        "-T", stage_version,
        "-E", entry,
        "-Fo", outputfile,
        filepath,
    ]

    if extra_args:
        command += extra_args[0].rstrip("'").lstrip("'").split(" ~ ")

    subprocess.run(command)

    command = [
        compiler,
        "-T", stage_version,
        "-E", entry,
        "-MD",
        "-MF", f"{outputfile}.d",
        filepath,
    ]

    subprocess.run(command)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Compile Slang/HLSL/GLSL shaders to SPIR-V"
    )
    parser.add_argument("--shaders", nargs="*", help="Paths to shaders")
    parser.add_argument("--spirv-dir", help="SPIR-V output directory")
    parser.add_argument("--slangc", help="Slang compiler executable")
    parser.add_argument("--slangc-args", nargs="*", help="Extra Slang compiler arguments")
    parser.add_argument("--hlslc", help="HLSL compiler executable")
    parser.add_argument("--hlslc-args", nargs="*", help="Extra HLSL compiler arguments")
    parser.add_argument("--glslc", help="GLSL compiler executable")
    parser.add_argument("--glslc-args", nargs="*", help="Extra GLSL compiler arguments")

    args = parser.parse_args()
    Path(args.spirv_dir).mkdir(parents=True, exist_ok=True)

    manager = ShaderCompilationManager(
        args.shaders,
        args.slangc, args.slangc_args,
        args.hlslc, args.hlslc_args,
        args.glslc, args.glslc_args,
        args.spirv_dir,
    )
    manager.compile()

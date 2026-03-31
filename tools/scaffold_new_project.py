#!/usr/bin/env python3
import argparse
import json
import pathlib
import re
import shutil
import sys


def sanitize_identifier(text: str) -> str:
    name = re.sub(r"[^a-zA-Z0-9_]", "_", text)
    if not name:
        raise ValueError("Identifier is empty after sanitization.")
    if name[0].isdigit():
        name = f"_{name}"
    return name


def copy_template(src_root: pathlib.Path, dst_root: pathlib.Path) -> None:
    ignore = shutil.ignore_patterns(
        "build*",
        ".git",
        ".cursor",
        "__pycache__",
        "*.pyc",
    )
    shutil.copytree(src_root, dst_root, ignore=ignore)


def replace_in_file(path: pathlib.Path, old: str, new: str) -> None:
    content = path.read_text(encoding="utf-8")
    path.write_text(content.replace(old, new), encoding="utf-8")


def discover_dependencies(src_root: pathlib.Path):
    deps = {}
    third_party = src_root / "third_party"
    if not third_party.exists():
        return deps

    for item in sorted(third_party.iterdir()):
        if not item.is_dir():
            continue
        include_dir = item / "include"
        if not include_dir.is_dir():
            continue
        deps[item.name] = {
            "name": item.name,
            "min_cxx": 11,
        }
        version_md = item / "VERSION.md"
        if version_md.exists():
            try:
                text = version_md.read_text(encoding="utf-8")
                match = re.search(r"-\s*cxx:\s*>=\s*(11|14|17|20)", text)
                if match:
                    deps[item.name]["min_cxx"] = int(match.group(1))
            except OSError:
                pass
    return deps


def parse_deps_arg(raw_deps: str, available_deps):
    requested = []
    for token in raw_deps.split(","):
        name = token.strip()
        if not name:
            continue
        if name not in available_deps:
            valid = ", ".join(sorted(available_deps.keys()))
            raise ValueError(f"Unknown dependency '{name}'. Valid values: {valid}")
        requested.append(name)
    # de-duplicate while preserving order
    result = []
    seen = set()
    for name in requested:
        if name in seen:
            continue
        seen.add(name)
        result.append(name)
    return result


def compute_required_standard(selected_deps, available_deps):
    required = 11
    for dep in selected_deps:
        required = max(required, int(available_deps[dep]["min_cxx"]))
    return required


def rewrite_dependencies_cmake(deps_file: pathlib.Path, selected_deps):
    content = deps_file.read_text(encoding="utf-8")
    block_start = "# Dependencies with min-cxx layering:"
    marker = "project_register_dependency("
    idx = content.find(block_start)
    if idx == -1:
        raise ValueError("Could not find dependency block header in Dependencies.cmake")

    prefix = content[:idx]
    old_block = content[idx:]
    compile_lines = []
    for line in old_block.splitlines():
        if line.startswith("target_compile_definitions("):
            compile_lines.append(line)

    mapping = {}
    for match in re.finditer(
        r'project_register_dependency\(\s*([A-Za-z0-9_]+)\s*"\$\{CMAKE_CURRENT_LIST_DIR\}/\.\./third_party/([^/]+)/include"\s*(11|14|17|20)\s*\)',
        old_block,
        flags=re.MULTILINE | re.DOTALL,
    ):
        target_name = match.group(1)
        dep_name = match.group(2)
        min_cxx = match.group(3)
        mapping[dep_name] = (target_name, min_cxx)

    lines = [
        "# Dependencies with min-cxx layering:",
        "# - A higher standard build can always reuse lower standard dependencies.",
    ]
    for dep in selected_deps:
        if dep not in mapping:
            continue
        target_name, min_cxx = mapping[dep]
        lines.extend(
            [
                "project_register_dependency(",
                f"  {target_name}",
                f'  "${{CMAKE_CURRENT_LIST_DIR}}/../third_party/{dep}/include"',
                f"  {min_cxx}",
                ")",
            ]
        )

    for compile_line in compile_lines:
        for dep in selected_deps:
            target_name = mapping.get(dep, ("", ""))[0]
            if target_name and f"({target_name} " in compile_line:
                lines.append(compile_line)
                break

    deps_file.write_text(prefix + "\n".join(lines) + "\n", encoding="utf-8")


def write_selection_manifest(dst_root: pathlib.Path, selected_deps, min_cxx):
    tools_dir = dst_root / "tools"
    tools_dir.mkdir(parents=True, exist_ok=True)
    payload = {
        "selected_deps": selected_deps,
        "recommended_min_cxx": min_cxx,
    }
    (tools_dir / "selected_deps.json").write_text(
        json.dumps(payload, indent=2, ensure_ascii=True) + "\n",
        encoding="utf-8",
    )


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Create a new project from this header-only template."
    )
    parser.add_argument("target_dir", help="Path to create the new project")
    parser.add_argument("--name", required=True, help="CMake project name")
    parser.add_argument(
        "--namespace",
        help="C++ namespace and include subdirectory name (default: sanitized name in lowercase)",
    )
    parser.add_argument(
        "--deps",
        help=(
            "Comma-separated dependency names to keep in new project. "
            "Default keeps all discovered dependencies."
        ),
    )
    args = parser.parse_args()

    src_root = pathlib.Path(__file__).resolve().parent.parent
    dst_root = pathlib.Path(args.target_dir).resolve()
    project_name = sanitize_identifier(args.name)
    namespace = sanitize_identifier(
        args.namespace if args.namespace else project_name.lower()
    )
    available_deps = discover_dependencies(src_root)

    if dst_root.exists():
        print(f"Error: target dir already exists: {dst_root}", file=sys.stderr)
        return 1

    if args.deps:
        try:
            selected_deps = parse_deps_arg(args.deps, available_deps)
        except ValueError as exc:
            print(f"Error: {exc}", file=sys.stderr)
            return 1
    else:
        selected_deps = sorted(available_deps.keys())

    copy_template(src_root, dst_root)

    cmake_file = dst_root / "CMakeLists.txt"
    app_hpp_old = dst_root / "include" / "project" / "app.hpp"
    app_hpp_new_dir = dst_root / "include" / namespace
    app_hpp_new = app_hpp_new_dir / "app.hpp"
    src_main = dst_root / "src" / "main.cpp"
    ex_main = dst_root / "examples" / "hello_header_only" / "main.cpp"

    app_hpp_new_dir.mkdir(parents=True, exist_ok=True)
    shutil.move(str(app_hpp_old), str(app_hpp_new))
    shutil.rmtree(dst_root / "include" / "project")

    replace_in_file(cmake_file, "project(cpp_header_only_template LANGUAGES CXX)", f"project({project_name} LANGUAGES CXX)")
    replace_in_file(app_hpp_new, "namespace project {", f"namespace {namespace} {{")
    replace_in_file(app_hpp_new, "}  // namespace project", f"}}  // namespace {namespace}")
    replace_in_file(src_main, '#include "project/app.hpp"', f'#include "{namespace}/app.hpp"')
    replace_in_file(src_main, "project::build_message()", f"{namespace}::build_message()")
    replace_in_file(ex_main, '#include "project/app.hpp"', f'#include "{namespace}/app.hpp"')
    replace_in_file(ex_main, "project::build_message()", f"{namespace}::build_message()")
    rewrite_dependencies_cmake(dst_root / "cmake" / "Dependencies.cmake", selected_deps)

    required_cxx = compute_required_standard(selected_deps, available_deps)
    write_selection_manifest(dst_root, selected_deps, required_cxx)

    print("Project scaffolded successfully.")
    print(f"- target: {dst_root}")
    print(f"- cmake project name: {project_name}")
    print(f"- namespace/include dir: {namespace}")
    print(f"- selected deps: {', '.join(selected_deps) if selected_deps else '(none)'}")
    print(f"- recommended min cxx: {required_cxx}")
    print("Next:")
    print(f"  cmake -S {dst_root} -B {dst_root}/build -DPROJECT_CXX_STANDARD={required_cxx}")
    print(f"  cmake --build {dst_root}/build")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
import argparse
import pathlib
import re
import sys


def parse_version_file(path: pathlib.Path):
    info = {
        "name": path.parent.name,
        "version": "unknown",
        "license": "unknown",
        "cxx_min": "unknown",
    }
    try:
        content = path.read_text(encoding="utf-8")
    except OSError:
        return info

    for line in content.splitlines():
        stripped = line.strip()
        if stripped.startswith("- version:"):
            info["version"] = stripped.split(":", 1)[1].strip()
        elif stripped.startswith("- license:"):
            info["license"] = stripped.split(":", 1)[1].strip()
        elif stripped.startswith("- cxx:"):
            cxx = stripped.split(":", 1)[1].strip()
            match = re.search(r"(11|14|17|20)", cxx)
            info["cxx_min"] = match.group(1) if match else cxx
    return info


def collect_dependencies(repo_root: pathlib.Path):
    third_party = repo_root / "third_party"
    results = []
    if not third_party.exists():
        return results

    for dep_dir in sorted(third_party.iterdir()):
        if not dep_dir.is_dir():
            continue
        if not (dep_dir / "include").exists():
            continue
        version_file = dep_dir / "VERSION.md"
        if version_file.exists():
            info = parse_version_file(version_file)
        else:
            info = {
                "name": dep_dir.name,
                "version": "unknown",
                "license": "unknown",
                "cxx_min": "unknown",
            }
        results.append(info)
    return results


def filter_rows(rows, name_filter, license_filter, cxx_filter):
    filtered = []
    for row in rows:
        if name_filter and name_filter.lower() not in row["name"].lower():
            continue
        if license_filter and license_filter.lower() not in row["license"].lower():
            continue
        if cxx_filter:
            if row["cxx_min"] == "unknown":
                continue
            if int(row["cxx_min"]) > int(cxx_filter):
                continue
        filtered.append(row)
    return filtered


def render_table(rows):
    headers = ["name", "cxx_min", "version", "license"]
    data = [headers]
    for row in rows:
        data.append([row[h] for h in headers])

    widths = [0, 0, 0, 0]
    for r in data:
        for idx, col in enumerate(r):
            widths[idx] = max(widths[idx], len(str(col)))

    def fmt(row):
        return "| " + " | ".join(str(col).ljust(widths[idx]) for idx, col in enumerate(row)) + " |"

    sep = "|-" + "-|-".join("-" * w for w in widths) + "-|"
    out = [fmt(headers), sep]
    for row in rows:
        out.append(fmt([row[h] for h in headers]))
    return "\n".join(out)


def main():
    parser = argparse.ArgumentParser(
        description="List third_party dependency metadata as table."
    )
    parser.add_argument("--name", help="Filter by dependency name substring")
    parser.add_argument("--license", dest="license_filter", help="Filter by license substring")
    parser.add_argument(
        "--cxx",
        choices=["11", "14", "17", "20"],
        help="Show dependencies whose min cxx is <= this value",
    )
    args = parser.parse_args()

    repo_root = pathlib.Path(__file__).resolve().parent.parent
    rows = collect_dependencies(repo_root)
    rows = filter_rows(rows, args.name, args.license_filter, args.cxx)

    if not rows:
        print("No dependencies matched.", file=sys.stderr)
        return 1

    rows.sort(key=lambda r: r["name"])
    print(render_table(rows))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

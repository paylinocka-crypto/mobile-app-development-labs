"""Count physical lines in the project's authored sources."""

import argparse
import subprocess
from pathlib import Path

LIMIT = 149
ROOT = Path(__file__).resolve().parents[1]
CONFIG = {"pubspec.yaml", "analysis_options.yaml", "backend/requirements.txt"}
ANDROID_CONFIG = {
    "android/app/build.gradle.kts",
    "android/build.gradle.kts",
    "android/settings.gradle.kts",
    "android/gradle.properties",
    "android/app/src/main/AndroidManifest.xml",
    "android/app/src/debug/AndroidManifest.xml",
    "android/app/src/debug/res/xml/network_security_config.xml",
}
EXCLUDED_DIRS = {".dart_tool", ".venv", "build", "coverage", "instance", "__pycache__"}


def in_scope(path):
    name = path.as_posix()
    if EXCLUDED_DIRS.intersection(path.parts):
        return False
    if name in CONFIG or name in ANDROID_CONFIG:
        return True
    if path.parts[0] in {"lib", "test", "integration_test"}:
        return path.suffix == ".dart" and not name.endswith((".g.dart", ".freezed.dart"))
    if path.parts[0] in {"backend", "scripts"}:
        return path.suffix == ".py"
    if name.startswith(".github/workflows/"):
        return path.suffix in {".yml", ".yaml"}
    return name.startswith("android/app/src/") and path.suffix in {".kt", ".java"}


def source_counts():
    names = subprocess.check_output(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"],
        cwd=ROOT,
    ).decode("utf-8").split("\0")
    for name in sorted(set(names) - {""}):
        path = Path(name)
        full = ROOT / path
        if in_scope(path) and full.is_file():
            yield name, len(full.read_bytes().splitlines())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--table", action="store_true", help="emit a Markdown table")
    args = parser.parse_args()
    counts = list(source_counts())
    violations = [(name, count) for name, count in counts if count > LIMIT]
    if args.table:
        print("| Файл | Фізичні рядки |\n|---|---:|")
        for name, count in counts:
            print(f"| `{name}` | {count} |")
        print()
    for name, count in violations:
        print(f"{name}: {count} lines (maximum {LIMIT})")
    largest = max((count for _, count in counts), default=0)
    print(f"Files: {len(counts)}. Maximum: {largest}/{LIMIT}. Violations: {len(violations)}.")
    return bool(violations) or not counts


if __name__ == "__main__":
    raise SystemExit(main())

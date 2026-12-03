#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 -s <source-directory> [-p <platform>] [-t]" >&2
    echo "  -s  Path to the upstream libxml2 v2.13.5 checkout (required)" >&2
    echo "  -p  Target platform: x86_64 or aarch64 (default: x86_64; must match host architecture)" >&2
    echo "  -t  Run the upstream Release test suite after building" >&2
    exit 1
}

source_directory=""
platform="x86_64"
run_tests=0

while getopts ":s:p:t" opt; do
    case "$opt" in
        s) source_directory="$OPTARG" ;;
        p) platform="$OPTARG" ;;
        t) run_tests=1 ;;
        *) usage ;;
    esac
done

[[ -z "$source_directory" ]] && usage
if [[ "$platform" != "x86_64" && "$platform" != "aarch64" ]]; then
    echo "Unsupported platform: $platform (supported: x86_64, aarch64)" >&2
    exit 1
fi

host_platform="$(uname -m)"
case "$host_platform" in
    amd64) host_platform="x86_64" ;;
    arm64) host_platform="aarch64" ;;
esac
if [[ "$host_platform" != "$platform" ]]; then
    echo "Requested platform '$platform' does not match native host '$host_platform'; this script does not cross-compile." >&2
    exit 1
fi

for command in git cmake ctest; do
    command -v "$command" >/dev/null 2>&1 || { echo "$command is required but not found in PATH." >&2; exit 1; }
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_root="$(cd "$source_directory" && pwd)"

expected_revision="de918d45e1b2276a28a4cd32bcf556bef65284e4"
revision="$(git -C "$source_root" rev-parse HEAD)"
if [[ "$revision" != "$expected_revision" ]]; then
    echo "SourceDirectory must be the upstream libxml2 v2.13.5 checkout." >&2
    exit 1
fi

if [[ -n "$(git -C "$source_root" status --porcelain --untracked-files=no)" ]]; then
    echo "The upstream checkout must have no tracked modifications." >&2
    exit 1
fi

build_root="$source_root/build/qil-$platform"
cmake -S "$source_root" -B "$build_root" \
    -G "Unix Makefiles" \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=OFF \
    -DLIBXML2_WITH_ICONV=OFF -DLIBXML2_WITH_LZMA=OFF \
    -DLIBXML2_WITH_ZLIB=OFF -DLIBXML2_WITH_ICU=OFF \
    -DLIBXML2_WITH_PYTHON=OFF -DLIBXML2_WITH_HTTP=ON \
    -DLIBXML2_WITH_ISO8859X=ON \
    -DLIBXML2_WITH_TESTS=ON -DLIBXML2_WITH_PROGRAMS=ON \
    -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=OFF \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON

cmake --build "$build_root" --config Release --parallel "$(nproc)"

if [[ "$run_tests" -eq 1 ]]; then
    ctest --test-dir "$build_root" -C Release --output-on-failure --timeout 180
fi

# Publish only after the build (and test, if requested) has succeeded.
destination="$script_dir/build/$platform"
mkdir -p "$destination"
cp "$build_root/libxml2.a" "$destination/libxml2-static.a"

header_destination="$script_dir/include/libxml"
mkdir -p "$header_destination"
cp "$source_root"/include/libxml/*.h "$header_destination/"
cp "$build_root/libxml/xmlversion.h" "$header_destination/xmlversion.h"
cp "$source_root/Copyright" "$script_dir/Copyright.txt"

checksum_file="$script_dir/SHA256SUMS"
: > "$checksum_file"
find "$script_dir/build" -name 'libxml2-static.a' | sort | while read -r lib; do
    relative_path="${lib#"$script_dir"/}"
    hash="$(sha256sum "$lib" | cut -d' ' -f1)"
    echo "$hash  $relative_path" >> "$checksum_file"
done

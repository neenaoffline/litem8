#!/bin/sh
# Install the project's supported Zig toolchain after verifying its upstream SHA256.
set -eu

version=0.15.2
arch=${1:?Usage: install-zig.sh <x86_64|aarch64> [destination]}
destination=${2:-/opt/zig}
case "$arch" in
    x86_64) checksum=02aa270f183da276e5b5920b1dac44a63f1a49e55050ebde3aecc9eb82f93239 ;;
    aarch64) checksum=958ed7d1e00d0ea76590d27666efbf7a932281b3d7ba0c6b01b0ff26498f667f ;;
    *) echo "Unsupported architecture: $arch" >&2; exit 1 ;;
esac

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
curl --fail --show-error --silent --location --retry 3 --connect-timeout 20 --max-time 180 \
    "https://ziglang.org/download/$version/zig-$arch-linux-$version.tar.xz" \
    -o "$work/zig.tar.xz"
printf '%s  %s\n' "$checksum" "$work/zig.tar.xz" | sha256sum -c -
mkdir -p "$destination"
tar -xJf "$work/zig.tar.xz" -C "$destination" --strip-components=1

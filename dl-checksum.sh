#!/usr/bin/env sh
set -eu
MIRROR=https://github.com/kubernetes/kops/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver="$1"
    local os="$2"
    local arch="$3"
    local platform="${os}-${arch}"
    local url="${MIRROR}/${ver}/kops-${platform}.sha256"
    local lsum="${DIR}/kops-${ver}-${platform}.sha256"
    local sum
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lsum" "$url"
    # the .sha256 file holds the bare hash (optionally followed by a filename)
    sum=$(awk 'NR == 1 {print $1}' "$lsum")
    if ! printf '%s' "$sum" | grep -Eqx '[0-9a-f]{64}'; then
        echo "ERROR: no valid sha256 at ${url} (got '${sum}')" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver()
{
    local ver="$1"
    printf "  %s:\n" "$ver"
    dl "$ver" linux amd64
    dl "$ver" linux arm64
    dl "$ver" darwin amd64
    dl "$ver" darwin arm64
    dl "$ver" windows amd64
}

for v in "${@:-v1.37.0}"; do
    dl_ver "$v"
done

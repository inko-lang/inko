#!/usr/bin/env bash

set -e

# The server to deploy to.
SERVER="web.srv.yorickpeterse.com"

# The version to build for.
VERSION="${1}"

# The target to build for.
TARGET="${2}"

# The local path to the directory containing cross-compilation runtimes.
RUNTIMES="tmp/runtimes/${VERSION}"

# The directory to upload runtime libraries to.
RUNTIMES_TARGET="/var/lib/shost/sites/releases.inko-lang.org/runtimes"

mkdir -p "${RUNTIMES}/${TARGET}"
cargo build -p rt --release

cp target/release/libinko.a "${RUNTIMES}/${TARGET}"

if [[ "${TARGET}" == *-musl ]]
then
    ar -M < scripts/libunwind.ar
    ranlib tmp/libunwind.a
    mv tmp/libunwind.a "${RUNTIMES}/${TARGET}/libunwind.a"
fi

tar --directory "${RUNTIMES}" \
    --create \
    --gzip \
    --file "${RUNTIMES}/${TARGET}.tar.gz" \
    "${TARGET}"

rm -rf "${RUNTIMES}/${TARGET}"
scripts/scp.sh -r "${RUNTIMES}" "${SERVER}:${RUNTIMES_TARGET}"

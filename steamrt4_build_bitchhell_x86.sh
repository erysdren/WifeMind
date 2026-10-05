#!/bin/bash

set -euo pipefail

script=$(readlink -f -- "$0")
pushd "$(dirname -- "$script")" > /dev/null

source steamrt4_container.sh
run_in_steamrt4 "$@"

source_directory=$(readlink -f -- ".")
build_directory="$source_directory/build-bitchhell-steamrt4-x86-release"

cmake \
	-S "$source_directory" \
	-B "$build_directory" \
	--preset bitchhell \
	-DCMAKE_BUILD_TYPE=MinSizeRel \
	-DCMAKE_COLOR_DIAGNOSTICS=ON \
	-GNinja \
	--toolchain=/usr/share/steamrt/cmake/gcc-m32.cmake

cmake --build $build_directory --target fteqw

popd

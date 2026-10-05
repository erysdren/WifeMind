#!/bin/bash

set -euo pipefail

source_directory=$(readlink -f -- ".")
build_directory="$source_directory/build-bitchhell-mingw-win64-release"

cmake \
	-S "$source_directory" \
	-B "$build_directory" \
	--preset bitchhell-mingw-win64 \
	-DCMAKE_BUILD_TYPE=MinSizeRel \
	-DCMAKE_COLOR_DIAGNOSTICS=ON \
	-GNinja \
	-DCMAKE_POLICY_VERSION_MINIMUM=3.5

cmake --build $build_directory --target fteqw

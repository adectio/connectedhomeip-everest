#!/usr/bin/env bash
#
# Copyright (c) 2026 Project CHIP Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Starts a throwaway build container for chip-evse-app, building the image
# first if it is missing. With no arguments it opens a shell; otherwise it
# runs the given command inside the activated Matter environment.
#
#   run.sh                       interactive shell
#   run.sh --rebuild             rebuild the image, then open a shell
#   run.sh --reset-env           delete the cached Pigweed environment
#   run.sh <command> [args...]   run a command, e.g. the build
#
# CHIP_BUILD_VERSION overrides the chip-build-vscode tag, which defaults to
# the version this checkout pins.

set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${here}/../../../.." && pwd)"

chip_build_version="${CHIP_BUILD_VERSION:-$(awk '{print $1; exit}' "${repo_root}/integrations/docker/images/base/chip-build/version")}"
image="matter-everest-build:${chip_build_version}"
env_volume="matter-everest-pw-env"

rebuild=0
while [[ $# -gt 0 ]]; do
    case "$1" in
        --rebuild)
            rebuild=1
            shift
            ;;
        --reset-env)
            docker volume rm "${env_volume}"
            exit 0
            ;;
        *) break ;;
    esac
done

if [[ ${rebuild} -eq 1 ]] || ! docker image inspect "${image}" >/dev/null 2>&1; then
    docker build \
        --build-arg CHIP_BUILD_VERSION="${chip_build_version}" \
        -t "${image}" \
        "${here}"
fi

tty_flags=(-i)
[[ -t 0 && -t 1 ]] && tty_flags=(-it)

run=(docker run "${tty_flags[@]}" --rm
    -v "${repo_root}:/workspace"
    -v "${env_volume}:/home/vscode/pigweed"
    -w /workspace
    "${image}")

if [[ $# -eq 0 ]]; then
    exec "${run[@]}" bash
fi
exec "${run[@]}" bash -c 'source scripts/activate.sh; exec "$@"' bash "$@"

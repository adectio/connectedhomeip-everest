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

# Build environment for the EVerest EVSE bridge (chip-evse-app).
#
# Extends the Matter SDK build image with libmosquitto for the x86_64 host
# and for the aarch64 sysroot, so a fresh container can build
# linux-arm64-evse-clang straight away. Use run.sh next to this file.

# Keep in step with integrations/docker/images/base/chip-build/version;
# run.sh passes that value in.
ARG CHIP_BUILD_VERSION=217
FROM ghcr.io/project-chip/chip-build-vscode:${CHIP_BUILD_VERSION}

# The arm64 packages must match the Ubuntu release of the sysroot.
ARG MOSQUITTO_ARM64_VERSION=2.0.18-1build1

# One RUN step: each step on this very large base image is slow to commit.
# - safe.directory: the bind-mounted source tree is owned by another user.
# - /home/vscode/pigweed: mount point for the volume holding
#   PW_ENVIRONMENT_ROOT, so the Pigweed bootstrap survives the container.
RUN set -eux \
  && git config --system --add safe.directory '*' \
  && apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends libmosquitto-dev \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/* \
  && test -d "${SYSROOT_AARCH64}" \
  && tmp="$(mktemp -d)" && cd "${tmp}" \
  && base=https://launchpad.net/ubuntu/+archive/primary/+files \
  && curl -fsSL -o libmosquitto1.deb "${base}/libmosquitto1_${MOSQUITTO_ARM64_VERSION}_arm64.deb" \
  && curl -fsSL -o libmosquitto-dev.deb "${base}/libmosquitto-dev_${MOSQUITTO_ARM64_VERSION}_arm64.deb" \
  && dpkg-deb -x libmosquitto1.deb "${SYSROOT_AARCH64}" \
  && dpkg-deb -x libmosquitto-dev.deb "${SYSROOT_AARCH64}" \
  && test -f "${SYSROOT_AARCH64}/usr/include/mosquitto.h" \
  && cd / && rm -rf "${tmp}" \
  && mkdir -p /home/vscode/pigweed

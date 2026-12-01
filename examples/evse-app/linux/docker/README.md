# Build container for the EVerest EVSE bridge

This folder builds `chip-evse-app` for `aarch64` EVerest targets inside the
Matter SDK build image. It adds two things to the upstream
`chip-build-vscode` image:

-   `libmosquitto` for both the x86_64 host and the
    `/opt/ubuntu-24.04-aarch64-sysroot` sysroot. The bridge links against it
    to talk to the EVerest MQTT broker.
-   A Docker volume for the Pigweed environment. The upstream image keeps the
    bootstrap in `/home/vscode/pigweed/env`, inside the container, so without
    the volume every new container has to bootstrap from scratch.

Each container is still started with `--rm`, and nothing you need is lost
when it exits:

| What                              | Where it lives                                |
| --------------------------------- | --------------------------------------------- |
| Source tree and `out/`            | your checkout, bind-mounted at `/workspace`   |
| libmosquitto (host and sysroot)   | the `matter-everest-build:<version>` image    |
| Pigweed bootstrap                 | the `matter-everest-pw-env` volume            |

## Prerequisites

-   Docker, with about 90 GB free for the upstream image.
-   A checkout of this repository on the `everest_matter` branch:

    ```bash
    git clone https://github.com/adectio/connectedhomeip-everest.git -b everest_matter
    cd connectedhomeip-everest
    ```

## Build the aarch64 binary

From the repository root:

```bash
examples/evse-app/linux/docker/run.sh \
    ./scripts/build/build_examples.py --target linux-arm64-evse-clang build
```

The first run builds the image and bootstraps Pigweed, which can take tens of
minutes: the upstream image is about 80 GB, and Docker has to snapshot it
before adding the libmosquitto layer. Later runs reuse both and start
building straight away.

The binary is `out/linux-arm64-evse-clang/chip-evse-app`. It is about 70 MB
with debug symbols. Strip it to about 5 MB:

```bash
examples/evse-app/linux/docker/run.sh llvm-strip out/linux-arm64-evse-clang/chip-evse-app
```

Then copy it to the target, replacing the address with your target's:

```bash
scp out/linux-arm64-evse-clang/chip-evse-app root@172.24.0.110:/home/root/
```

## Work interactively

```bash
examples/evse-app/linux/docker/run.sh
```

This opens a shell in `/workspace`. Activate the environment, then build:

```bash
source scripts/activate.sh
./scripts/build/build_examples.py --target linux-arm64-evse-clang build
```

Activation can end with a Pigweed `pw_root` error. You can ignore it.

## Options

| Command                                          | Effect                                              |
| ------------------------------------------------ | --------------------------------------------------- |
| `run.sh`                                         | open a shell                                        |
| `run.sh <command> [args...]`                     | run a command in the activated environment          |
| `run.sh --rebuild`                               | rebuild the image, then open a shell                |
| `run.sh --reset-env`                             | delete the cached Pigweed environment               |
| `CHIP_BUILD_VERSION=<tag> run.sh ...`            | use another `chip-build-vscode` tag                 |

By default the image is based on the `chip-build-vscode` tag this checkout
pins in `integrations/docker/images/base/chip-build/version`. The image name
includes that tag, so after a rebase onto a newer upstream the next run
builds a matching image. Old ones can be removed with
`docker image rm matter-everest-build:<old tag>`.

If the Pigweed environment gets into a bad state, or after a large upstream
rebase, run `run.sh --reset-env` and let the next run bootstrap again.

## Notes

-   The container runs as root, so files it creates under `out/` are owned by
    root on the host. Remove them with `sudo rm -rf out/` or from inside the
    container.
-   The aarch64 libmosquitto packages are pinned to `2.0.18-1build1`, the
    Ubuntu 24.04 release that matches the sysroot. Override with
    `docker build --build-arg MOSQUITTO_ARM64_VERSION=...` if the sysroot
    changes.

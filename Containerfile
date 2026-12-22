# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

# Build Discord Phoenix from the current upstream desktop patcher.
FROM docker.io/library/node:26-bookworm@sha256:9f86aa4ebc43c4d83c6c53ed61ec5b969a5204c6c59af9ff36a1d566b9b6218f AS discord-phoenix
ARG PHOENIX_REFRESH=manual
RUN --mount=type=tmpfs,dst=/tmp \
    set -eu; \
    patcher_ref="$(GIT_TERMINAL_PROMPT=0 git ls-remote --exit-code \
        https://github.com/Vendicated/DiscordPhoenixPatcher.git refs/heads/main)"; \
    patcher_commit="${patcher_ref%%[[:space:]]*}"; \
    printf '%s\n' "${patcher_commit}" | grep -Ex '[0-9a-f]{40}' >/dev/null; \
    printf 'Building Discord Phoenix (%s) with patcher %s\n' "${PHOENIX_REFRESH}" "${patcher_commit}"; \
    curl --fail --silent --show-error --retry 3 --retry-all-errors \
        --output /tmp/patcher.tar.gz \
        "https://codeload.github.com/Vendicated/DiscordPhoenixPatcher/tar.gz/${patcher_commit}"; \
    mkdir /tmp/patcher; \
    tar -xzf /tmp/patcher.tar.gz --strip-components=1 -C /tmp/patcher; \
    node /tmp/patcher/scripts/patchDesktop.ts --platform linux --no-experiments --output /discord-phoenix

# Base Image
FROM ghcr.io/ublue-os/bazzite-nvidia-open:stable@sha256:04f56e1b3dea820a3d93a9c7f592b706a4f8ad8d0a41c1fab4888ab282c15746
## Other possible base images include:
# FROM ghcr.io/ublue-os/bazzite:testing
# FROM ghcr.io/ublue-os/aurora:stable
# FROM ghcr.io/ublue-os/bluefin-nvidia-open:stable
# 
# ... and so on, here are more base images
# Universal Blue Images: https://github.com/orgs/ublue-os/packages
# Fedora base image: quay.io/fedora/fedora-bootc:44
# CentOS base images: quay.io/centos-bootc/centos-bootc:stream10

### [IM]MUTABLE /opt
## Some bootable images, like Fedora, have /opt symlinked to /var/opt, in order to
## make it mutable/writable for users. However, some packages write files to this directory,
## thus its contents might be wiped out when bootc deploys an image, making it troublesome for
## some packages. Eg, google-chrome, docker-desktop.
##
## Uncomment the following line if one desires to make /opt immutable and be able to be used
## by the package manager.

RUN rm /opt && mkdir /opt

COPY --from=discord-phoenix /discord-phoenix /opt/discord-phoenix

### MODIFICATIONS
## make modifications desired in your image and install packages by modifying the build.sh script
## the following RUN directive does all the things required to run "build.sh" as recommended.

ARG THRONE_RELEASE_SHA256
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    --mount=type=secret,id=throne_release \
    --mount=type=secret,id=github_token \
    /ctx/build.sh

### LINTING
## Verify final image and contents are correct.
RUN bootc container lint

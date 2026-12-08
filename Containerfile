# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

# Build Discord Phoenix with the reviewed desktop CLI.
FROM docker.io/library/node:24-bookworm@sha256:cc20f01f0ea153efb1ec65804424f45637920784bba93874171d228c386fcb5f AS discord-phoenix
RUN --mount=type=tmpfs,dst=/tmp \
    set -eu; \
    patcher_commit=d832927885590c29d9d800a48f1cbb631df428ac; \
    curl --fail --silent --show-error --retry 3 --retry-all-errors \
        --output /tmp/patcher.tar.gz \
        "https://codeload.github.com/Vendicated/DiscordPhoenixPatcher/tar.gz/${patcher_commit}"; \
    printf '%s  %s\n' 9d4c88c0921fa177e82f79adf790fb9bbca10a692e56f52098cad01564617d4a /tmp/patcher.tar.gz | sha256sum --check --strict; \
    mkdir /tmp/patcher; \
    tar -xzf /tmp/patcher.tar.gz --strip-components=1 -C /tmp/patcher; \
    node /tmp/patcher/scripts/patchDesktop.ts --platform linux --no-experiments --output /discord-phoenix

# Base Image
FROM ghcr.io/ublue-os/bazzite-nvidia-open:stable@sha256:44942326e6c5b59f13e27e565c5c34a21349ae1ce8ada036afb0ec5b9989311f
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

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    --mount=type=secret,id=github_token \
    /ctx/build.sh

### LINTING
## Verify final image and contents are correct.
RUN bootc container lint

FROM node:24-bookworm-slim AS node
FROM mcr.microsoft.com/dotnet/sdk:10.0-noble AS build

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm

RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && apt-get update \
    && apt-get install -y --no-install-recommends apparmor binutils file git gtk-update-icon-cache libarchive-tools librsvg2-bin rpm xz-utils \
    && rm -rf /var/lib/apt/lists/*

FROM ubuntu:24.04 AS repository

RUN apt-get update \
    && apt-get install -y --no-install-recommends apt-utils createrepo-c gnupg rpm \
    && rm -rf /var/lib/apt/lists/*

FROM fedora:44 AS selinux

RUN dnf -y install make rpm-build selinux-policy-devel \
    && dnf clean all

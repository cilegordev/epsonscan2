#!/usr/bin/env bash
# Install build and test dependencies in a CI container (runs as root).
# The bundled "install-deps" script is not used because it still lists Qt5
# packages and asks for confirmation.
set -euo pipefail

. /etc/os-release
case "$ID" in
  debian|ubuntu)
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q
    apt-get install -y -q --no-install-recommends \
      build-essential clang cmake ninja-build \
      qt6-base-dev libgl-dev libboost-dev libjpeg-dev libpng-dev libtiff-dev \
      zlib1g-dev libusb-1.0-0-dev sane-utils
    ;;
  fedora)
    dnf install -y \
      gcc gcc-c++ clang cmake ninja-build \
      qt6-qtbase-devel boost-devel libjpeg-turbo-devel libpng-devel \
      libtiff-devel zlib-devel libusb1-devel sane-backends findutils
    ;;
  arch)
    pacman -Syu --noconfirm --needed \
      base-devel clang cmake ninja \
      qt6-base boost libjpeg-turbo libpng libtiff zlib libusb systemd-libs sane
    ;;
  *)
    echo "::error::Unsupported distribution: $ID"
    exit 1
    ;;
esac

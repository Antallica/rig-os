#!/bin/bash
# rig-os build script
# Author: Anthony Collins
# Runs inside the image build (see Containerfile). Base: ghcr.io/ublue-os/bazzite-nvidia:stable
# Target hardware: Intel i7-9700K + NVIDIA GTX 1080 Founders Edition (Pascal)

set -ouex pipefail

### 1. GTX 1080 driver guard
# The GTX 1080 needs NVIDIA's closed (proprietary) kernel module.
# The open module reports its licence as "Dual MIT/GPL" and does not drive Pascal cards.
# Stop the build if the base image does not carry the closed module.
mapfile -t nvidia_modules < <(find /usr/lib/modules -type f -name 'nvidia.ko*')
if [[ ${#nvidia_modules[@]} -eq 0 ]]; then
    echo "ERROR: no nvidia.ko found in the base image. Check the FROM line in Containerfile." >&2
    exit 1
fi
for module in "${nvidia_modules[@]}"; do
    license="$(modinfo -F license "${module}")"
    echo "NVIDIA module: ${module} (licence: ${license})"
    if [[ "${license}" != "NVIDIA" ]]; then
        echo "ERROR: ${module} is the open NVIDIA module. It does not support the GTX 1080." >&2
        echo "Use ghcr.io/ublue-os/bazzite-nvidia:stable as the base image." >&2
        exit 1
    fi
done

### 2. Copy rig-os files into the image
cp -avf "/ctx/system_files"/. /
chmod 0755 /usr/libexec/rig-os-flatpaks /usr/libexec/rig-os-steam-tweaks

### 3. Extra packages
# Bazzite already ships Steam, Lutris, MangoHud, gamescope and Proton tools.
# nvtop: live GPU load, VRAM and temperature monitor
# goverlay: settings window for the MangoHud in-game overlay
# btop: CPU, memory and process monitor
dnf5 install -y nvtop goverlay btop

### 4. Add the rig-os commands to ujust
echo 'import "/usr/share/ublue-os/just/99-rig-os.just"' >> /usr/share/ublue-os/justfile

### 5. Install the rig-os Flatpak apps on first boot
# Flatpaks live in /var, so they cannot go in the image. This service installs them once
# after boot, and again only when flatpaks.list changes.
systemctl enable rig-os-flatpaks.service

### 6. Steam shader compile on every CPU core
# User service: runs at each login and adds unShaderBackgroundProcessingThreads to
# ~/.steam/steam/steam_dev.cfg if it is missing.
systemctl --global enable rig-os-steam-tweaks.service

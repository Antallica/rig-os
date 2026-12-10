# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

# Base Image
# rig-os is built for: Intel i7-9700K + NVIDIA GTX 1080 Founders Edition (Pascal).
#
# bazzite-nvidia = KDE Plasma + NVIDIA's CLOSED 580 legacy driver on the LTS kernel.
# The 580 branch is the last NVIDIA Linux driver that supports GTX 10-series cards.
#
# Do NOT change this to bazzite-nvidia-open or bazzite-deck-nvidia.
# Those use NVIDIA's open kernel modules, which only support GTX 16-series and newer.
# A GTX 1080 gets no NVIDIA driver on those images.
# build.sh also checks this and stops the build if the driver is wrong.
FROM ghcr.io/ublue-os/bazzite-nvidia:stable

### [IM]MUTABLE /opt
## Some bootable images, like Fedora, have /opt symlinked to /var/opt, in order to
## make it mutable/writable for users. However, some packages write files to this directory,
## thus its contents might be wiped out when bootc deploys an image, making it troublesome for
## some packages. Eg, google-chrome, docker-desktop.
##
## Uncomment the following line if one desires to make /opt immutable and be able to be used
## by the package manager.

# RUN rm /opt && mkdir /opt

### MODIFICATIONS
## make modifications desired in your image and install packages by modifying the build.sh script
## the following RUN directive does all the things required to run "build.sh" as recommended.

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

### LINTING
## Verify final image and contents are correct.
RUN bootc container lint

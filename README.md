# rig-os

A personal gaming Linux image for one PC:

| Part | Model |
|---|---|
| CPU | Intel Core i7-9700K |
| GPU | NVIDIA GeForce GTX 1080 Founders Edition (Pascal) |
| Desktop | KDE Plasma |

rig-os is built on [Bazzite](https://bazzite.gg) (`bazzite-nvidia:stable`). GitHub Actions builds a new image every day, so Bazzite fixes and NVIDIA 580 driver updates arrive automatically.

## What rig-os adds to Bazzite

1. **GTX 1080 driver guard.** The build stops if the base image does not carry NVIDIA's closed 580 legacy driver. NVIDIA's newer drivers (590+) and the open kernel modules do not support GTX 10-series cards.
2. **Bigger NVIDIA shader cache.** 12 GB instead of 1 GB, and the driver no longer deletes old shaders. Less stutter after game updates.
3. **Monitoring tools.** `nvtop` (GPU), `btop` (CPU and RAM), `goverlay` (MangoHud settings window).
4. **Apps installed on first boot.** Heroic (Epic and GOG), Discord, OBS Studio, ProtonPlus. Edit `system_files/usr/share/rig-os/flatpaks.list` to change the list.
5. **Faster Steam shader processing.** Steam compiles Vulkan shaders on all 8 CPU cores instead of one.
6. **`ujust` commands.**
   - `ujust rig-info`: GPU, driver, CPU, kernel and image status
   - `ujust rig-mangohud`: write an FPS and temperature overlay config
   - `ujust rig-flatpaks`: install the app list now

Bazzite already includes Steam, Lutris, MangoHud, gamescope, Proton tools and the NVIDIA driver.

## Install

Total time: about 1.5 to 2 hours, mostly waiting on downloads and builds.

### Part A: Install Bazzite (about 45 min)

1. Back up anything on the drive you will install to. The installer can wipe it.
2. Go to <https://bazzite.gg>, choose **Desktop**, **NVIDIA** with the older-card (GTX 9xx/10xx) option, and **KDE Plasma**. The image name must be `bazzite-nvidia`, not `bazzite-nvidia-open`. Download the ISO.
3. Write the ISO to a USB stick (16 GB or larger) with Fedora Media Writer.
4. Boot the PC from the USB stick (F12 on Gigabyte boards) and install. Pick only the target disk and **Use entire disk**.
5. Click **Reboot** first, then remove the USB stick. If Secure Boot is on, a blue MOK screen appears: choose **Enroll MOK**, **Continue**, **Yes**, and type `universalblue`.
6. Open a terminal and run `nvidia-smi`. You should see the GTX 1080 and a 580.x driver. If it fails, run `rpm-ostree status`: an image name with `nvidia-open` means the wrong ISO. Fix it with `sudo bootc switch ghcr.io/ublue-os/bazzite-nvidia:stable` and reboot.

### Part B: Set up your GitHub repo (about 10 min)

Do this on the Bazzite PC.

1. Make a free GitHub account at <https://github.com> if you do not have one.
2. Download `rig-os.zip` and unzip it into your home folder.
3. Open Konsole and run:
   ```bash
   cd ~/rig-os
   bash setup-rig-os.sh
   ```
4. When it asks, sign in to GitHub in the browser and enter the code it shows.
5. Wait for **DONE**. The script creates the repo, the signing key and the secret, and uploads everything. The private key stays on your PC in `~/.config/rig-os/`.

### Part C: Build and switch (about 30 min, mostly waiting)

1. Open the Actions link the script printed. Wait for **Build container image** to show a green tick (about 20 to 30 min).
2. On GitHub, open your profile > **Packages** > `rig-os` > **Package settings**. Check that visibility is **Public**.
3. On the PC, run:
   ```bash
   sudo bootc switch ghcr.io/antallica/rig-os:latest
   systemctl reboot
   ```
4. After reboot, run `ujust rig-info`. The image line should show `rig-os`.
5. Give it 5 to 10 minutes online for the first-boot apps to install.

## Undo

To go back to the previous image: pick the older entry in the boot menu, or run `sudo bootc rollback` and reboot.

To go back to plain Bazzite:

```bash
sudo bootc switch ghcr.io/ublue-os/bazzite-nvidia:stable
```

## Change rig-os

1. Edit `build_files/build.sh` to add packages (`dnf5 install -y <name>`).
2. Edit `system_files/usr/share/rig-os/flatpaks.list` to add Flathub apps.
3. Push the change. GitHub builds a new image in about 20 to 30 min.
4. On the PC, run `ujust update` and reboot.

## Optional: build your own install ISO

Run the **Build disk images** workflow from the Actions tab (platform: `amd64`). Download the ISO from the workflow's **Artifacts**. This ISO installs rig-os directly, so you can skip Part A on a reinstall.

## Credits

Based on the [Universal Blue image template](https://github.com/ublue-os/image-template) and [Bazzite](https://github.com/ublue-os/bazzite). Licence: Apache-2.0 (see `LICENSE`).

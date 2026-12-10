# rig-os commands. Run with: ujust <name>

# Show GPU, driver, kernel and image status for this PC
rig-info:
    #!/usr/bin/bash
    echo "== GPU (expect GeForce GTX 1080, driver 580.x) =="
    nvidia-smi --query-gpu=name,driver_version,temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv || echo "nvidia-smi failed: the NVIDIA driver is not loaded."
    echo
    echo "== CPU =="
    grep -m1 'model name' /proc/cpuinfo
    echo "Governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo unknown)"
    echo
    echo "== Kernel =="
    uname -r
    echo
    echo "== Image =="
    rpm-ostree status --booted | sed -n '1,6p'

# Write a MangoHud overlay config (FPS, frame time, CPU/GPU load and temps)
rig-mangohud:
    #!/usr/bin/bash
    conf="${XDG_CONFIG_HOME:-$HOME/.config}/MangoHud/MangoHud.conf"
    if [[ -f "${conf}" ]]; then
        echo "MangoHud config already exists: ${conf}"
        echo "Delete it first if you want the rig-os default."
        exit 0
    fi
    mkdir -p "$(dirname "${conf}")"
    printf '%s\n' \
        'fps' 'frametime' 'frame_timing' \
        'gpu_stats' 'gpu_temp' 'gpu_core_clock' 'vram' \
        'cpu_stats' 'cpu_temp' 'ram' \
        'position=top-left' 'toggle_hud=Shift_R+F12' > "${conf}"
    echo "Wrote ${conf}"
    echo "Steam: right-click game > Properties > Launch Options: mangohud %command%"
    echo "In game: Right Shift + F12 shows or hides the overlay."

# Install or update the apps in /usr/share/rig-os/flatpaks.list now
rig-flatpaks:
    sudo rm -f /var/lib/rig-os/flatpaks.sha256
    sudo systemctl start rig-os-flatpaks.service
    systemctl status rig-os-flatpaks.service --no-pager

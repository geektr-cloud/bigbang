#!/usr/bin/env bash
set -euo pipefail

apt update && apt install -y ca-certificates curl

curl -fsSL https://anitya.net/conf/apt/cuda-debian-trixie.sources | install -m 0644 /dev/stdin /etc/apt/sources.list.d/cuda.sources
curl -fsSL https://anitya.net/conf/apt/libnvidia-container.sources | install -m 0644 /dev/stdin /etc/apt/sources.list.d/libnvidia-container.sources

apt update
apt install -y linux-headers-"$(uname -r)"

# Pin to the NVIDIA 620 branch (620.70.10 at time of writing); 590+ only ships open kernel modules.
apt install -y nvidia-driver-pinning-620
apt install -y nvidia-driver-cuda nvidia-kernel-open-dkms
apt install -y nvidia-container-toolkit

install -m 0644 /dev/stdin /etc/modprobe.d/blacklist-nouveau.conf <<'EOF'
blacklist nouveau
blacklist nova-core
options nouveau modeset=0
EOF

update-initramfs -u -k all

install -d -o root -g root -m 0755 /etc/containerd/conf.d

# HAMi's default envvar strategy requires the NVIDIA runtime as containerd's default runtime.
nvidia-ctk runtime configure --runtime=containerd --set-as-default
systemctl restart containerd
systemctl is-active --quiet containerd
containerd config dump 2>/dev/null | grep -Eq "default_runtime_name = ['\"]nvidia['\"]"

dkms status -m nvidia | grep -F installed >/dev/null
modinfo -k "$(uname -r)" nvidia >/dev/null

reboot

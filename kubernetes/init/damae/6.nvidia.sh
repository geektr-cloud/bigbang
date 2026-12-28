#!/usr/bin/env bash
set -euo pipefail

apt update && apt install -y ca-certificates curl

curl -fsSL https://anitya.net/conf/apt/cuda-debian-trixie.sources | install -m 0644 /dev/stdin /etc/apt/sources.list.d/cuda.sources

apt update
apt install -y linux-headers-"$(uname -r)"

# Pin to the NVIDIA 620 branch (620.70.10 at time of writing); 590+ only ships open kernel modules.
apt install -y nvidia-driver-pinning-620
apt install -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" \
  nvidia-driver-cuda nvidia-kernel-open-dkms

install -m 0644 /dev/stdin /etc/modprobe.d/blacklist-nouveau.conf <<'EOF'
blacklist nouveau
blacklist nova-core
options nouveau modeset=0
EOF

update-initramfs -u -k all

dkms status -m nvidia | grep -F installed >/dev/null
modinfo -k "$(uname -r)" nvidia >/dev/null

reboot

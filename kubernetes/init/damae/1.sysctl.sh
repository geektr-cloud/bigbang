install -m 0644 /dev/stdin /etc/modules-load.d/k8s.conf <<'EOF'
overlay
br_netfilter
EOF

modprobe overlay
modprobe br_netfilter

install -m 0644 /dev/stdin /etc/sysctl.d/99-k8s.conf <<'EOF'
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
net.ipv4.conf.vlan104-k8s-l2.rp_filter = 0
EOF

sysctl --system

swapoff -a
sed -ri '/\sswap\s/s/^#?/#/' /etc/fstab

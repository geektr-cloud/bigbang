install -m 0644 /dev/stdin /etc/systemd/network/10-nic-board0.link <<'EOF'
[Match]
MACAddress=a0:42:3f:48:a7:34

[Link]
Name=nic-board0
EOF

install -m 0644 /dev/stdin /etc/systemd/network/10-nic-board1.link <<'EOF'
[Match]
MACAddress=a0:42:3f:48:a7:35

[Link]
Name=nic-board1
EOF

install -m 0644 /dev/stdin /etc/systemd/network/10-nic-mlx0.link <<'EOF'
[Match]
MACAddress=08:c0:eb:49:9e:56

[Link]
Name=nic-mlx0
EOF

install -m 0644 /dev/stdin /etc/systemd/network/10-nic-mlx1.link <<'EOF'
[Match]
MACAddress=08:c0:eb:49:9e:57

[Link]
Name=nic-mlx1
EOF

install -m 0644 /dev/stdin /etc/systemd/network/20-bond0.netdev <<'EOF'
[NetDev]
Name=bond0
Kind=bond

[Bond]
Mode=802.3ad
TransmitHashPolicy=layer3+4
MIIMonitorSec=100ms
LACPTransmitRate=fast
EOF

install -m 0644 /dev/stdin /etc/systemd/network/20-vlan101-vm.netdev <<'EOF'
[NetDev]
Name=vlan101-vm
Kind=vlan

[VLAN]
Id=101
EOF

install -m 0644 /dev/stdin /etc/systemd/network/20-vlan104-k8s-l2.netdev <<'EOF'
[NetDev]
Name=vlan104-k8s-l2
Kind=vlan

[VLAN]
Id=104
EOF

install -m 0644 /dev/stdin /etc/systemd/network/20-vlan999-iot.netdev <<'EOF'
[NetDev]
Name=vlan999-iot
Kind=vlan

[VLAN]
Id=999
EOF

install -m 0644 /dev/stdin /etc/systemd/network/25-nic-mlx0.network <<'EOF'
[Match]
Name=nic-mlx0

[Network]
Bond=bond0
EOF

install -m 0644 /dev/stdin /etc/systemd/network/25-nic-mlx1.network <<'EOF'
[Match]
Name=nic-mlx1

[Network]
Bond=bond0
EOF

install -m 0644 /dev/stdin /etc/systemd/network/30-bond0.network <<'EOF'
[Match]
Name=bond0

[Network]
Address=10.1.2.27/24
Gateway=10.1.2.1
DNS=10.1.2.1
DHCP=no
VLAN=vlan101-vm
VLAN=vlan104-k8s-l2
VLAN=vlan999-iot
EOF

install -m 0644 /dev/stdin /etc/systemd/network/30-vlan101-vm.network <<'EOF'
[Match]
Name=vlan101-vm

[Network]
DHCP=no
LinkLocalAddressing=no
EOF

install -m 0644 /dev/stdin /etc/systemd/network/30-vlan104-k8s-l2.network <<'EOF'
[Match]
Name=vlan104-k8s-l2

[Network]
DHCP=no
LinkLocalAddressing=no
IPv4ReversePathFilter=no

[Route]
Destination=10.1.3.0/24
Scope=link
EOF

install -m 0644 /dev/stdin /etc/systemd/network/30-vlan999-iot.network <<'EOF'
[Match]
Name=vlan999-iot

[Network]
DHCP=no
LinkLocalAddressing=no
EOF

install -m 0644 /dev/stdin /etc/network/interfaces <<'EOF'
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback
EOF

systemctl enable --now systemd-networkd

reboot

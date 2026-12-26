install -m 0644 /dev/stdin /etc/systemd/network/10-nic-board.link <<'EOF'
[Match]
MACAddress=00:d8:61:a7:d3:b3

[Link]
Name=nic-board
EOF

install -m 0644 /dev/stdin /etc/systemd/network/10-nic-mlx0.link <<'EOF'
[Match]
MACAddress=e4:1d:2d:92:d2:e4

[Link]
Name=nic-mlx0
EOF

install -m 0644 /dev/stdin /etc/systemd/network/10-nic-mlx1.link <<'EOF'
[Match]
MACAddress=e4:1d:2d:92:d2:e5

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

install -m 0644 /dev/stdin /etc/systemd/network/25-nic-mlx0.network <<'EOF'
[Match]
Name=nic-mlx0

[Network]
Bond=bond0
PrimarySlave=true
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
Address=10.1.2.26/24
Gateway=10.1.2.1
DNS=10.1.2.1
DHCP=no
EOF

install -m 0644 /dev/stdin /etc/network/interfaces <<'EOF'
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback
EOF

reboot

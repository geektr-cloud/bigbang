install -d -o root -g root -m 0755 /etc/containerd
install -m 0644 /dev/stdin /etc/containerd/config.toml <<'EOF'
version = 2

[plugins]
  [plugins."io.containerd.grpc.v1.cri"]
    [plugins."io.containerd.grpc.v1.cri".cni]
      bin_dir = "/opt/cni/bin"
      conf_dir = "/etc/cni/net.d"
    [plugins."io.containerd.grpc.v1.cri".registry]
      config_path = "/etc/containerd/certs.d"
    [plugins."io.containerd.grpc.v1.cri".containerd]
      [plugins."io.containerd.grpc.v1.cri".containerd.runtimes]
        [plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runc]
          runtime_type = "io.containerd.runc.v2"
          [plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runc.options]
            SystemdCgroup = true
  [plugins."io.containerd.internal.v1.opt"]
    path = "/var/lib/containerd/opt"
EOF

write_hosts_toml() {
  local registry="$1"
  local server="$2"
  local endpoint="$3"

  install -d -o root -g root -m 0755 "/etc/containerd/certs.d/${registry}"
  install -m 0644 /dev/stdin "/etc/containerd/certs.d/${registry}/hosts.toml" <<EOF
server = "${server}"

[host."${endpoint}"]
  capabilities = ["pull", "resolve"]
EOF
}

write_hosts_toml "docker.io"                     "https://registry-1.docker.io"          "https://dcr.anitya.net"
write_hosts_toml "ghcr.io"                       "https://ghcr.io"                       "https://ghcr.anitya.net"
write_hosts_toml "gcr.io"                        "https://gcr.io"                        "https://gcr.anitya.net"
write_hosts_toml "k8s.gcr.io"                    "https://k8s.gcr.io"                    "https://k8s.anitya.net"
write_hosts_toml "registry.k8s.io"               "https://registry.k8s.io"               "https://k8s.anitya.net"
write_hosts_toml "quay.io"                       "https://quay.io"                       "https://quay.anitya.net"
write_hosts_toml "mcr.microsoft.com"             "https://mcr.microsoft.com"             "https://mcr.anitya.net"
write_hosts_toml "nvcr.io"                       "https://nvcr.io"                       "https://nvcr.anitya.net"
write_hosts_toml "container-registry.oracle.com" "https://container-registry.oracle.com" "https://ocr.anitya.net"

apt update && apt install -y ca-certificates curl gnupg && apt install -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" containerd

curl https://anitya.net/conf/apt/kubernetes-1.37.sources | install -m 0644 /dev/stdin /etc/apt/sources.list.d/kubernetes.sources
curl https://anitya.net/conf/apt/helm.sources | install -m 0644 /dev/stdin /etc/apt/sources.list.d/helm.sources

apt update && apt install -y kubelet kubeadm kubectl helm
# apt-mark hold kubelet kubeadm kubectl

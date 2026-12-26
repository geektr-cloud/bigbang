kubeadm init --config /dev/stdin --upload-certs <<'EOF'
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
kubernetesVersion: v1.37.4
controlPlaneEndpoint: 10.1.2.27:6443
networking:
  podSubnet: 10.244.0.0/16
  serviceSubnet: 10.96.0.0/12
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
skipPhases:
  - addon/kube-proxy
localAPIEndpoint:
  advertiseAddress: 10.1.2.27
  bindPort: 6443
EOF

install -d -o geektr -g geektr -m 0700 /home/geektr/.kube
install -o geektr -g geektr -m 0600 /etc/kubernetes/admin.conf /home/geektr/.kube/config

install -d -o root -g root -m 0700 /root/.kube
install -m 0600 /etc/kubernetes/admin.conf /root/.kube/config

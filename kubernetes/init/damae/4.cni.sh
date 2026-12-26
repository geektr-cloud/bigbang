helm repo add cilium https://anitya.net/charts/cilium
helm repo update

helm install cilium cilium/cilium \
  --namespace kube-system \
  --set kubeProxyReplacement=true \
  --set k8sServiceHost=10.1.2.27 \
  --set k8sServicePort=6443 \
  --set devices=bond0 \
  --set cni.binPath=/opt/cni/bin \
  --set cni.confPath=/etc/cni/net.d \
  --set ipam.operator.clusterPoolIPv4PodCIDRList=10.244.0.0/16

export KUBECONFIG=/dev/shm/$UID/kube/config

install -d -o geektr -g geektr -m 0700 $(dirname $KUBECONFIG)
ssh ikaros cat ./.kube/config | sed 's#\(server: https://\)[^:]*\(:6443\)#\1ikaros\2#' | install -o geektr -g geektr -m 0600 /dev/stdin $KUBECONFIG

# eval ssh agent, then
flux bootstrap git \
  --url=ssh://git@github.com/geektr-cloud/bigbang \
  --branch=goshujin-sama \
  --path=kubernetes/clusters/damae

# kubectl -n flux-system get pods

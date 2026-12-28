# API key Secret consumed by the chart via truenas.existingSecret.
kubectl create namespace truenas-csi --dry-run=client -o yaml | kubectl apply -f -
kubectl -n truenas-csi create secret generic truenas-api-credentials \
  --from-literal=api-key="$(systemd-ask-password --echo=masked 'TRUENAS_API_KEY:')" \
  --dry-run=client -o yaml | kubectl apply -f -

# acme-hub consumer credentials consumed by ClusterACMEHubConsumer default-consumer.
kubectl create namespace acmehub-system --dry-run=client -o yaml | kubectl apply -f -
kubectl -n acmehub-system create secret generic acme-hub-default-dsn \
  --from-literal=dsn="$(systemd-ask-password --echo=masked 'ACME_HUB_DSN:')" \
  --dry-run=client -o yaml | kubectl apply -f -

# external-dns providers. Cloudflare requires Zone:Read + DNS:Edit; MikroTik
# requires RouterOS api/rest-api/read/write permissions and an HTTPS base URL.
kubectl create namespace external-dns --dry-run=client -o yaml | kubectl apply -f -
kubectl -n external-dns create secret generic external-dns-cloudflare \
  --from-literal=api-token="$(systemd-ask-password --echo=masked 'CLOUDFLARE_API_TOKEN:')" \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl -n external-dns create secret generic external-dns-mikrotik \
  --from-literal=base-url="$(systemd-ask-password --echo=masked 'MIKROTIK_BASEURL (e.g. https://router:443):')" \
  --from-literal=username="$(systemd-ask-password --echo=masked 'MIKROTIK_USERNAME:')" \
  --from-literal=password="$(systemd-ask-password --echo=masked 'MIKROTIK_PASSWORD:')" \
  --from-literal=skip-tls-verify="$(systemd-ask-password --echo=masked 'MIKROTIK_SKIP_TLS_VERIFY (true/false):')" \
  --dry-run=client -o yaml | kubectl apply -f -

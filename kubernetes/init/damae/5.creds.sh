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

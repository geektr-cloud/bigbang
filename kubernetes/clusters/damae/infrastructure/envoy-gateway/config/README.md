# Envoy Gateway web Gateway

`gateway-system/web-gateway` exposes HTTP `80` and HTTPS `443` on the
MetalLB VIP `10.1.3.64` from `metallb-system/vlan104-pool`.

## TLS secret

`gateway-system/web-gateway-tls` is currently created and rotated manually
because no certificate controller is installed yet. It must be a
`kubernetes.io/tls` Secret containing `tls.crt` and `tls.key`.

- On a fresh bootstrap, Flux creates `gateway-system` and the Gateway first;
  create the Secret afterward and Envoy Gateway will reconcile it.
- The HTTPS listener has no `hostname` and serves this certificate for all
  attached routes. Certificate SANs must cover every routed hostname.
- A self-signed placeholder certificate is only trusted by clients that
  explicitly trust it. Replace it manually or migrate to cert-manager/ACME Hub
  when available.

The generated Envoy Proxy Deployment and LoadBalancer Service are created in
`envoy-gateway-system`, as with any Envoy Gateway-managed Gateway.

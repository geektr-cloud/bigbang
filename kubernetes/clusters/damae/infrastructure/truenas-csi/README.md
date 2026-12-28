# TrueNAS CSI

Installs the `truenas-csi` driver (chart `1.4.0` from
`https://anitya.net/charts/truenas-csi`) and creates the non-default
`truenas-nfs` StorageClass (`Retain`, NFS, dataset path `k8s/nfs`, NFS exports
restricted to the node network `10.1.2.0/24`).

## Before enabling

The `HelmRelease` is committed with `suspend: true` and placeholder values.

1. Install the storage base packages on every node: `nfs-common` for NFS,
   `open-iscsi` for iSCSI (the node DaemonSet mounts host `/etc/iscsi` as a
   `Directory`, so this is required even when only NFS StorageClasses are used),
   and `nvme-cli` for NVMe-oF. `kubernetes/init/damae/2.kubernetes.sh` installs
   them for future nodes; the existing damae nodes do not have them yet.
2. Confirm the TrueNAS **NFS** service is running and set to start
   automatically. The API key must be allowed to read pools and manage datasets
   and NFS shares (a Sharing Admin service account is suitable; Readonly Admin
   is not). Create the Secret:
   ```bash
   kubectl -n truenas-csi create secret generic truenas-api-credentials \
     --from-literal=api-key='<truenas-api-key>'
   ```
   The key is read only at pod startup, so after rotating the Secret restart
   both workloads:
   ```bash
   kubectl -n truenas-csi rollout restart deployment/truenas-csi-controller
   kubectl -n truenas-csi rollout restart daemonset/truenas-csi-node
   ```
3. Replace `TODO` in `helmrelease.yaml`:
   - `truenas.url`: TrueNAS WebSocket URL, e.g. `wss://truenas.example.lan`
   - `truenas.defaultPool`: ZFS pool name
   - for a certificate issued for the TrueNAS host, set
     `truenas.insecureSkipTLS: false` and provide either `truenas.caBundle` or
     `truenas.existingCABundleConfigMap`
4. Set `spec.suspend: false` and let Flux reconcile.

NFS server, iSCSI portal and NVMe-oF portal are derived from `truenas.url` when
left unset. If the NFS data address differs from the API address, set
`truenas.nfsServer` explicitly. Snapshots stay disabled until the external
snapshot controller and its CRDs are installed. External CA ConfigMap content is
also read only at startup; restart both workloads after changing it.

## Scope notes

- `truenas-nfs` is not the default StorageClass; `openebs-hostpath` remains the
  default.
- `Retain` keeps the TrueNAS dataset and NFS share after PVC deletion. Remove
  them manually in TrueNAS after deleting the released PV.
- The node DaemonSet needs host network access to the TrueNAS API and storage
  network. Only the controller and node plugins connect to the TrueNAS API.
- Volume creation for `truenas-nfs` sets a ZFS `refquota` on each dataset; NFS
  clients mount the export at the node level.

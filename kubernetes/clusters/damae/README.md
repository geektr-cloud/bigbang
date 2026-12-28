# damae 集群

## ACME Hub

使用 `acmehub-syncer`（chart `0.2.0`，`https://anitya.net/charts/acmehub`）从 `https://acme.geektr.cloud` 同步 TLS 证书到集群 Secret，安装于 `acmehub-system`，并创建集群级消费者 `ClusterACMEHubConsumer/default-consumer`。`acmeHubAllowedEndpoints` 限制为 `https://acme.geektr.cloud`，不配置代理。

### 凭据

`kubernetes/init/damae/5.creds.sh` 交互输入 DSN（格式 `acmehub://<consumer-id>:<token>@acme.geektr.cloud`，token 需按 SDK 规则做 percent-encoding），创建 `acmehub-system/acme-hub-default-dsn`（key 为 `dsn`）。真实 DSN/token 不得提交到 Git；集群已 bootstrap 时运行 `5.creds.sh` 即可更新 Secret。

### 申请证书

在目标 namespace 创建 `ACMEHubCertificate`，引用 `ClusterACMEHubConsumer/default-consumer`：

```yaml
apiVersion: acme.geektr.cloud/v1alpha1
kind: ACMEHubCertificate
metadata:
  name: example
  namespace: default
spec:
  consumerRef:
    kind: ClusterACMEHubConsumer
    name: default-consumer
  secretName: example-tls
  domains:
    - example.geektr.co
```

operator 会创建并续期 `kubernetes.io/tls` Secret `example-tls`，并要求 Secret 带 `acme.geektr.cloud/managed: "true"` 或由该 `ACMEHubCertificate` 控制，否则不会覆盖已有 Secret。

## KubeVirt CDI

使用 CDI（`v1.67.0`，`https://anitya.net/gh-proxy` 镜像）为 KubeVirt 提供 DataVolume 镜像导入能力，安装于 `cdi` namespace；与 KubeVirt 一起由 `kubevirt-install`（operator/CRD）和 `kubevirt-config`（KubeVirt/CDI CR）管理。

- `scratchSpaceStorageClass` 使用基于本地 openebs hostpath 的专用类 `openebs-hostpath-cdi-scratch`（`reclaimPolicy: Delete`，与默认 `openebs-hostpath` 共用 `/var/openebs/local`），导入结束后自动回收 scratch PV；DataVolume 未显式指定存储类时使用默认 `openebs-hostpath`。`kubevirt-config` 通过 `dependsOn` 等待 `openebs` Flux Kustomization Ready 后再应用 CDI/StorageProfile/StorageClass。
- CDI 未内置识别 `openebs.io/local` provisioner，因此配置了 `StorageProfile/openebs-hostpath` 的 `claimPropertySets`（`ReadWriteOnce` + `Filesystem`），否则未显式写 `accessModes` 的 DataVolume 无法创建 PVC；`Recognized=False/UnrecognizedProvisioner` 状态会保留，`status.claimPropertySets` 有值即生效。
- 不启用 `HonorWaitForFirstConsumer` feature gate（上游默认开启）：`openebs-hostpath`、`zfs-*` 均为 `WaitForFirstConsumer`，启用后 DataVolume 会停在 `PendingPopulation`。
- CDI 控制面组件允许调度到 control-plane；导入、克隆等 workload Pod 不添加 control-plane 容忍，避免在 control-plane 节点创建 node-local hostpath PV 后，VM 因节点亲和性无法在 worker 上使用该卷。
- `openebs-hostpath` 的 `reclaimPolicy` 为 `Retain`，删除 DataVolume/PVC 后对应 PV 与本地数据会保留，需要确认后手动清理。

## TrueNAS CSI

使用 `truenas-csi`（chart `1.4.0`，`https://anitya.net/charts/truenas-csi`）将 PVC 动态供给到 TrueNAS SCALE 的 `primary`（HDD）和 `flash`（NVMe）池。`truenas.url` 固定为 `wss://index.geektr.co`，`defaultPool` 为 `flash`，当前 `insecureSkipTLS: true`；卷路径为 `<pool>/kubernetes/damae/volumes/<pvc-name>`。

### StorageClass

全部为非默认类（默认仍为 `openebs-hostpath`），均使用 `reclaimPolicy: Retain`、`allowVolumeExpansion: true`、`volumeBindingMode: WaitForFirstConsumer`。

| Pool | StorageClass | 协议 | 参数 / 用途 |
| --- | --- | --- | --- |
| `primary` | `zfs-tank` | NFS | 通用 RWX，LZ4，`zfs.atime=off`，`mountOptions: hard`，仅允许节点 `10.1.2.26,10.1.2.27` |
| `primary` | `zfs-oss` | NVMe-oF | 大对象顺序写，`volblocksize=128K`，`logbias=throughput`，thin，`mountOptions: noatime` |
| `flash` | `zfs-flash` | NFS | 通用 RWX，LZ4，`zfs.atime=off`，`mountOptions: hard`，仅允许节点 `10.1.2.26,10.1.2.27` |
| `flash` | `zfs-postgres` | NVMe-oF | `volblocksize=16K`，`logbias=latency`，thin，`mountOptions: noatime` |
| `flash` | `zfs-mysql` | NVMe-oF | `volblocksize=16K`，`logbias=throughput`，thin，`mountOptions: noatime` |
| `flash` | `zfs-redis` | NVMe-oF | `volblocksize=16K`，`logbias=throughput`，thin，`mountOptions: noatime` |
| `flash` | `zfs-win` | NVMe-oF | KubeVirt Windows 裸块，`volblocksize=64K`，`logbias=latency`，thin |
| `flash` | `zfs-linux` | NVMe-oF | KubeVirt Linux 裸块，`volblocksize=16K`，`logbias=latency`，thin |

- 所有 NVMe-oF 卷均为 `sparse=true`（thin provisioning），需监控 pool 余量，pool 写满可能导致卷写入失败。
- `zfs-win` 的 guest 必须使用 **64K NTFS**（64K 分配单元）格式化；`zfs-win`、`zfs-linux` 的 PVC 必须设置 `volumeMode: Block`。
- NFS 导出仅允许节点 `10.1.2.26`、`10.1.2.27`（`nfs.hosts`）。NVMe-oF 不设置 `nvmeof.hostNQN`（chart 只支持单 NQN，两个节点需留空）；TrueNAS preinit 的 nftables 表 `nvmeof_guard` 限制 TCP `4420` 仅允许 `10.1.1.14`、`10.1.2.26`、`10.1.2.27`。
- `Retain` 会在 PVC 删除后保留 TrueNAS 上的 dataset/ZVOL 与 NFS share，需手动清理。

### TrueNAS `zfs.*` 修复

TrueNAS 25.10 的 `pool.dataset.create` 不接受 driver 传入的 `properties` 字段（报错 `data.VOLUME.properties: Extra inputs are not permitted`），需在 TrueNAS 主机 `index` 上执行以下补丁：

```bash
curl -fsSL https://gist.geektr.co/geektr/fix-truenas/raw/HEAD/patch-truenas-zfs-properties.py | ssh index 'sudo -n python3 -'
```

### 凭据

`kubernetes/init/damae/5.creds.sh` 通过 `systemd-ask-password --echo=masked` 交互输入 API key，并创建 `truenas-csi/truenas-api-credentials`（`api-key`），供 chart 的 `truenas.existingSecret` 使用；真实 key 不得提交到 Git。集群已 bootstrap 时，运行 `5.creds.sh` 后 reconcile Flux Kustomization（或等待下次 reconcile）。API key 仅在 Pod 启动时读取，轮换后需重启：

```bash
kubectl -n truenas-csi rollout restart deployment/truenas-csi-controller
kubectl -n truenas-csi rollout restart daemonset/truenas-csi-node
```

### 启用前检查

1. 每个节点安装 `nfs-common`、`open-iscsi`、`nvme-cli`。node DaemonSet 会以 `Directory` 挂载宿主机 `/etc/iscsi`，即使只用 NFS 也必须安装 `open-iscsi`。`kubernetes/init/damae/2.kubernetes.sh` 已为新节点加入这些包，现有节点需手动安装。
2. TrueNAS 需为 **25.10.0+**；确认 `NFS` 与 `NVMe-oF` 服务已运行并设为自动启动，`primary`、`flash` 池状态正常。API key 需能读取 pool、管理 dataset、NFS share 和 NVMe-oF（Sharing Admin 可用，Readonly Admin 不可用）。
3. 若已配置证书，可将 `install/helmrelease.yaml` 中的 `truenas.insecureSkipTLS` 改为 `false`，并提供 `truenas.caBundle` 或 `truenas.existingCABundleConfigMap`；CA 内容同样只在 Pod 启动时读取，变更后需重启上述工作负载。
4. `nfsServer`、iSCSI portal 未显式设置时由 `truenas.url` 推导；若 NFS 数据地址与 API 地址不同，需显式设置 `truenas.nfsServer`。`nvmeofPortal` 已固定为 `10.1.1.15:4420`，因为 TrueNAS 要求 NVMe-oF port 地址为 IP 字面量，不能使用域名。
5. 快照功能保持关闭，直到安装外部 snapshot controller 及其 CRD。
6. 节点 DaemonSet 需要 host 网络访问 TrueNAS API 与存储网络；NFS 卷创建时会在对应 dataset 上设置 `refquota`，NFS 客户端在节点层挂载导出。

## Metrics Server

使用 `metrics-server`（chart `3.14.0`，`https://anitya.net/charts/metrics-server`）部署到 `kube-system`，提供 `metrics.k8s.io` API，供 `kubectl top` 与 HPA 使用。kubeadm 节点的 kubelet serving 证书为自签，因此启用 `--kubelet-insecure-tls`；Deployment 允许但不强制调度到 control-plane（单副本）。部署后可用 `kubectl get apiservice v1beta1.metrics.k8s.io` 和 `kubectl top nodes` 验证。

## HAMi

使用 `hami`（chart `2.11.1`，`https://anitya.net/charts/hami`）部署到 `kube-system`，通过 HAMi-core 提供 NVIDIA GPU 显存/算力切分（RTX 2060 / 3060 不支持 MIG，无需 vGPU 授权）。节点预置见 `kubernetes/init/damae/6.nvidia.sh`：NVIDIA 620 open headless 驱动 + `nvidia-container-toolkit`，containerd 默认 runtime 设为 `nvidia`，因此未设置 `devices.nvidia.runtimeClassName`。

`devicePlugin` 只调度到带 `gpu=on` 标签的节点，两台 GPU 节点需标记：

```bash
kubectl label node ikaros gpu=on
kubectl label node tomoyo gpu=on
```

- `devicePlugin` 与 `scheduler` 均容忍 control-plane taint；`ikaros` 的 RTX 3060 也会注册为可调度 GPU。
- `devicePlugin.nvidiaDriverRoot: /` 使用宿主机驱动；`devicePlugin.service.type: ClusterIP` 仅集群内暴露 vGPU monitor metrics。
- `scheduler.overwriteEnv: "true"` 为未申请 `nvidia.com/gpu` 的容器注入 `NVIDIA_VISIBLE_DEVICES=none`，避免默认 nvidia runtime 下 CUDA 镜像绕过 HAMi；`kube-system` namespace 跳过 webhook。webhook `failurePolicy` 保持默认 `Ignore`：HAMi 不可用时不会阻塞其他 namespace 的 Pod 创建/更新，但此时无法注入 `NVIDIA_VISIBLE_DEVICES=none`；若需要严格隔离可改为 `Fail`。
- 共享申请在 `limits` 中同时写 `nvidia.com/gpu`、`nvidia.com/gpumem`（MiB）和 `nvidia.com/gpucores`（百分比）；只请求 `nvidia.com/gpu` 时默认独占整卡。

验证：

```bash
kubectl -n kube-system get pods -l app.kubernetes.io/instance=hami
kubectl -n kube-system rollout status deployment/hami-scheduler
kubectl -n kube-system rollout status daemonset/hami-device-plugin
```

## ExternalDNS

使用 `external-dns`（chart `1.24.0`，`https://anitya.net/charts/external-dns`）在 `external-dns` namespace 部署两套实例，分别通过资源注解中的 `external-dns.alpha.kubernetes.io/visibility` 选择记录：

- `external-dns-internet`：Cloudflare provider，匹配 `visibility=internet`，`cloudflare-proxied=false`（仅 DNS，不经过 Cloudflare 代理）。
- `external-dns-intranet`：MikroTik provider（webhook sidecar `mirceanton/external-dns-provider-mikrotik:v1.6.3`），匹配 `visibility=intranet`。

两套实例均限制 `domainFilters` 为 `geektr.co`、`geektr.cloud`，显式设置 `annotationPrefix: external-dns.alpha.kubernetes.io/` 以沿用旧注解前缀，使用 `policy: sync`、`registry: txt` 和各自的 `txtOwnerId`，默认监听 `Service`/`Ingress` 源；本部署约定资源显式添加 `external-dns.alpha.kubernetes.io/hostname` 和对应的 `visibility` 注解，例如：

```yaml
metadata:
  annotations:
    external-dns.alpha.kubernetes.io/hostname: app.geektr.co
    external-dns.alpha.kubernetes.io/visibility: internet
```

### 凭据

`kubernetes/init/damae/5.creds.sh` 交互输入凭据并创建以下 Secret：

- `external-dns/external-dns-cloudflare`：key `api-token`（`CF_API_TOKEN`，需要 Zone Read 与 DNS Edit 权限）。
- `external-dns/external-dns-mikrotik`：keys `base-url`、`username`、`password`、`skip-tls-verify`（RouterOS API/HTTPS；按 RouterOS 证书情况填写 `true`/`false`，`true` 会关闭证书校验，生产环境优先使用有效证书）。RouterOS 用户需要 `api`、`rest-api`、`read`、`write` 权限。

真实凭据不得提交到 Git；创建 Secret 后，Pod 启动时会读取，轮换后执行 `kubectl -n external-dns rollout restart deployment/external-dns-internet deployment/external-dns-intranet`。

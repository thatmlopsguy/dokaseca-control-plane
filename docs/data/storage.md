# Storage

This document describes the storage architecture used in the DoKa Seca, focusing on how RustFS running in Docker is used
to provide S3-compatible object storage for various components.

## RustFS Object Storage

[RustFS](https://rustfs.com/) is a high-performance, S3-compatible object storage system written in Rust.
It provides persistent storage for several platform components.

### Architecture

RustFS runs as a Docker container outside the Kubernetes cluster, providing S3-compatible storage that Kubernetes
services connect to:

```ascii
┌──────────────────┐           ┌───────────────────────────┐
│ Docker Host      │           │ Kubernetes Cluster        │
│                  │           │                           │
│ ┌──────────────┐ │  access   │  ┌─────────┐ ┌─────────┐  │
│ │ RustFS Server│◄├───────────┤►◄│ Service │ │ Service │  │
│ └──────────────┘ │           │  └─────────┘ └─────────┘  │
└──────────────────┘           └───────────────────────────┘
        │
        ▼
┌─────────────────────────────────────────────────┐
│                  S3 Buckets                     │
│                                                 │
│  ┌────────┐ ┌──────┐ ┌───────┐ ┌─────────────┐  │
│  │ velero │ │ loki │ │ tempo │ │ thanos/mimir│  │
│  └────────┘ └──────┘ └───────┘ └─────────────┘  │
│  ┌────────┐ ┌────────┐ ┌────────┐ ┌──────────┐  │
│  │ mlflow │ │ milvus │ │ harbor │ │   ...    │  │
│  └────────┘ └────────┘ └────────┘ └──────────┘  │
└─────────────────────────────────────────────────┘
```

### Installation

RustFS is defined in [`docker/compose/storage.compose.yml`](https://github.com/thatmlopsguy/dokaseca-control-plane/blob/main/docker/compose/storage.compose.yml):

```bash
docker compose --profile storage up -d rustfs
```

This starts a RustFS server accessible at:

- S3 API endpoint: `http://localhost:9080` (for S3 clients)
- Web Console: `http://localhost:9081` (for administration)

The admin credentials come from `RUSTFS_ACCESS_KEY` / `RUSTFS_SECRET_KEY` (defaults: `rustfsadmin` / `rustfssecret`).
Change them for anything other than local development.

### Creating Buckets and Users

Buckets, per-bucket users and bucket-scoped policies are created by
[`scripts/rustfs-create-users.sh`](https://github.com/thatmlopsguy/dokaseca-control-plane/blob/main/scripts/rustfs-create-users.sh),
using the [RustFS CLI (`rc`)](https://github.com/rustfs/cli).

1. Install `rc` (see the [releases page](https://github.com/rustfs/cli/releases), `brew install rustfs/tap/rc` or
   `cargo install rustfs-cli`).
2. Set the per-bucket credentials in `.secrets` (copy `.secrets.example`). Each bucket has a
   `RUSTFS_<BUCKET>_USER` / `RUSTFS_<BUCKET>_PASSWORD` pair; buckets with an empty password are skipped.
3. Run the script (environment loaded by direnv from `.envrc` / `.secrets`):

```bash
./scripts/rustfs-create-users.sh
```

For each bucket the script:

- creates the bucket (if it does not exist),
- creates (or updates) a `<user>_policy` policy granting `GetObject`, `PutObject`, `DeleteObject`, `ListBucket` and
  `GetBucketLocation` on that bucket only,
- creates (or updates) the user and attaches the policy.

The script is idempotent and can be re-run safely. Optional overrides: `RUSTFS_ENDPOINT`
(default `http://localhost:9080`), `RUSTFS_ACCESS_KEY`, `RUSTFS_SECRET_KEY` and `RC_ALIAS` (default `local`).

To create a bucket manually:

```bash
rc alias set local http://localhost:9080 rustfsadmin rustfssecret
rc bucket create local/<bucket> --ignore-existing
```

### Bucket Configuration

Each service has a dedicated bucket and user:

| Service          | Bucket Name     | Credentials (`.secrets`)                 | Purpose                                   |
|------------------|-----------------|------------------------------------------|-------------------------------------------|
| Velero           | velero          | `RUSTFS_VELERO_*`                        | Kubernetes backup and restore             |
| Loki             | loki            | `RUSTFS_LOKI_*`                          | Log chunks, index and ruler storage       |
| Tempo            | tempo           | `RUSTFS_TEMPO_*`                         | Distributed tracing storage               |
| Victoria Metrics | victoriametrics | `RUSTFS_VICTORIA_METRICS_*`              | Long-term metrics storage / backups       |
| Victoria Traces  | victoriatraces  | `RUSTFS_VICTORIA_TRACES_*`               | Long-term traces storage                  |
| Victoria Logs    | victorialogs    | `RUSTFS_VICTORIA_LOGS_*`                 | Long-term logs storage                    |
| Thanos           | thanos          | `RUSTFS_THANOS_*`                        | Long-term Prometheus metric blocks        |
| Mimir            | mimir           | `RUSTFS_MIMIR_*`                         | Metric blocks, ruler and alertmanager     |
| Cortex           | cortex          | `RUSTFS_CORTEX_*`                        | Metric blocks storage                     |
| Pyroscope        | pyroscope       | `RUSTFS_PYROSCOPE_*`                     | Continuous profiling storage              |
| Parca            | parca           | `RUSTFS_PARCA_*`                         | Continuous profiling storage              |
| OpenSearch       | opensearch      | `RUSTFS_OPENSEARCH_*`                    | Index snapshots                           |
| Falco Sidekick   | falcosidekick   | `RUSTFS_FALCOSIDEKICK_*`                 | Falco security event archive              |
| ReportPortal     | reportportal    | `RUSTFS_REPORT_PORTAL_*`                 | Test reports and attachments              |
| MLflow           | mlflow          | `RUSTFS_MLFLOW_*`                        | Experiment artifacts and models           |
| Langfuse         | langfuse        | `RUSTFS_LANGFUSE_*`                      | Event and media storage                   |
| Milvus           | milvus          | `RUSTFS_MILVUS_*`                        | Vector segments and index files           |
| Airflow          | airflow         | `RUSTFS_AIRFLOW_*`                       | Remote task logs                          |
| Argo Workflows   | argoworkflows   | `RUSTFS_ARGO_WORKFLOWS_*`                | Workflow artifacts and archived logs      |
| Harbor           | harbor          | `RUSTFS_HARBOR_*`                        | Container image registry storage          |
| ChartMuseum      | chartmuseum     | `RUSTFS_CHARTMUSEUM_*`                   | Helm chart repository storage             |

To add a bucket for a new tool, append a `bucket:RUSTFS_<PREFIX>` entry to the `BUCKETS` array in the script, add the
matching `RUSTFS_<PREFIX>_USER` / `RUSTFS_<PREFIX>_PASSWORD` entries to `.secrets.example`, and update this table.

## Service Integrations

Services running inside kind clusters reach RustFS through the Docker host (or the `rustfs` container name on the
`kind` network) on port `9000`; from the host use `http://localhost:9080`. Always use path-style addressing and the
per-bucket user credentials, never the admin keys.

### Velero Backup and Restore

[Velero](https://velero.io/) uses RustFS for storing Kubernetes cluster backups (see [backup](../backup.md)):

```bash
velero install \
  --provider aws \
  --plugins velero/velero-plugin-for-aws:v1.7.0 \
  --bucket velero \
  --secret-file ./credentials-velero \
  --use-volume-snapshots=false \
  --backup-location-config region=us-east-1,s3ForcePathStyle="true",s3Url=http://<docker-host-ip>:9080
```

### Loki Log Storage

[Loki](https://grafana.com/oss/loki/) is configured to use RustFS for persistent log storage:

```yaml
loki:
  storage:
    bucketNames:
      chunks: loki
      ruler: loki
      admin: loki
    type: s3
    s3:
      endpoint: <docker-host-ip>:9080
      region: us-east-1
      accessKeyId: <RUSTFS_LOKI_USER>
      secretAccessKey: <RUSTFS_LOKI_PASSWORD>
      s3ForcePathStyle: true
      insecure: true
```

### Tempo Tracing Backend

[Tempo](https://grafana.com/oss/tempo/) uses RustFS for storing distributed traces:

```yaml
tempo:
  storage:
    trace:
      backend: s3
      s3:
        endpoint: <docker-host-ip>:9080
        bucket: tempo
        access_key: <RUSTFS_TEMPO_USER>
        secret_key: <RUSTFS_TEMPO_PASSWORD>
        forcepathstyle: true
        insecure: true
```

### Thanos / Mimir / Cortex Long-term Metrics

These all use the Thanos `objstore` S3 client configuration (shown for Thanos; Mimir and Cortex use the equivalent
`blocks_storage.s3` settings with their own bucket and credentials):

```yaml
type: S3
config:
  bucket: thanos
  endpoint: <docker-host-ip>:9080
  access_key: <RUSTFS_THANOS_USER>
  secret_key: <RUSTFS_THANOS_PASSWORD>
  insecure: true
```

### Milvus Vector Database

[Milvus](https://milvus.io/) requires S3-compatible storage; disable the bundled MinIO and point it at RustFS:

```yaml
minio:
  enabled: false
externalS3:
  enabled: true
  host: <docker-host-ip>
  port: 9080
  bucketName: milvus
  accessKey: <RUSTFS_MILVUS_USER>
  secretKey: <RUSTFS_MILVUS_PASSWORD>
  useSSL: false
```

### Argo Workflows Artifacts

```yaml
artifactRepository:
  s3:
    bucket: argoworkflows
    endpoint: <docker-host-ip>:9080
    insecure: true
    accessKeySecret:
      name: argo-workflows-s3
      key: accesskey
    secretKeySecret:
      name: argo-workflows-s3
      key: secretkey
```

## ReportPortal Dependencies

ReportPortal relies on S3-compatible object storage. Use RustFS as described above or a cloud-based alternative such as
AWS S3 or Azure Blob Storage:

```yaml
reportportal:
  objectStorage:
    endpoint: http://<docker-host-ip>:9080
    accessKey: <RUSTFS_REPORT_PORTAL_USER>
    secretKey: <RUSTFS_REPORT_PORTAL_PASSWORD>
    bucket: reportportal
```

## References

- [RustFS Documentation](https://docs.rustfs.com/)
- [RustFS CLI (`rc`)](https://github.com/rustfs/cli)
- [Velero AWS plugin (S3-compatible)](https://github.com/vmware-tanzu/velero-plugin-for-aws)
- [Loki Storage](https://grafana.com/docs/loki/latest/operations/storage/)
- [Tempo Storage](https://grafana.com/docs/tempo/latest/configuration/s3/)
- [Thanos Object Storage](https://thanos.io/tip/thanos/storage.md/)
- [Mimir Object Storage](https://grafana.com/docs/mimir/latest/configure/configure-object-storage-backend/)
- [Milvus External S3](https://milvus.io/docs/deploy_s3.md)
- [Argo Workflows Artifact Repository](https://argo-workflows.readthedocs.io/en/latest/configure-artifact-repository/)
- [ReportPortal Object Storage](https://reportportal.io/docs/installation-steps/DeployWithKubernetes#install-the-chart-with-dependencies)

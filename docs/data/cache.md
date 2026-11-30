# Cache & Key-Value Stores for DoKa Seca Platform Services (Redis / Valkey)

This document describes the supported caching and key-value store options in DoKa Seca.

DoKa Seca supports both [Redis](https://redis.io/) and [Valkey](https://valkey.io/) (the Linux Foundation, BSD-licensed
fork of Redis) for caching, session storage, and lightweight key-value needs. Valkey is wire-compatible with Redis, so
every service below can use either engine by pointing its Redis host/port at the Valkey instance.

## Supported Use Cases

- Caching (application-level caches, response caching)
- Session storage
- Pub/Sub and lightweight message passing for addons (e.g. Langfuse instrumentation)
- Feature flags and small metadata stores

## Local Instances

Both engines are part of the `messaging` Docker Compose profile (see [docker/README.md](https://github.com/thatmlopsguy/dokaseca-control-plane/blob/main/docker/README.md)):

| Engine | Container | Host port | Admin UI                                     | Admin password variable |
|--------|-----------|-----------|----------------------------------------------|-------------------------|
| Redis  | `redis`   | `6379`    | RedisInsight - <http://localhost:5540>       | `REDIS_PASSWORD`        |
| Valkey | `valkey`  | `6380`    | Valkey Admin - <http://localhost:6381>       | `VALKEY_PASSWORD`       |

```bash
docker compose --profile messaging up -d redis valkey
```

Inside the `kind` network the services are reachable as `redis:6379` and `valkey:6379`.

## Services that require Redis / Valkey

| Service       | Purpose                                                                            | Username             | Default Password         |
|---------------|------------------------------------------------------------------------------------|----------------------|--------------------------|
| Langfuse      | Pub/Sub, ephemeral queues, and worker coordination for instrumentation and addons  | `langfuse_user`      | `langfuse_password`      |
| LiteLLM       | Response caching and router coordination (rate limits, load balancing)             | `litellm_user`       | `litellm_password`       |
| Airflow       | Celery Redis broker/backend for task queues and scheduler coordination             | `airflow_user`       | `airflow_password`       |
| Dagster       | Celery broker/backend (`dagster-celery`) for run and step queues                   | `dagster_user`       | `dagster_password`       |
| Superset      | Caching, Celery broker, and async query results                                    | `superset_user`      | `superset_password`      |
| Harbor        | Caching, job service queues, and session storage                                   | `harbor_user`        | `harbor_password`        |
| Uptrace       | Caching and lightweight coordination for distributed tracing and observability     | `uptrace_user`       | `uptrace_password`       |
| Feast         | Online feature store                                                               | `feast_user`         | `feast_password`         |
| Falcosidekick | Redis output for Falco alert processing and forwarding                             | `falcosidekick_user` | `falcosidekick_password` |
| Gitea         | Caching, session storage, and queues                                               | `gitea_user`         | `gitea_password`         |
| Forgejo       | Caching, session storage, and queues                                               | `forgejo_user`       | `forgejo_password`       |
| Authelia      | Session storage (required for highly-available deployments)                        | `authelia_user`      | `authelia_password`      |
| OneUptime     | Caching and queues (required)                                                      | `oneuptime_user`     | `oneuptime_password`     |
| Atlantis      | Locking database (`locking-db-type: redis`) for multi-replica deployments          | `atlantis_user`      | `atlantis_password`      |
| Dapr          | State store and pub/sub component backend                                          | `dapr_user`          | `dapr_password`          |
| Portkey       | Gateway response caching                                                           | `portkey_user`       | `portkey_password`       |

!!! note
    Argo CD ships and manages its own bundled Redis and does not need a user on the shared instance.

## Creating Service Users

Each service gets a dedicated ACL user. Use [`scripts/create-redis-users.sh`](https://github.com/thatmlopsguy/dokaseca-control-plane/blob/main/scripts/create-redis-users.sh)
to create them on Redis, Valkey, or both:

```bash
./scripts/create-redis-users.sh           # Redis (default)
./scripts/create-redis-users.sh valkey    # Valkey
./scripts/create-redis-users.sh all       # Redis and Valkey
CACHE_ENGINE=valkey ./scripts/create-redis-users.sh
```

The script:

- runs `redis-cli` / `valkey-cli` inside the container (whichever is available, preferring the engine's native CLI);
- auto-detects the admin password from the container's `REDIS_PASSWORD` / `VALKEY_PASSWORD` environment variable;
- is idempotent: re-running it resets each user's password to the configured value;
- grants each user access to all keys, commands, and pub/sub channels (`~* &* +@all`), which pub/sub-based
  services such as Celery, Langfuse, and Dapr require.

### Environment Variables

Variables use the `REDIS_` prefix for Redis and the `VALKEY_` prefix for Valkey (`<P>` below):

| Variable                                        | Default                                 | Description                          |
|-------------------------------------------------|-----------------------------------------|--------------------------------------|
| `<P>_CONTAINER`                                 | `redis` / `valkey`                      | Container name                       |
| `<P>_ADMIN_USER`                                | `default`                               | Admin user used to run `ACL SETUSER` |
| `<P>_PASSWORD`                                  | auto-detected from the container        | Admin password                       |
| `<P>_<SERVICE>_USER` / `<P>_<SERVICE>_PASSWORD` | `<service>_user` / `<service>_password` | Per-service credential overrides     |

`<SERVICE>` is one of `LANGFUSE`, `LITELLM`, `AIRFLOW`, `DAGSTER`, `SUPERSET`, `HARBOR`, `UPTRACE`, `FEAST`,
`FALCOSIDEKICK`, `GITEA`, `FORGEJO`, `AUTHELIA`, `ONEUPTIME`, `ATLANTIS`, `DAPR`, or `PORTKEY`. For example:

```bash
VALKEY_LANGFUSE_PASSWORD='s3cr3t' ./scripts/create-redis-users.sh valkey
```

### Verifying a User

```bash
docker exec redis  redis-cli  --user langfuse_user -a langfuse_password PING
docker exec valkey valkey-cli --user langfuse_user -a langfuse_password PING
```

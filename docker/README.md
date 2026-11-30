# Docker Compose Services

This directory contains the complete Docker infrastructure for the project.
The root `docker-compose.yml` file assembles the services, which are split by domain under [`compose/`](./compose) and
pulled in with Compose `include`.

The services included in this setup cover a wide range of functionalities, from infrastructure and databases to
monitoring and messaging.

| Service        | Localhost Endpoint                               |
|----------------|--------------------------------------------------|
| Portainer      | [http://localhost:9002](http://localhost:9002)   |
| Dockhand       | [http://localhost:3001](http://localhost:3001)   |
| Maintenant     | [http://localhost:8071](http://localhost:8071)   |
| Vault          | [http://localhost:8200](http://localhost:8200)   |
| OpenBAO        | [http://localhost:8201](http://localhost:8201)   |
| Keycloak       | [http://localhost:8080](http://localhost:8080)   |
| RustFS Console | [http://localhost:9081](http://localhost:9081)   |
| Prometheus     | [http://localhost:9090](http://localhost:9090)   |
| Grafana        | [http://localhost:3000](http://localhost:3000)   |
| Redis          | [http://localhost:6379](http://localhost:6379)   |
| RedisInsight   | [http://localhost:5540](http://localhost:5540)   |
| Valkey         | [http://localhost:6380](http://localhost:6380)   |
| Valkey Admin   | [http://localhost:6381](http://localhost:6381)   |
| ClickHouse     | [http://localhost:8123](http://localhost:8123)   |
| Postgres       | [http://localhost:5432](http://localhost:5432)   |
| pgAdmin        | [http://localhost:5050](http://localhost:5050)   |
| MySQL          | [http://localhost:3306](http://localhost:3306)   |
| MongoDB        | [http://localhost:27017](http://localhost:27017) |
| Mongo Express  | [http://localhost:8081](http://localhost:8081)   |
| RabbitMQ       | [http://localhost:15672](http://localhost:15672) |
| Dozzle         | [http://localhost:8085](http://localhost:8085)   |

## Compose files

| File                                                         | Services                                                     |
|--------------------------------------------------------------|--------------------------------------------------------------|
| [`admin.compose.yml`](./compose/admin.compose.yml)           | Portainer, Dockhand, Maintenant, Atlantis                    |
| [`secrets.compose.yml`](./compose/secrets.compose.yml)       | Vault, OpenBAO                                               |
| [`databases.compose.yml`](./compose/databases.compose.yml)   | Postgres, pgAdmin, MySQL, MongoDB, Mongo Express, ClickHouse |
| [`identity.compose.yml`](./compose/identity.compose.yml)     | Keycloak                                                     |
| [`storage.compose.yml`](./compose/storage.compose.yml)       | RustFS                                                       |
| [`monitoring.compose.yml`](./compose/monitoring.compose.yml) | Dozzle, Prometheus, Grafana                                  |
| [`messaging.compose.yml`](./compose/messaging.compose.yml)   | Redis, RedisInsight, Valkey, Valkey Admin, RabbitMQ          |

To add a service, put it in the matching file (or a new `<domain>.compose.yml` added to the `include` list in the
root `docker-compose.yml`). Each file must declare the volumes and networks it uses, and relative bind-mount paths
resolve from `docker/compose/` (e.g. `../postgres/init`). Keep the `.compose.yml` suffix so Dependabot detects the file.

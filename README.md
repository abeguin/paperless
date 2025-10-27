# Paperless

This repository store my local configuration of [paperless-ngx](https://docs.paperless-ngx.com/) with: 

- One configuration for Kleis.
- One configuration for my personal files. 

Paperless-ngx can be installed and run with docker compose or in a K8s cluster.

## Docker

There is 3 docker compose files: 

1. docker-compose.kleis.yaml: for Kleis paperless instance.
2. docker-compose.afo.yaml: for my personal paperless instance.
3. docker-compose.proxy.yaml: to deploy a treafik proxy (optional)


### Start paperless 

```bash
docker compose -f $GIT_ROOT/docker/docker-compose.kleis.yaml up -d
```

This will start the paperless instance with the configuration for Kleis, mounting data, media, export and consume local folders in `/Users/afo/paperless/kleis`

### Optional proxy

```bash 
docker compose -f $GIT_ROOT/docker/docker-compose.proxy.yaml up -d
```

Edit `/etc/hosts` with: 

```bash
127.0.0.1 kleis.paperless
127.0.0.1 afo.paperless
```

This will allow to access paperless with `http://kleis.paperless` and `http://afo.paperless`


## K8s

Like the docker compose version, there is a k8s folder with the configuration for Kleis and my personal instance.
Each instance is deployed in a dedicated namespace.
Redis and postgres are deployed with helm, while the rest of the stack is deployed with kubectl deployments.

### First time setup

```bash
kubectl create ns paperless-kleis
kubectl create ns paperless-afo
```

```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
```

#### Install redis

```bash
helm install redis bitnami/redis \
--namespace paperless-afo \
--set auth.enabled=false
```

#### Install postgres

```bash 
kubectl create secret generic paperless-db-secret \
  --from-literal=postgres-password=$(openssl rand -base64 32) \
  --from-literal=username=paperless \
  --from-literal=password=$(openssl rand -base64 32) \
  --from-literal=database=paperless \
  -n paperless-kleis
```

```bash
helm install db bitnami/postgresql \
  --namespace paperless-kleis \
  -f $GIT_ROOT/k8s/postgres-values.yaml
```

```bash
kubectl create secret generic paperless-db-secret \
  --from-literal=postgres-password=$(openssl rand -base64 32) \
  --from-literal=username=paperless \
  --from-literal=password=$(openssl rand -base64 32) \
  --from-literal=database=paperless \
  -n paperless-afo
```

```bash
helm install db bitnami/postgresql \
  --namespace paperless-afo \
  -f $GIT_ROOT/k8s/postgres-values.yaml
```

#### Install paperless

```bash
kubectl apply -f $GIT_ROOT/k8s/paperless-afo.yaml
```

```bash
kubectl apply -f $GIT_ROOT/k8s/paperless-kleis.yaml
```

### Tasks

#### db_connect_afo

```bash
kubectl run pg-client --rm -it \
--namespace paperless-afo \
--image=bitnami/postgresql:latest \
--env="PGPASSWORD=$(kubectl get secret paperless-db-secret -n paperless-afo -o jsonpath='{.data.postgres-password}' | base64 -d)" \
-- psql -h db-postgresql -U postgres
```

#### db_connect_kleis

```bash
kubectl run pg-client --rm -it \
--namespace paperless-afo \
--image=bitnami/postgresql:latest \
--env="PGPASSWORD=$(kubectl get secret paperless-db-secret -n paperless-afo -o jsonpath='{.data.postgres-password}' | base64 -d)" \
-- psql -h db-postgresql -U postgres
```





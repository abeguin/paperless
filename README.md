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
  --set auth.enabled=false \
  --version 23.2.2
```

```bash
helm install redis bitnami/redis \
  --namespace paperless-kleis \
  --set auth.enabled=false \
  --version 23.2.2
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
  -f $GIT_ROOT/k8s/postgres-values.yaml \
  --version 18.1.3
  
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
  -f $GIT_ROOT/k8s/postgres-values.yaml \
  --version 18.1.3
 
```

#### Install paperless

```bash
kubectl apply -k $GIT_ROOT/k8s/overlays/afo
```

```bash
kubectl apply -k $GIT_ROOT/k8s/overlays/kleis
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


## Backups

There is a cronjob to backup postgresql and media, consume, export and data folders.

### Restore procedure

#### Locate the backup

```bash
ls /Users/afo/paperless/afo/backups
# paperless-backup-20251027_0300.tar.gz
```

#### Extract the backup locally 

```bash
cd /tmp
tar -xzf /Users/afo/paperless/afo/backups/paperless-backup-20251027_0300.tar.gz
```

You'll now have: 

```
/tmp/
├── previous-checksums.txt
├── paperless-db.dump
├── data/
├── media/
├── export/
└── consume/
```

#### Restore the database  

Copy the dump to the postgresql pod:
```bash
kubectl cp /tmp/paperless-db.dump paperless-afo/db-postgresql-0:/tmp/
```

```bash
kubectl exec -it -n paperless-afo svc/db-postgresql -c postgresql -- bash
```

Inside the pod:

```bash
# Drop and recreate database (optional)
psql -U postgres -c "DROP DATABASE IF EXISTS paperless;"
psql -U postgres -c "CREATE DATABASE paperless OWNER paperless;"

# Restore
pg_restore -U paperless -d paperless < /tmp/paperless-db.dump
```

#### Restore the media, export and consume folders

Simply copy the folders to the hostPath

```bash
sudo cp -r /tmp/data/* /Users/afo/paperless/afo/data/
sudo cp -r /tmp/media/* /Users/afo/paperless/afo/media/
sudo cp -r /tmp/export/* /Users/afo/paperless/afo/export/
sudo cp -r /tmp/consume/* /Users/afo/paperless/afo/consume/
```

#### Restart the pod

```bash
kubectl rollout restart deployment/paperless -n paperless-afo
```

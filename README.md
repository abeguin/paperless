# Paperless

This repository store my local configuration of [paperless-ngx](https://docs.paperless-ngx.com/)

## K8s

### Redis

To connect to your Redis server:

1. Run a Redis pod that you can use as a client:

```bash
   kubectl run --namespace paperless-afo redis-client --restart='Never'  --image registry-1.docker.io/bitnami/redis:latest --command -- sleep infinity
```

Use the following command to attach to the pod:

```bash
   kubectl exec --tty -i redis-client --namespace paperless-afo -- bash
```

2. Connect using the Redis&reg; CLI:

```bash
   redis-cli -h redis-master
   redis-cli -h redis-replicas
```

To connect to your database from outside the cluster execute the following commands:

```bash
    kubectl port-forward --namespace paperless-afo svc/redis-master 6379:6379 &
    redis-cli -h 127.0.0.1 -p 6379
```
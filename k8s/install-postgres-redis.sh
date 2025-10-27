


helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

# --- KLEIS ---
kubectl create secret generic paperless-db-secret \
  --from-literal=postgres-password=$(openssl rand -base64 32) \
  --from-literal=username=paperless \
  --from-literal=password=$(openssl rand -base64 32) \
  --from-literal=database=paperless \
  -n paperless-kleis

helm install db bitnami/postgresql \
  --namespace paperless-kleis \
  -f postgres-values.yaml

helm install redis bitnami/redis \
  --namespace paperless-kleis \
  --set auth.enabled=false

# --- AFO ---
kubectl create secret generic paperless-db-secret \
  --from-literal=postgres-password=$(openssl rand -base64 32) \
  --from-literal=username=paperless \
  --from-literal=password=$(openssl rand -base64 32) \
  --from-literal=database=paperless \
  -n paperless-afo

helm install db bitnami/postgresql \
  --namespace paperless-afo \
  -f postgres-values.yaml

helm install redis bitnami/redis \
  --namespace paperless-afo \
  --set auth.enabled=false

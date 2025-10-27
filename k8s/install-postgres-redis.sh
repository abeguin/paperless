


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
  -f postgres-values.yaml \
  --set image.tag=sha256-2b08aaced99e1aff63ec8fff5a07bd0eb2e70cde4769df218d16fa4a542bbd45

helm install redis bitnami/redis \
  --namespace paperless-kleis \
  --set auth.enabled=false \
  --set image.tag=sha256-b9905a48b6726c0d59df323c83db4c6253a00851ab3604d0edcc32e925e3659f

# --- AFO ---
kubectl create secret generic paperless-db-secret \
  --from-literal=postgres-password=$(openssl rand -base64 32) \
  --from-literal=username=paperless \
  --from-literal=password=$(openssl rand -base64 32) \
  --from-literal=database=paperless \
  -n paperless-afo

helm install db bitnami/postgresql \
  --namespace paperless-afo \
  -f postgres-values.yaml \
  --set image.tag=sha256-2b08aaced99e1aff63ec8fff5a07bd0eb2e70cde4769df218d16fa4a542bbd45

helm install redis bitnami/redis \
  --namespace paperless-afo \
  --set auth.enabled=false \
  --set image.tag=sha256-b9905a48b6726c0d59df323c83db4c6253a00851ab3604d0edcc32e925e3659f

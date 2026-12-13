# NorteLog Operations Runbook

## Check Infrastructure Status

```bash
kubectl get nodes
kubectl get pods,svc,hpa,pvc,ingress -n mini-nortelog
```

## Inspect Pod Distribution

```bash
kubectl get pods -n mini-nortelog -o wide
```

## Inspect Events

```bash
kubectl get events -n mini-nortelog --sort-by=.lastTimestamp
```

## Application Logs

```bash
kubectl logs deployment/web -n mini-nortelog
kubectl logs deployment/envios -n mini-nortelog
kubectl logs deployment/postgres -n mini-nortelog
kubectl logs deployment/adminer -n mini-nortelog
```

## Troubleshooting Traefik

```bash
kubectl get ingress -n mini-nortelog
kubectl describe ingress nortelog-ingress -n mini-nortelog
kubectl logs deployment/traefik -n kube-system
```

## HTTP Validation

```bash
make test
```

## Restart Web Deployment

```bash
kubectl rollout restart deployment/web -n mini-nortelog
kubectl rollout status deployment/web -n mini-nortelog
```

## Roll Back Deployment

```bash
kubectl rollout history deployment/web -n mini-nortelog
kubectl rollout undo deployment/web -n mini-nortelog
```

## PostgreSQL Validation

```bash
kubectl exec -n mini-nortelog deployment/postgres -- \
psql -U nortelog -d nortelog -c "SELECT 1;"
```

## Database Backup

```bash
kubectl exec -n mini-nortelog deployment/postgres -- \
pg_dump -U nortelog nortelog > ~/nortelog-backup.sql
```

## Database Restoration

Restore into an appropriate empty database:

```bash
kubectl exec -i -n mini-nortelog deployment/postgres -- \
psql -v ON_ERROR_STOP=1 -U nortelog -d nortelog \
< ~/nortelog-backup.sql
```

## Stop Infrastructure

```bash
make stop
```

## Start Infrastructure

```bash
make start
kubectl wait --for=condition=Ready nodes --all --timeout=180s
make deploy
make test
```

## Complete Removal

WARNING: Cluster deletion destroys local persistent storage.

Create a database backup before executing:

```bash
make destroy
```

## Recovery

```bash
make cluster
make secret
make deploy
make test
```

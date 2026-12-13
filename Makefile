CLUSTER := mini-nortelog
NAMESPACE := mini-nortelog

.PHONY: cluster secret deploy test images stop start destroy

cluster:
	k3d cluster create --config k3d/cluster.yaml
	kubectl wait --for=condition=Ready nodes --all --timeout=180s
	kubectl apply -f k8s/namespace.yaml

secret:
	kubectl create secret generic postgres-secret \
		--from-env-file=.env \
		-n $(NAMESPACE) \
		--dry-run=client -o yaml | kubectl apply -f -

deploy:
	kubectl apply -k k8s/
	kubectl rollout status deployment/web -n $(NAMESPACE) --timeout=180s
	kubectl rollout status deployment/envios -n $(NAMESPACE) --timeout=180s
	kubectl rollout status deployment/postgres -n $(NAMESPACE) --timeout=180s
	kubectl rollout status deployment/adminer -n $(NAMESPACE) --timeout=180s

test:
	curl -fsS -H "Host: web.nortelog.localhost" http://localhost:8080
	curl -fsS -H "Host: envios.nortelog.localhost" http://localhost:8080
	curl -fsS -H "Host: adminer.nortelog.localhost" http://localhost:8080 -o /dev/null

images:
	docker pull nginx:1.31.10-alpine
	docker pull traefik/whoami:v1.11.0
	docker pull postgres:17.7-alpine
	docker pull adminer:4.8.1
	k3d image import nginx:1.31.10-alpine traefik/whoami:v1.11.0 postgres:17.7-alpine adminer:4.8.1 -c $(CLUSTER)

stop:
	k3d cluster stop $(CLUSTER)

start:
	k3d cluster start $(CLUSTER)

destroy:
	k3d cluster delete $(CLUSTER)

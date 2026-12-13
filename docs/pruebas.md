# Infrastructure Validation

## Test Results

| Test | Result | Observation |
|---|---|---|
| Pod self-healing | PASS | Deleted web Pod automatically replaced. |
| Service load balancing | PASS | Requests distributed across multiple Pods. |
| Manual scaling | PASS | Shipment service scaled from 3 to 5 and then 2 replicas. |
| Horizontal autoscaling | PASS | CPU load triggered scaling to 5 replicas. |
| Readiness probe | PASS | Unhealthy container marked as not ready. |
| Liveness probe | PASS | Unhealthy container restarted. |
| Control plane taint | PASS | Pod without toleration could not be scheduled there. |
| Toleration | PASS | Test Pod successfully scheduled on control plane. |
| PostgreSQL persistence | PASS | Records preserved after Pod replacement. |
| Ingress routing | PASS | Three applications accessible through Traefik. |
| Unmatched HTTP host | PASS | HTTP 404 returned. |
| Rollout and rollback | PASS | Deployment revision successfully reverted. |
| Worker failure | PASS WITH LIMITATIONS | Web and shipments responded; Adminer returned HTTP 503. |
| Worker recovery | PASS | All three HTTP services recovered. |
| Cluster stop/start | PASS | All 9 PostgreSQL records preserved. |
| Complete reconstruction | PASS | Infrastructure rebuilt in 57.232 seconds. |
| PostgreSQL smoke test | PASS | SELECT 1 executed successfully. |
| Continuous integration | PASS | Both validation and deployment jobs succeeded. |

## Performance Measurements

| Operation | Duration |
|---|---|
| Cluster stop | 16 seconds |
| Cluster start | 43 seconds |
| Complete local reconstruction | 57.232 seconds |
| CI validation job | 45 seconds |
| CI deployment job | 72 seconds |

## Worker Failure Test

Worker agent-1 was stopped using Docker.

Kubernetes detected the node as NotReady.

During the failure, web and shipment services continued
responding to the test requests through the remaining worker.

Adminer returned HTTP 503 because its only replica
was located on the unavailable node.

After restarting the worker, all HTTP tests passed.

This test demonstrates partial fault tolerance, not
uninterrupted availability or automatic Pod relocation.

## Database Persistence

Nine database records were present before stopping the cluster.

After restarting the cluster, the same nine records
were successfully retrieved.

## Complete Reconstruction

```bash
make destroy
time (make cluster && make secret && make deploy && make test)
```

Result:

```text
real    0m57.232s
```

PostgreSQL was validated using:

```sql
SELECT 1;
```

The reconstruction created a new database environment.
Previous database records were not expected to survive
cluster deletion.

## Conclusion

The infrastructure satisfies the tested functional,
automation and reproducibility objectives.

Production-grade high availability and security
remain outside the scope of this laboratory.

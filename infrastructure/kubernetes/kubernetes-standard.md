# Kubernetes Standard

## Manifests (MUST)

- Declarative YAML in git; apply via GitOps (Argo CD/Flux) or CI pipeline — no manual `kubectl apply` in production.
- One resource per file or grouped by workload in `kustomize` bases/overlays; no environment-specific values in base manifests.
- Pin container images by tag **and** digest (`image: registry/app:1.4.0@sha256:...`); never `:latest` or unpinned tags.
- Namespace every resource; label consistently: `app.kubernetes.io/name`, `app.kubernetes.io/instance`, `app.kubernetes.io/component`, `app.kubernetes.io/part-of`, `app.kubernetes.io/managed-by`.
- Explicit `resources.requests` and `resources.limits` (CPU/memory) for every container; no unbounded workloads.
- Probes: `readinessProbe` for traffic, `livenessProbe` for recovery, `startupProbe` when startup is slow; point at lightweight endpoints; never depend on external dependencies in liveness.
- **Security context:** `runAsNonRoot: true`, explicit non-zero `runAsUser`, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true` (with emptyDir mounts for writable paths), `capabilities.drop: ["ALL"]`, `seccompProfile.type: RuntimeDefault`.
- **Secrets:** reference external secret stores (External Secrets Operator, CSI) or sealed secrets; never commit plaintext `Secret` manifests or secret values in ConfigMaps. Config in `ConfigMap`/environment.
- **Disruption:** `PodDisruptionBudget` for multi-replica services; `topologySpreadConstraints`/anti-affinity for HA when replicas > 1; `RollingUpdate` with `maxUnavailable`/`maxSurge` appropriate to capacity.
- **Jobs/CronJobs:** `restartPolicy: OnFailure`/`Never`, `backoffLimit`, `activeDeadlineSeconds`, `ttlSecondsAfterFinished` for cleanup; concurrency policy for CronJobs.
- **Network:** default-deny NetworkPolicies where the CNI supports them, with explicit allowed ingress/egress; no broad egress by default.
- **Service accounts:** dedicated `ServiceAccount` per workload with minimal RBAC; do not mount tokens unless required (`automountServiceAccountToken: false` by default).

## Resource skeleton

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  labels:
    app.kubernetes.io/name: payments-api
    app.kubernetes.io/part-of: payments
spec:
  replicas: 2
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  selector:
    matchLabels:
      app.kubernetes.io/name: payments-api
  template:
    metadata:
      labels:
        app.kubernetes.io/name: payments-api
    spec:
      serviceAccountName: payments-api
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: api
          image: registry.example.com/payments-api:1.4.0@sha256:0000000000000000000000000000000000000000000000000000000000000000
          ports:
            - name: http
              containerPort: 8080
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              cpu: 500m
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /health/ready
              port: http
          livenessProbe:
            httpGet:
              path: /health/live
              port: http
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ['ALL']
```

## Delivery practices

- Immutable tags; rollout status verified in CI/CD; automatic rollback on failed readiness.
- `kubectl`/Helm operations only through reviewed changes or pipelines; no ad-hoc edits to live clusters.
- Horizontal Pod Autoscaler based on meaningful metrics (CPU/RPS/queue depth) with sane min/max.
- Graceful shutdown: `terminationGracePeriodSeconds` aligned with app shutdown; preStop hook if load balancers lag.
- Log to stdout/stderr (structured JSON); no sidecar log shipping from app containers.
- Use `Kustomize` for overlays per environment, `Helm` for distributable charts; pin chart versions.

## Validation (CI)

```bash
kubeconform -strict -summary -ignore-missing-schemas ./manifests
kubeconform -strict -summary -schema-location default -kubernetes-version 1.32.0 ./manifests
```

- Lint manifests with `kubeconform`; lint Helm charts with `helm lint` and `helm template | kubeconform`.
- Policy checks (Kyverno/OPA Gatekeeper or conftest) for required labels, resources, non-root, and pinned images.
- Never store `kubeconfig`, cluster credentials, or secret values in the repository.

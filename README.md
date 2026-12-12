# Fouad's Platform — Kubernetes Foundation

> Build. Deploy. Operate. Secure.

## Overview

This repository implements the Kubernetes foundation of
Fouad's Platform, an Internal Developer Platform (IDP)
designed to provide secure, governed and automated
application environments on Amazon EKS.

**Developers request capabilities; the platform provides
and operates them.**

## Architecture

![Kubernetes Platform Architecture](docs/architecture/kubernetes-platform.png)

The platform uses a shared Kubernetes cluster with
namespace-based tenant isolation, centralized governance
and controlled access to shared platform capabilities.

### Infrastructure

- Amazon EKS with Kubernetes 1.36.
- Three managed worker nodes across two Availability Zones.
- Amazon VPC CNI with NetworkPolicy enforcement.
- Amazon EBS CSI Driver with EKS Pod Identity.
- Infrastructure provisioned through Terraform.

AWS infrastructure is managed separately in
[platform-infrastructure](https://github.com/Fouad-s-Platform/platform-infrastructure).

## Platform Capabilities

| Capability | Implementation |
|---|---|
| Multi-tenancy | Namespace-based isolation |
| Authorization | Kubernetes RBAC |
| Workload identity | Dedicated ServiceAccounts |
| Resource governance | ResourceQuota and LimitRange |
| Pod security | Restricted Pod Security Standards |
| Network security | Default-deny NetworkPolicies |
| Persistent storage | Encrypted gp3 volumes |
| Traffic management | Gateway API and Istio |
| Resource metrics | Metrics Server |
| Workload reliability | Health probes and rolling updates |
| Scheduling | Topology spread constraints |
| Autoscaling | Horizontal Pod Autoscaler |
| Disruption protection | PodDisruptionBudget |
| Configuration management | Helm and Kustomize |

Workload reliability, scheduling, autoscaling and disruption
protection have been validated through reference workloads.
They are not yet enforced across all tenant applications.

## Multi-Tenancy Model

Namespaces follow the naming convention:

```text
<team>-<application>-<environment>
```

| Team | Namespace | Profile |
|---|---|---|
| Messaging | messaging-microchat-dev | Small |
| Payments | payments-api-dev | Small |

Each tenant receives:

- Namespace ownership and environment labels.
- Namespace-scoped developer permissions.
- Dedicated application ServiceAccount.
- Resource quotas and container resource defaults.
- Restricted Pod Security enforcement.
- Default-deny ingress and egress policies.
- Explicit DNS access.

The isolation model targets cooperating internal teams
rather than mutually hostile tenants.

### Developer Authorization

Developer permissions are assigned through Kubernetes
RoleBindings referencing team-specific groups.

| Team | Authorization group |
|---|---|
| Messaging | platform:messaging:developers |
| Payments | platform:payments:developers |

Developers can manage authorized application resources
within their assigned namespaces without receiving
cluster-wide administrative privileges.

These group conventions prepare the platform for future
Keycloak-based authentication and centralized identity
management.

## Resource Governance

### Resource Profiles

| Resource | Small | Medium | Large |
|---|---:|---:|---:|
| CPU requests | 100m | 250m | 500m |
| CPU limits | 250m | 500m | 1000m |
| Memory requests | 256Mi | 512Mi | 1Gi |
| Memory limits | 512Mi | 1Gi | 2Gi |
| Pods | 5 | 8 | 12 |
| PVCs | 1 | 2 | 3 |
| Storage | 1Gi | 2Gi | 5Gi |

Both current tenants use the small profile.

Resource quotas establish consumption boundaries,
not guaranteed capacity reservations.

### Default Container Resources

| Resource | Small | Medium | Large |
|---|---:|---:|---:|
| CPU request | 20m | 25m | 25m |
| CPU limit | 50m | 100m | 100m |
| Memory request | 48Mi | 64Mi | 64Mi |
| Memory limit | 96Mi | 128Mi | 128Mi |

LimitRange provides default resource requests and limits
when containers do not explicitly define them.

### Rollout Headroom

The small profile targets a maximum of four steady-state
Pods using default resources, leaving capacity for one
additional Pod during a serialized rolling update.

Reference rolling update configuration:

- maxSurge: 1
- maxUnavailable: 0

This is an operational convention rather than an enforced
capacity reservation.

Medium and large profiles are defined but have not yet
been validated with application workloads.

## Security Architecture

The platform follows a defense-in-depth security model.

| Security layer | Responsibility |
|---|---|
| RBAC | Kubernetes API authorization |
| ServiceAccounts | Workload identity foundation |
| Pod Security Standards | Restriction of unsafe Pod configurations |
| ResourceQuota | Tenant resource consumption boundaries |
| LimitRange | Default container resource allocation |
| NetworkPolicy | Workload communication restrictions |
| Gateway API | Route attachment authorization |
| EBS encryption | Persistent storage encryption at rest |

### Pod Security

Tenant namespaces enforce the Restricted Pod Security
Standard for Kubernetes 1.36.

Reference workloads use:

- Non-root execution.
- Disabled privilege escalation.
- Dropped Linux capabilities.
- RuntimeDefault seccomp profile.
- Dedicated application ServiceAccounts.

Automatic API token mounting is disabled on the
application ServiceAccount.

### Network Isolation

Tenant namespaces implement a default-deny network model
for both ingress and egress.

DNS communication with CoreDNS is explicitly permitted.

Application communication requires explicit NetworkPolicy
exceptions based on workload requirements.

### Future Security Integrations

Centralized authentication through Keycloak, secrets
management through HashiCorp Vault and External Secrets
Operator, and additional admission controls through
Kyverno and OPA Gatekeeper are planned.

## Persistent Storage

Persistent storage is provided through the Amazon EBS
CSI Driver using EKS Pod Identity.

The platform defines an encrypted gp3 StorageClass with
the following characteristics:

| Property | Configuration |
|---|---|
| Provisioner | ebs.csi.aws.com |
| Volume type | gp3 |
| Encryption | Enabled |
| Filesystem | ext4 |
| Volume binding | WaitForFirstConsumer |
| Reclaim policy | Delete |
| Volume expansion | Enabled |

Delayed volume binding enables topology-aware storage
provisioning according to workload placement.

Storage consumption is governed through namespace-level
PVC count and aggregate storage quotas.

Dynamic provisioning, encryption, persistence across Pod
replacement and volume deletion have been validated.

Volume expansion is enabled but has not yet been tested.

## Traffic Management

A shared Istio-managed Gateway provides centralized
application routing through Kubernetes Gateway API.

Only namespaces carrying the following platform tenant
label are eligible to attach routes:

```yaml
platform.fouads-platform.io/tenant: "true"
```

The Gateway currently uses a ClusterIP Service to avoid
unnecessary AWS load balancer costs during development.

Backend connectivity requires explicit NetworkPolicy
permissions independently of route attachment.

This separates routing authorization from actual
workload network access.

Istio is currently used as the Gateway API controller.
Full service mesh capabilities, mutual TLS, public
ingress, TLS termination and production DNS are planned.

## Workload Reliability

The platform provides validated reference configurations
for reliable Kubernetes workloads.

| Mechanism | Purpose |
|---|---|
| Startup probe | Protect application initialization |
| Readiness probe | Control workload readiness |
| Liveness probe | Recover unhealthy containers |
| Rolling updates | Controlled application replacement |
| Topology spread constraints | Prefer distributed workload placement |
| Horizontal Pod Autoscaler | Metrics-driven replica scaling |
| PodDisruptionBudget | Limit voluntary workload disruptions |

Metrics Server provides resource metrics for Kubernetes
autoscaling and operational inspection.

The reference HPA uses CPU utilization with a minimum
of one replica and a maximum of four replicas.

Replica limits must be evaluated against the aggregate
resource consumption of each tenant.

Production replica counts, disruption budgets and
application-level availability requirements will be
defined during application integration.

## Repository Structure

```text
platform-kubernetes/             # Kubernetes platform foundation
├── clusters/                    # Cluster-specific configurations
│   └── dev/                     # Development environment composition
├── components/                  # Shared platform component configurations
│   ├── istio/                   # Istio Helm values and configuration
│   └── metrics-server/          # Resource metrics collection configuration
├── networking/                  # Platform networking and traffic management
│   └── gateway-api/             # Gateway API CRDs and shared Gateway
├── policies/                    # Platform security and governance policies
│   └── network/                 # Default-deny and explicit DNS access policies
├── profiles/                    # Reusable tenant resource profiles
│   ├── small/                   # Resource quotas for lightweight workloads
│   ├── medium/                  # Resource quotas for moderate workloads
│   └── large/                   # Resource quotas for larger workloads
├── scripts/                     # Platform operational automation
│   └── bootstrap-dev.sh         # Dependency-aware platform installation
├── storage/                     # Persistent storage configuration
│   └── storageclasses/          # Encrypted gp3 dynamic storage provisioning
├── tenants/                     # Multi-tenant environment configurations
│   ├── base/                    # Reusable RBAC and ServiceAccount resources
│   └── overlays/                # Tenant-specific and environment-specific resources
├── tests/                       # Reproducible platform validation manifests
│   ├── reliability/             # Health probes and rolling update validation
│   └── scheduling/              # Topology spread, HPA and PDB validation
└── docs/                        # Platform technical documentation
    ├── adr/                     # Architecture Decision Records
    ├── architecture/            # Platform architecture diagrams
    └── validation/              # Validation results and operational evidence
```

## Configuration Management

The platform combines Helm and Kustomize to maintain
declarative and reusable Kubernetes configurations.

| Tool | Responsibility |
|---|---|
| Terraform | AWS infrastructure and managed EKS add-ons |
| Helm | Third-party platform component installation |
| Kustomize | Platform-owned Kubernetes configurations |
| Bash | Dependency-aware bootstrap automation |

Kustomize bases define reusable configurations, while
overlays compose tenant-specific and environment-specific
resources.

Argo CD will introduce continuous reconciliation and
GitOps-based configuration management in the next phase.

## Bootstrap

### Prerequisites

- Running EKS cluster provisioned by platform-infrastructure.
- Configured AWS CLI credentials.
- kubectl.
- Helm.
- Kubernetes administrator access.

### Configure Cluster Access

```bash
aws eks update-kubeconfig \
  --region eu-north-1 \
  --name fouads-platform-dev
```

Verify the active Kubernetes context:

```bash
kubectl config current-context
kubectl get nodes
```

### Restore the Platform

```bash
./scripts/bootstrap-dev.sh
```

The bootstrap script installs platform components in
dependency order:

1. Gateway API CustomResourceDefinitions.
2. Istio base.
3. Istio control plane.
4. Tenant and shared platform configurations.
5. Metrics Server.

The script waits for essential Gateway and Metrics API
conditions before completing.

### Component Versions

| Component | Version |
|---|---|
| Kubernetes | 1.36 |
| Gateway API | 1.6.1 |
| Istio | 1.32.1 |
| Metrics Server Helm chart | 3.14.0 |
| Metrics Server application | 0.9.0 |

## Validation

### Platform Readiness

```bash
kubectl get nodes
kubectl get pods -A
kubectl top nodes
kubectl get resourcequota -A
kubectl get networkpolicy -A
kubectl get gateway -A
kubectl get storageclass
```

### Validated Capabilities

| Validation | Status |
|---|---|
| Fresh-cluster bootstrap and restoration | Passed |
| Namespace-scoped authorization | Passed |
| Resource quota admission | Passed |
| Restricted Pod Security enforcement | Passed |
| Cross-tenant network isolation | Passed |
| Internal DNS resolution | Passed |
| Gateway route attachment restrictions | Passed |
| Explicit Gateway ingress authorization | Passed |
| Encrypted EBS dynamic provisioning | Passed |
| Storage persistence across Pod replacement | Passed |
| EBS volume deletion | Passed |
| Health probe recovery | Passed |
| Rolling updates within tenant quotas | Passed |
| Topology-aware workload placement | Passed |
| Metrics Server collection | Passed |
| CPU-based horizontal autoscaling | Passed |
| Pod disruption budget enforcement | Passed |
| Storage quota admission | Passed |
| Temporary resource cleanup | Passed |

Detailed validation evidence:

[End-to-End Tenant Isolation Validation](docs/validation/tenant-isolation.md)

Reliability and scheduling manifests are retained as
reproducible test fixtures and are not deployed by bootstrap.

## Operational Strategy

The development environment prioritizes cost efficiency
without removing essential platform security controls.

Key operational decisions include:

- Shared worker capacity.
- Lightweight platform components.
- Single replicas where appropriate.
- Internal Gateway without a dedicated AWS load balancer.
- Disposable development infrastructure.
- Version-controlled platform configuration.
- Repeatable cluster restoration.
- Explicit cleanup of temporary workloads and storage.

The development cluster can be destroyed when not in use
and restored from Terraform and version-controlled
Kubernetes configurations.

Persistent application data requires a separate backup
and recovery strategy before cluster destruction.

Production availability and capacity requirements will
be evaluated separately.

## Known Limitations

- Developer authorization is validated through impersonation.
- Keycloak-based authentication is not yet integrated.
- Additional admission policies are required to restrict
  indirect Secret access and unsafe workload configurations.
- Gateway hostname ownership enforcement is pending.
- NetworkPolicy enforcement does not cover every host-level
  communication path.
- NetworkPolicy strict startup enforcement is not configured.
- Medium and large resource profiles require further validation.
- Application-level graceful shutdown and uninterrupted
  request handling have not yet been validated.
- Single-replica workloads do not provide high availability.
- Production-grade disaster recovery has not been validated.
- GitOps reconciliation is planned for the next phase.

## Architecture Decisions

Architectural decisions, alternatives, trade-offs and
validation evidence are documented in the
[Architecture Decision Records](docs/adr/README.md).

## Roadmap

| Phase | Focus | Status |
|---|---|---|
| 1 | Organization and repository foundation | Established |
| 2 | AWS infrastructure | Implemented |
| 3 | Kubernetes foundation | Implemented and validated |
| 4 | GitOps and CI/CD | Next |
| 5 | Observability, security and service mesh | Planned |
| 6 | Platform API, Operator and Crossplane | Planned |
| 7 | Backstage developer portal | Planned |
| 8 | Application integration and Karpenter | Planned |

## Related Repositories

- [platform-infrastructure](https://github.com/Fouad-s-Platform/platform-infrastructure) — AWS infrastructure and Terraform.
- [platform-kubernetes](https://github.com/Fouad-s-Platform/platform-kubernetes) — Kubernetes foundation and tenant governance.

Additional repositories will be introduced as their
corresponding platform capabilities are implemented.

---

**Fouad's Platform**

An enterprise-inspired Internal Developer Platform
on AWS and Kubernetes.

Build. Deploy. Operate. Secure.

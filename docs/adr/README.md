# Architecture Decision Records

This directory records the architectural decisions behind
the Kubernetes foundation of Fouad's Platform.

Each ADR documents its context, decision, alternatives,
consequences, validation evidence and future considerations.

## Decision Index

| ADR | Decision |
|---|---|
| [0001](0001-namespace-based-multi-tenancy.md) | Namespace-based multi-tenancy |
| [0002](0002-namespace-naming-and-ownership.md) | Namespace naming and ownership |
| [0003](0003-helm-and-kustomize.md) | Helm and Kustomize configuration management |
| [0004](0004-rbac-and-identity-strategy.md) | RBAC and centralized identity strategy |
| [0005](0005-resource-governance.md) | Resource governance and rollout headroom |
| [0006](0006-default-deny-network-isolation.md) | Default-deny network isolation |
| [0007](0007-restricted-pod-security.md) | Restricted Pod Security Standards |
| [0008](0008-secure-dynamic-storage.md) | Secure dynamic storage provisioning |
| [0009](0009-shared-gateway.md) | Shared Gateway and secure traffic management |
| [0010](0010-cluster-capacity.md) | Cluster capacity and resource budgeting |
| [0011](0011-shared-worker-pool.md) | Shared versus dedicated worker nodes |
| [0012](0012-workload-reliability.md) | Workload reliability and health probes |
| [0013](0013-scheduling-autoscaling-and-pdb.md) | Scheduling, autoscaling and disruption protection |
| [0014](0014-disposable-development-infrastructure.md) | Disposable development infrastructure |

## Decision Lifecycle

Architecture decisions may have the following statuses:

- Proposed
- Accepted
- Deprecated
- Superseded

When a decision changes significantly, create a new ADR
referencing the previous decision rather than removing
its architectural history.

An accepted architectural decision does not necessarily
mean every associated integration has been implemented.

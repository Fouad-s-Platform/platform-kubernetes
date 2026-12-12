# ADR-0011 — Shared Versus Dedicated Worker Nodes

## Status

Accepted — Shared worker pool implemented.

## Context

Tenant isolation and physical workload placement
are separate architectural concerns.

Dedicated worker pools increase infrastructure costs
and may leave capacity underutilized.

## Decision

Use a shared managed worker pool for tenant workloads
and shared platform components.

Apply namespace-level governance independently of
physical Pod placement.

Use topology spread constraints in reference workloads
to prefer distribution across nodes and Availability Zones.

## Alternatives Considered

- Dedicated worker nodes per tenant.
- Separate platform and application node groups.
- Mandatory node affinity for each application.
- Dedicated clusters for each team.

## Consequences

- Improved utilization of shared compute capacity.
- Lower development infrastructure costs.
- Workloads from different tenants may share a worker.
- Resource contention and shared failure domains remain.
- Soft topology constraints do not guarantee placement.

## Validation

Reference workloads were distributed across three
workers and two Availability Zones.

Cross-tenant network restrictions were validated
between workloads on different workers.

## Future Considerations

Introduce dedicated node pools, taints, tolerations
or stronger scheduling constraints where justified.

Evaluate workload-specific Karpenter NodePools.

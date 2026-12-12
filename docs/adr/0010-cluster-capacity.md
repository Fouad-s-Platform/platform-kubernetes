# ADR-0010 — Cluster Capacity and Resource Budgeting

## Status

Accepted — Initial development capacity established.

## Context

The platform must support multiple infrastructure
components and application workloads within a limited
development budget.

## Decision

Use three m7i-flex.large managed EKS workers distributed
across two Availability Zones.

Prefer lightweight component configurations and single
replicas where high availability is not essential.

Use the following provisional capacity planning targets:

- Kubernetes system components: 15%.
- Shared platform services: 35%.
- Tenant workloads: 30%.
- Operational headroom: 20%.

These percentages are planning targets, not enforced
resource reservations.

## Alternatives Considered

- Larger fixed worker instances.
- Dedicated node groups for every platform component.
- Immediate dynamic node provisioning.
- Production-grade highly available component deployments.

## Consequences

- Controlled initial infrastructure costs.
- Shared capacity for platform experimentation.
- Limited capacity for simultaneous workloads.
- Single-replica services may experience downtime.
- Planned headroom does not guarantee tolerance
  of a complete worker failure.

## Validation

Three workers reached Ready status after cluster recreation.

The Phase 3 baseline contained 19 Running Pods with
zero container restarts.

Metrics Server reported approximately 98m CPU and
1544Mi memory consumption at the observed snapshot.

## Future Considerations

Measure actual requests and consumption as components
are introduced.

Reassess capacity before deploying the complete platform.

Introduce Karpenter during final application integration.

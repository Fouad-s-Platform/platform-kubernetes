# ADR-0013 — Scheduling, Autoscaling and Disruption Protection

## Status

Accepted — Reference configurations validated.

## Context

Workloads require resource-aware scaling, distributed
placement and protection during voluntary disruptions.

## Decision

Install Metrics Server using a pinned Helm chart.

Use soft topology spread constraints across worker
hostnames and Availability Zones.

Provide a reference CPU-based HPA with:

- Minimum replicas: 1.
- Maximum replicas: 4.
- Target CPU utilization: 50%.

Provide a reference PodDisruptionBudget with
minAvailable: 1.

Retain validation manifests under tests/scheduling.

## Alternatives Considered

- Fixed replica counts exclusively.
- Mandatory hard topology constraints.
- Immediate custom metrics-based autoscaling.
- No voluntary disruption protection.

## Consequences

- Resource metrics support horizontal scaling.
- Soft topology constraints prefer balanced placement.
- Replica caps help preserve reference workload quota headroom.
- HPA does not independently account for aggregate tenant quotas.
- A single-replica workload with minAvailable: 1
  can block voluntary eviction.
- PDBs do not protect against every disruption type.

## Validation

Metrics Server successfully exposed resource metrics.

Synthetic CPU load triggered HPA scaling from one
to four replicas, followed by scale-down after load removal.

Reference Pods were distributed across nodes and zones.

A single-replica eviction was rejected.

With two healthy replicas, an actual eviction succeeded
and Kubernetes created a replacement Pod.

## Future Considerations

Use at least two replicas for critical workloads
requiring maintenance availability.

Evaluate application-specific HPA targets and PDBs.

Avoid GitOps conflicts over HPA-managed replica counts.

Integrate Karpenter for dynamic worker provisioning.

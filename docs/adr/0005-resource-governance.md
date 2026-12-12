# ADR-0005 — Resource Governance and Rollout Headroom

## Status

Accepted — Small profile implemented and validated.

## Context

Shared cluster capacity must be protected against
uncontrolled tenant resource consumption.

Application updates also require temporary capacity
for replacement Pods.

## Decision

Define reusable small, medium and large resource profiles
using ResourceQuota and LimitRange.

Govern aggregate CPU, memory, Pod count, PVC count
and requested storage.

The small profile permits five Pods, with default
container requests of 20m CPU and 48Mi memory and
limits of 50m CPU and 96Mi memory.

Target four steady-state single-container Pods and
one additional Pod during serialized rolling updates.

Use maxSurge: 1 and maxUnavailable: 0 in the
reference stateless workload configuration.

## Alternatives Considered

- Unlimited tenant resource consumption.
- Resource limits without namespace quotas.
- Dedicated worker nodes for every tenant.
- Quotas without rollout headroom.

## Consequences

- Predictable tenant consumption boundaries.
- Reduced risk of uncontrolled resource usage.
- Capacity for reference rolling updates.
- Quotas do not reserve physical worker capacity.
- Concurrent updates may exceed available quota.
- Default resources may be insufficient for real applications.

## Validation

Excessive resource requests were rejected.

A four-replica reference Deployment completed a rolling
update while remaining within the five-Pod quota.

## Future Considerations

Validate medium and large profiles with application
workloads.

Introduce workload-specific sizing and aggregate resource
budget validation through the Platform API.

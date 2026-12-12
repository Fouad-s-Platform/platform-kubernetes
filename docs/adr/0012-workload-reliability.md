# ADR-0012 — Workload Reliability and Health Probes

## Status

Accepted — Reference configuration validated.

## Context

Applications require controlled startup, failure recovery
and predictable replacement during deployment updates.

## Decision

Provide reference Deployment configurations containing:

- Startup probes.
- Readiness probes.
- Liveness probes.
- Explicit CPU and memory resources.
- Rolling update strategy.
- Configured termination grace period.

Retain reference manifests under tests/reliability.

Use serialized rolling updates within tenant quotas.

## Alternatives Considered

- Deployments without health probes.
- Liveness probes without startup protection.
- Recreate strategy for all applications.
- Unrestricted rolling update surge capacity.

## Consequences

- Kubernetes can detect and recover unhealthy containers.
- Startup failures can prevent an unhealthy rollout
  from replacing existing healthy replicas.
- Readiness controls workload eligibility for Service traffic.
- Incorrect probes may cause unnecessary restarts.
- Application-specific health semantics remain necessary.

## Validation

Removing the reference health endpoint triggered
readiness failure and liveness-based container recovery.

An invalid startup probe prevented successful rollout
while existing healthy replicas remained available.

A four-replica rolling update completed within quota.

## Future Considerations

Define application-specific health endpoints.

Validate graceful shutdown, connection draining and
uninterrupted request handling.

Introduce Kyverno policies for required health probes.

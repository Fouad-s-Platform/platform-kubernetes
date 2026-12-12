# ADR-0007 — Restricted Pod Security Standards

## Status

Accepted — Implemented and validated.

## Context

Tenant workloads must not introduce unnecessary
container privileges or unsafe host access.

## Decision

Apply the Restricted Pod Security Standard to tenant
namespaces using enforce, audit and warn labels.

Pin the policy version to Kubernetes v1.36.

Reference workloads use non-root execution,
RuntimeDefault seccomp, disabled privilege escalation
and dropped Linux capabilities.

## Alternatives Considered

- Privileged Pod Security Standard.
- Baseline Pod Security Standard.
- Custom admission policies as the exclusive control.

## Consequences

- Unsafe Pod configurations are rejected.
- Reduced container privilege exposure.
- Some container images require adaptation.
- Pod Security Standards do not cover every
  workload security requirement.

## Validation

An insecure Pod configuration was rejected by
server-side admission.

A Restricted-compliant Pod configuration was accepted
and compliant workloads ran successfully.

## Future Considerations

Introduce Kyverno policies for additional requirements,
including workload identity, resource configuration,
image governance and health probes.

Evaluate Gatekeeper for complementary policy use cases.

EKS control plane audit logging remains deferred.

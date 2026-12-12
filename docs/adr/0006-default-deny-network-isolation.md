# ADR-0006 — Default-Deny Network Isolation

## Status

Accepted — Implemented and validated.

## Context

Kubernetes permits workload communication by default
unless network restrictions are configured.

Tenant workloads require explicit communication boundaries.

## Decision

Enable NetworkPolicy enforcement through Amazon VPC CNI.

Apply default-deny ingress and egress policies to
all Pods in each tenant namespace.

Explicitly permit TCP and UDP DNS traffic to CoreDNS.

Require workload-specific policies for application
communication and shared Gateway access.

## Alternatives Considered

- Unrestricted Pod communication.
- Namespace separation without NetworkPolicies.
- Alternative CNI implementations.
- Dedicated network infrastructure per tenant.

## Consequences

- Cross-tenant Pod communication is denied by default.
- Same-tenant Pod communication also requires permission.
- Policies apply independently of worker node placement.
- Application dependencies require explicit configuration.
- Incorrect policies may interrupt legitimate traffic.
- Not all host-level communication paths are covered.

## Validation

DNS resolution succeeded while unauthorized cross-tenant
and external HTTP requests timed out.

Temporary explicit policies enabled authorized traffic.
Removing the policies restored the restrictions.

## Future Considerations

Evaluate strict startup enforcement for Amazon VPC CNI.

Integrate application-specific policies, service mesh
authorization and additional admission controls.

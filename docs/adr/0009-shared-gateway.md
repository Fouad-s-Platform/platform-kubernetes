# ADR-0009 — Shared Gateway and Secure Traffic Management

## Status

Accepted — Implemented and validated.

## Context

Multiple applications require centralized routing without
a dedicated AWS load balancer for every tenant.

## Decision

Use Kubernetes Gateway API with Istio as the controller.

Deploy a shared Gateway in the platform-ingress namespace.

Use a ClusterIP Service during development.

Allow HTTPRoute attachment only from namespaces carrying
the platform tenant label.

Require explicit backend NetworkPolicy permissions
independently of route attachment authorization.

## Alternatives Considered

- Dedicated ingress controller per tenant.
- AWS load balancer per application.
- Traditional Kubernetes Ingress resources.
- Public shared Gateway during initial development.

## Consequences

- Centralized traffic management.
- Reduced development infrastructure costs.
- Separation of platform and application routing ownership.
- Shared Gateway capacity and failure domain.
- Route attachment does not automatically grant network access.
- Hostname ownership requires additional enforcement.

## Validation

An authorized tenant HTTPRoute was accepted.

Gateway traffic returned HTTP 200 after an explicit
backend NetworkPolicy exception was applied.

Removing the exception blocked traffic.

A route from the default namespace was rejected with
NotAllowedByListeners.

## Future Considerations

Introduce hostname ownership policies, TLS, DNS
and controlled external exposure.

Extend Istio with service mesh capabilities and mTLS.

Define developer route provisioning through the
Platform API or explicit authorization.

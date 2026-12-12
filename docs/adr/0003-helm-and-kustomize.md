# ADR-0003 — Helm and Kustomize Configuration Management

## Status

Accepted — Implemented and validated.

## Context

The platform requires reusable Kubernetes configurations
and repeatable installation of third-party components.

## Decision

Use Helm for third-party platform components and
Kustomize for platform-owned Kubernetes resources.

Maintain component versions and Helm values in Git.

Use Kustomize bases and overlays to compose tenant
and environment-specific configurations.

Use a dependency-aware bootstrap script during Phase 3.

Terraform remains responsible for AWS infrastructure
and managed EKS add-ons.

## Alternatives Considered

- Raw Kubernetes manifests exclusively.
- Helm charts for every platform resource.
- Terraform-managed Kubernetes resources.
- Manual component installation.

## Consequences

- Clear configuration ownership.
- Reduced manifest duplication.
- Repeatable platform restoration.
- Additional tooling and dependency management.
- Helm upgrades may create new release revisions even
  when the desired configuration is unchanged.

## Validation

Fresh-cluster bootstrap and repeated bootstrap execution
completed successfully.

## Future Considerations

Introduce Argo CD for continuous reconciliation.

Define an explicit ownership transition to prevent
conflicting manual and GitOps management.

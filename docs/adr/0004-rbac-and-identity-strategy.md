# ADR-0004 — RBAC and Centralized Identity Strategy

## Status

Accepted — RBAC implemented; Keycloak integration planned.

## Context

Developers require application management permissions
without receiving unrestricted cluster access.

## Decision

Use namespace-scoped Kubernetes Roles and RoleBindings.

Associate developer permissions with team-specific groups:

- platform:messaging:developers
- platform:payments:developers

Provide a dedicated application ServiceAccount with
automatic API token mounting disabled.

Adopt Keycloak as the future centralized human identity
provider, while retaining AWS IAM for infrastructure
identities and emergency administrator access.

## Alternatives Considered

- Cluster administrator permissions for developers.
- Individual user-specific RoleBindings.
- AWS IAM as the exclusive human identity provider.
- Shared ServiceAccounts across tenants.

## Consequences

- Reduced direct administrative privileges.
- Consistent team-based authorization.
- Preparation for centralized identity integration.
- Workload creation may provide indirect access to
  namespace Secrets and ServiceAccount privileges.
- ServiceAccount token mounting requires further enforcement.

## Validation

Kubernetes impersonation confirmed authorized operations
within the assigned namespace and denied operations
outside it.

Direct Secret access, RoleBinding creation, NetworkPolicy
deletion and namespace deletion were denied.

## Future Considerations

Integrate Keycloak through OIDC.

Introduce additional admission policies to restrict
unsafe workload configurations and privilege escalation.

Real developer authentication remains unvalidated.

# ADR-0002 — Namespace Naming and Ownership

## Status

Accepted — Implemented.

## Context

Application environments require predictable identifiers,
ownership metadata and consistent lifecycle management.

## Decision

Use the namespace naming convention:

    <team>-<application>-<environment>

Examples:

- messaging-microchat-dev
- payments-api-dev

Apply standardized labels identifying the team,
application, environment and platform ownership.

Maintain explicit namespace definitions in tenant overlays.

## Alternatives Considered

- Namespace per team.
- Namespace per environment.
- Randomly generated namespace identifiers.

## Consequences

- Predictable environment discovery.
- Clear organizational ownership.
- Consistent policy selection and operational inspection.
- Namespace naming must remain unique within the cluster.
- Labels describe ownership but do not authorize access.

## Validation

Both tenant namespaces were created with consistent
ownership metadata and successfully restored during
fresh-cluster bootstrap.

## Future Considerations

The Platform API and Operator will automate namespace
provisioning, ownership verification and lifecycle management.

Provisioning must be idempotent and reject conflicting
ownership rather than automatically adopting existing
namespaces.

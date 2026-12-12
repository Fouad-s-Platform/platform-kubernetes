# ADR-0014 — Disposable Development Infrastructure

## Status

Accepted — Cluster restoration validated.

## Context

Continuous AWS infrastructure operation creates
unnecessary costs during inactive development periods.

## Decision

Treat the development cluster as disposable infrastructure.

Preserve Terraform remote state and version-controlled
platform configurations.

Destroy development infrastructure when it is no longer
required and recreate it for implementation and validation.

Restore Kubernetes capabilities using the
dependency-aware bootstrap script.

Remove temporary validation workloads and storage
immediately after testing.

## Alternatives Considered

- Continuously running development infrastructure.
- Manual cluster recreation.
- Exclusively local Kubernetes development.
- Permanent development and production clusters.

## Consequences

- Reduced time-based infrastructure costs.
- Improved reproducibility.
- Additional recreation and bootstrap time.
- Cluster-local state may be lost.
- Persistent application data requires separate protection.
- Remote state and other retained AWS resources may
  continue to incur costs.

## Validation

A fresh EKS cluster was successfully recreated.

The bootstrap script restored tenant configurations,
Istio, Gateway API and Metrics Server.

End-to-end tenant isolation checks passed.

Temporary workloads, routes and storage resources
were removed after validation.

## Future Considerations

Use local environments for AWS-independent development.

Introduce GitOps-based platform restoration.

Define backup and recovery procedures for persistent data.

Verify AWS resource cleanup after infrastructure destruction.

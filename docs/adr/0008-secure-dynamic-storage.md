# ADR-0008 — Secure Dynamic Storage Provisioning

## Status

Accepted — Implemented and validated.

## Context

Stateful workloads require persistent storage without
manual AWS volume provisioning or static credentials.

## Decision

Use the Amazon EBS CSI Driver as a managed EKS add-on.

Grant AWS permissions to the CSI controller through
EKS Pod Identity and a dedicated IAM role.

Define a gp3 StorageClass with:

- Encryption enabled.
- ext4 filesystem.
- WaitForFirstConsumer volume binding.
- Delete reclaim policy.
- Volume expansion enabled.

Govern PVC count and aggregate requested storage
through namespace ResourceQuota.

## Alternatives Considered

- Manually provisioned EBS volumes.
- Legacy in-tree EBS provisioning.
- Shared worker IAM credentials for storage provisioning.
- Immediate volume binding.

## Provisioning Flow

1. A PVC request passes Kubernetes admission and quota checks.
2. The scheduler evaluates the consuming workload and topology.
3. The EBS CSI controller provisions an encrypted EBS volume
   in the selected Availability Zone using Pod Identity.
4. Kubernetes binds the PersistentVolume to the PVC.
5. The CSI node plugin mounts the volume for the workload.
6. PVC deletion triggers volume cleanup under the Delete policy.

## Consequences

- Automated storage provisioning.
- Encryption at rest.
- Topology-aware volume placement.
- Dedicated AWS permissions for the CSI controller.
- EBS volumes are constrained by Availability Zone.
- Delete reclaim policy requires careful lifecycle management.

## Validation

A 1Gi encrypted gp3 volume was dynamically provisioned.

Data persisted across Pod replacement.

PVC deletion successfully removed the underlying EBS volume.

Excessive storage requests were rejected by quota admission.

## Future Considerations

Validate volume expansion, backup and recovery.

Define retention policies for production data.

Evaluate narrower IAM permissions where appropriate.

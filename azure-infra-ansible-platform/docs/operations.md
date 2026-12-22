# Operations

## Safe change process
1. Work on a feature branch and open a pull request.
2. Run Terraform formatting/validation and Ansible lint/syntax checks.
3. Review the plan and deploy to dev.
4. Validate host access, firewall, services, and workload health.
5. Schedule a maintenance window and obtain approval before production patching.

## Patching and recovery
The patch role defaults to `perform_package_upgrade=false` and `reboot_after_upgrade=false`. A generic package downgrade is not a safe rollback mechanism. For production, use tested image replacement, backups/snapshots, and application-specific recovery procedures.

## Troubleshooting
- Ansible/SSH failure: verify private routing, NSG source range, key pair, username, and runner connectivity.
- Terraform failure: inspect plan/apply output and remote state health before retrying.
- Never manually edit Terraform state. Back up state and use reviewed Terraform state commands only.

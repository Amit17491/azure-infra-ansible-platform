# Azure Infrastructure Provisioning & Configuration Automation

Terraform provisions a private Azure Ubuntu VM and network. Ansible applies a reusable baseline and optional OS patching. GitHub Actions validates the code, deploys infrastructure, then configures the VM from a self-hosted runner connected to the private network.

> This is a production-oriented portfolio reference, not a turnkey production service. Review identity, network, backup, monitoring, policy, recovery, and compliance requirements before real workloads.

## Architecture

```mermaid
flowchart TD
  A[Engineer] --> B[GitHub]
  B --> C[GitHub Actions]
  C --> D[Terraform fmt validate plan]
  D --> E[Protected GitHub Environment approval]
  E --> F[Terraform apply]
  F --> G[Azure VNet and private subnet]
  G --> H[NSG]
  G --> I[Private Ubuntu VM]
  C --> J[Self-hosted runner in connected network]
  J -->|SSH private IP| I
  J --> K[Ansible baseline and verification]
```

The VM has no public IP. The deployment runner must have private connectivity to the VM. Do not open SSH to the internet to accommodate a hosted runner.

## Contents

- `terraform/bootstrap-state`: creates an Azure Storage account/container for remote state.
- `terraform/modules`: reusable network and Linux VM modules.
- `terraform/environments/dev` and `prod`: separate environment roots and state keys.
- `ansible/roles`: baseline packages, SSH hardening, UFW firewall, and optional patching.
- `.github/workflows/deploy.yml`: manual deployment workflow with protected environments.

## Prerequisites

Azure subscription, Azure CLI, Terraform >= 1.6, Python 3.11+, Ansible, dedicated SSH key pair, and a Linux self-hosted GitHub Actions runner labeled `self-hosted`, `linux`, `azure-private-network`. The runner needs private network connectivity and Terraform, Azure CLI, Python, Ansible, and OpenSSH installed.

## 1. Bootstrap remote state

```bash
az login
az account set --subscription "<SUBSCRIPTION_ID>"
cd terraform/bootstrap-state
terraform init
terraform apply \
  -var="location=centralindia" \
  -var="state_resource_group_name=rg-tfstate-platform" \
  -var="state_storage_account_name=<unique-lowercase-name>" \
  -var="state_container_name=tfstate"
```

Storage account names must be globally unique and 3-24 lowercase alphanumeric characters. Restrict state access, enable recovery controls, and store bootstrap state securely. State files can contain sensitive data.

## 2. Configure dev and prod

For each environment, copy the example variables file and edit it:

```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
```

Edit `backend.tf` placeholders for the state resource group, storage account, and container. Dev and prod use separate state keys. Set `ssh_source_cidr` to the actual management subnet. Never use `0.0.0.0/0`.

Inject the SSH public key at runtime as `TF_VAR_admin_ssh_public_key`; do not put private keys or credentials in tfvars.

## 3. Configure GitHub OIDC

Create a Microsoft Entra application/service principal and federated credentials for this repository's GitHub Environment subjects. Prefer OIDC over long-lived client secrets. Grant least-privilege Azure RBAC scoped to the deployment resources; bootstrap permissions may need to be handled separately.

For each GitHub Environment (`dev`, `prod`), configure variables:

- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
- `TF_STATE_RESOURCE_GROUP`
- `TF_STATE_STORAGE_ACCOUNT`
- `TF_STATE_CONTAINER`

Configure environment secrets:

- `TF_VAR_admin_ssh_public_key` — public key content.
- `ANSIBLE_SSH_PRIVATE_KEY` — matching private key content.

Add required reviewers to the `prod` environment. Protect the default branch and require pull-request review.

## 4. Run locally

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
ansible-galaxy collection install community.general
ansible-lint .
ansible-playbook --syntax-check site.yml
```

After deployment, create a local inventory from the Terraform private-IP output and run:

```bash
ANSIBLE_PRIVATE_KEY_FILE=/secure/path/id_ed25519 \
ansible-playbook -i inventory/hosts site.yml
```

Keep the real inventory and private key out of Git.

## 5. Deploy through GitHub Actions

Use **Actions → Deploy Azure Infrastructure → Run workflow**. Choose `dev` or `prod`. The workflow validates Terraform and Ansible, initializes remote state, plans and applies Terraform, then runs Ansible from the connected self-hosted runner. The selected GitHub Environment enforces its configured approval rules.

The workflow is manual by design. Add a separate pull-request plan workflow and a reviewed apply workflow before adopting this pattern in a team.

## Security and production considerations

- Remote state is sensitive: restrict access, enable blob versioning/soft delete, monitor access, and test recovery.
- Use OIDC and least-privilege RBAC. Avoid stored client secrets.
- The VM has only a private IP. Use private connectivity, Bastion/VPN/ExpressRoute or an approved runner network.
- Rotate the automation SSH key and use a dedicated runner account.
- Configure Azure Monitor, Log Analytics, diagnostic settings, alerting, backup, restore tests, and patch-compliance reporting for real workloads.
- The patch role defaults to disabled. Enable upgrades only during an approved maintenance window after backups and application checks.
- Generic package downgrade is not a reliable rollback strategy. Use tested image replacement, snapshots/backups, or application-specific recovery.
- Review VM sizing, availability, disk encryption, Azure Policy, Defender for Cloud, and regional requirements.
- Pin and regularly update GitHub Actions and tool versions. Review third-party action permissions and supply-chain risks.
- Never commit state, plan files, real tfvars, private keys, credentials, or generated inventory.

## Quality checks

```bash
terraform -chdir=terraform/environments/dev fmt -check -recursive
terraform -chdir=terraform/environments/dev init -backend=false
terraform -chdir=terraform/environments/dev validate
ansible-lint ansible/
ansible-playbook --syntax-check ansible/site.yml
```

Suggested topics: `terraform`, `ansible`, `azure`, `devops`, `infrastructure-as-code`, `github-actions`, `cloud-automation`.

## License

MIT. See `LICENSE`.

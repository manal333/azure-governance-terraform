# Azure Governance with Terraform

A governance setup for a company with three departments (IT, Finance, HR) on Microsoft Azure: separated resources, role-based access, policy enforcement, deletion protection and cost alerts, all deployed with Terraform.

## The problem

When all departments share one Azure environment without governance:

- Users can change or delete resources that belong to other departments
- Ownership of resources is unclear
- Resources can be created in any region and without tags
- Important resources can be deleted by mistake
- Spending can grow without anyone being alerted

## Goal

Give each department access to its own resources only, keep central management for cloud admins, and enforce the same rules across the subscription.

## Solution

| Need | Implementation |
|---|---|
| Separate departments | One resource group per department |
| Least-privilege access | Entra ID groups with RBAC roles at resource group scope |
| Central management | Cloud admins group with Contributor at subscription scope |
| Consistent rules | Azure Policy for allowed locations and required tags |
| Protection from deletion | `CanNotDelete` lock on the Finance resource group |
| Cost awareness | Monthly budget with email alerts |

## Outcome

- Each department is isolated to its own resource group
- Resources carry a `Department` tag that identifies their owner
- Actions that break access rules or policies are denied
- Finance resources are protected from accidental deletion
- Budget alerts give early warning of spending

## Why Terraform

**Problem:** building this manually in the portal takes many repeated steps that are slow to reproduce, easy to misconfigure and hard to track.

**Goal:** define the whole environment as code that can be reviewed and reused.

**Result:** the configuration is version-controlled, previewed with `terraform plan`, deployed with `terraform apply` and removed with `terraform destroy`.

## Architecture

```mermaid
flowchart TD
    S[Azure Subscription] --> IT[rg-tf-it]
    S --> FIN[rg-tf-finance]
    S --> HR[rg-tf-hr]
    IT --> V1[vnet-tf-it]
    FIN --> V2[vnet-tf-finance]
    HR --> V3[vnet-tf-hr]
```

## What gets deployed

- 3 resource groups, each with one tagged virtual network
- 4 Microsoft Entra ID users and 4 security groups
- 4 RBAC role assignments
- 2 Azure Policy assignments
- 1 resource lock
- 1 subscription budget

## Access model (RBAC)

| Group | Role | Scope |
|---|---|---|
| grp-tf-it | Contributor | rg-tf-it |
| grp-tf-finance | Reader | rg-tf-finance |
| grp-tf-hr | Reader | rg-tf-hr |
| grp-tf-cloud-admins | Contributor | Subscription |

Roles are assigned to groups, not individual users. Contributor cannot grant access or remove resource locks.

## Governance controls

| Control | Effect |
|---|---|
| Allowed locations policy | Denies resources outside the allowed region (default: `Germany West Central `) |
| Require tag policy | Denies creating or updating resources without a `Department` tag |
| `CanNotDelete` lock | Prevents deletion of the Finance resource group and its resources |
| Monthly budget | Emails alerts at 50%, 80% and 100%; it does not stop spending |

## Prerequisites

- Terraform and Azure CLI
- Owner role on the Azure subscription
- Permission to create users and groups in Microsoft Entra ID

## Usage

```bash
az login
terraform init
terraform plan
terraform apply
```

Terraform prompts for the subscription ID, an alert email and a temporary user password.

To remove everything Terraform created:

```bash
terraform destroy
```

## Verification

- A Finance user can view `rg-tf-finance` but cannot create resources in it
- An IT user can manage resources in `rg-tf-it` only
- Creating a resource without the `Department` tag is denied
- Deleting `rg-tf-finance` is blocked by the lock

## Security note

Terraform state contains the user password. Do not commit state or `.tfvars` files.
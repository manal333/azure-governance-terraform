# Azure Governance Lab with Terraform

A hands-on lab that organizes access, rules and cost for a small company with three departments (IT, Finance, HR) on Microsoft Azure.

## The problem

Without governance, anyone can change or delete any resource, resources have no clear owner, and nobody is alerted when spending grows.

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

## Access model

| Group | Role | Scope |
|---|---|---|
| grp-tf-it | Contributor | rg-tf-it |
| grp-tf-finance | Reader | rg-tf-finance |
| grp-tf-hr | Reader | rg-tf-hr |
| grp-tf-cloud-admins | Contributor | Subscription |

## Governance controls

- **Azure Policy:** allowed locations, and a required `Department` tag on resources
- **Resource lock:** `CanNotDelete` on the Finance resource group
- **Budget:** monthly budget with email alerts at 50%, 80% and 100%

## Prerequisites

- Terraform and Azure CLI
- An Azure subscription where you can assign roles and policies (for example, Owner)
- Permission to create users and groups in Microsoft Entra ID

## Usage

```bash
az login
terraform init
terraform apply                        # networks are created without tags
terraform apply -var="add_tags=true"   # adds the Department tag
terraform destroy                      # clean up
```

Terraform asks for the subscription ID, an alert email and a temporary user password.

State files contain sensitive values and must not be committed.

## Tests

| Test | Expected result | Actual result |
|---|---|---|
| Finance user creates a resource in rg-tf-finance | Denied | _to be filled_ |
| IT user lists resource groups | Sees rg-tf-it only | _to be filled_ |
| Admin creates a resource without the tag | Denied by policy | _to be filled_ |
| Admin deletes rg-tf-finance | Blocked by lock | _to be filled_ |

## Results

| Metric | Before tagging | After tagging |
|---|---|---|
| Policy compliance | _to be filled_ | _to be filled_ |

## Screenshots

_Add screenshots of the role assignments, denied actions and compliance page._
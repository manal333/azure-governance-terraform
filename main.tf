data "azuread_domains" "default" {
  only_initial = true
}

# --- Core Networking per Department ---
resource "azurerm_resource_group" "dept" {
  for_each = local.departments

  name     = "rg-tf-${each.key}"
  location = var.location
}

resource "azurerm_virtual_network" "dept" {
  for_each = local.departments

  name                = "vnet-tf-${each.key}"
  resource_group_name = azurerm_resource_group.dept[each.key].name
  location            = var.location
  address_space       = ["10.0.0.0/16"]
  tags                = var.add_tags ? { Department = each.key } : {}
}

# --- Entra ID Identities ---
resource "azuread_user" "dept" {
  for_each = setunion(toset(keys(local.departments)), toset(["admin"]))

  user_principal_name   = "user-tf-${each.key}@${local.initial_domain}"
  display_name          = "user-tf-${each.key}"
  password              = var.user_password
  force_password_change = true
}

resource "azuread_group" "dept" {
  for_each = local.departments

  display_name     = "grp-tf-${each.key}"
  security_enabled = true
  members          = [azuread_user.dept[each.key].object_id]
}

resource "azuread_group" "cloud_admins" {
  display_name     = "grp-tf-cloud-admins"
  security_enabled = true
  members          = [azuread_user.dept["admin"].object_id]
}

# --- RBAC Assignments ---
resource "azurerm_role_assignment" "dept" {
  for_each = local.departments

  scope                = azurerm_resource_group.dept[each.key].id
  role_definition_name = each.value.role
  principal_id         = azuread_group.dept[each.key].object_id
}

resource "azurerm_role_assignment" "cloud_admins" {
  scope                = local.subscription_scope
  role_definition_name = "Contributor"
  principal_id         = azuread_group.cloud_admins.object_id
}

# --- Governance Policies (applied after initial VNets exist) ---
resource "azurerm_subscription_policy_assignment" "locations" {
  name                 = "tf-allowed-locations"
  subscription_id      = local.subscription_scope
  policy_definition_id = local.policy_defs.allowed_locations
  parameters = jsonencode({
    listOfAllowedLocations = { value = [var.location] }
  })

  depends_on = [azurerm_virtual_network.dept]
}

resource "azurerm_subscription_policy_assignment" "department_tag" {
  name                 = "tf-require-department-tag"
  subscription_id      = local.subscription_scope
  policy_definition_id = local.policy_defs.require_dept_tag
  parameters = jsonencode({
    tagName = { value = "Department" }
  })

  depends_on = [azurerm_virtual_network.dept]
}

# --- Resource Locks ---
resource "azurerm_management_lock" "protected_departments" {
  for_each = {
    for k, v in local.departments : k => v if v.lock_delete
  }

  name       = "lock-${each.key}"
  scope      = azurerm_resource_group.dept[each.key].id
  lock_level = "CanNotDelete"

  depends_on = [azurerm_virtual_network.dept]
}

# --- Cost Guardrails ---
resource "azurerm_consumption_budget_subscription" "lab" {
  name            = "budget-tf-lab"
  subscription_id = local.subscription_scope
  amount          = var.budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  dynamic "notification" {
    for_each = [50, 80, 100]
    content {
      operator       = "GreaterThanOrEqualTo"
      threshold      = notification.value
      contact_emails = [var.alert_email]
    }
  }
}
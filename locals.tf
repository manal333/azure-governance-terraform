locals {
  subscription_scope = "/subscriptions/${var.subscription_id}"
  initial_domain     = data.azuread_domains.default.domains[0].domain_name

  departments = {
    it = {
      role        = "Contributor"
      lock_delete = false
    }
    finance = {
      role        = "Reader"
      lock_delete = true
    }
    hr = {
      role        = "Reader"
      lock_delete = false
    }
  }

  # Built-in Azure Policy definition IDs
  policy_defs = {
    allowed_locations = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"
    require_dept_tag  = "/providers/Microsoft.Authorization/policyDefinitions/871b6d14-10aa-478d-b590-94f262ecfa99"
  }
}
terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm" }
    azapi   = { source = "Azure/azapi" }
  }
}

# Computed output remains unknown during plan, without any Azure operations.
resource "terraform_data" "workspace" {
  input = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.OperationalInsights/workspaces/example-law"
}

module "function" {
  source                     = "../../.."
  name                       = "example-function"
  resource_group_name        = "example-rg"
  location                   = "westeurope"
  service_plan_name          = "example-plan"
  storage_account_name       = "examplestorage"
  storage_account_access_key = "PLACEHOLDER"
  diagnostics_enabled        = true
  log_analytics_workspace_id = terraform_data.workspace.output
}

output "name" {
  value = module.function.name
}

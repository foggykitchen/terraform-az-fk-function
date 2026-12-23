mock_provider "azurerm" {
  mock_resource "azurerm_linux_function_app" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.Web/sites/example-function"
    }
  }
  mock_resource "azurerm_service_plan" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.Web/serverFarms/example-plan"
    }
  }
}
mock_provider "azapi" {}

variables {
  name                       = "example-function"
  resource_group_name        = "example-rg"
  location                   = "westeurope"
  service_plan_name          = "example-plan"
  storage_account_name       = "examplestorage"
  storage_account_access_key = "PLACEHOLDER"
  app_settings               = { EXAMPLE = "managed" }
  secrets = {
    TOKEN = { key_vault_secret_id = "https://example.vault.azure.net/secrets/example" }
  }
}

run "default_preserves_v010_zip_configuration" {
  command = plan
  variables { zip_deploy_file = "function.zip" }

  assert {
    condition     = length(azurerm_linux_function_app.this) == 1 && length(azurerm_linux_function_app.pipeline) == 0
    error_message = "The original app must map to this[0] only."
  }

  assert {
    condition = (
      output.name == var.name &&
      azurerm_linux_function_app.this[0].zip_deploy_file == "function.zip" &&
      local.function_app.site_config[0].application_stack[0].python_version == "3.12" &&
      local.function_app.app_settings["EXAMPLE"] == "managed"
    )
    error_message = "Default package, runtime, settings and output should remain unchanged."
  }
}

run "external_package" {
  command = plan
  variables { deployment_managed_by_pipeline = true }

  assert {
    condition     = length(azurerm_linux_function_app.this) == 0 && length(azurerm_linux_function_app.pipeline) == 1
    error_message = "Only the pipeline app should exist."
  }

  assert {
    condition = (
      output.name == var.name &&
      var.zip_deploy_file == null &&
      local.function_app.site_config[0].application_stack[0].python_version == "3.12" &&
      local.function_app.app_settings["EXAMPLE"] == "managed" &&
      local.function_app.app_settings["TOKEN"] == "@Microsoft.KeyVault(SecretUri=https://example.vault.azure.net/secrets/example)"
    )
    error_message = "External deployment must preserve runtime, settings and Key Vault references."
  }
}

run "reject_zip" {
  command = plan
  variables {
    deployment_managed_by_pipeline = true
    zip_deploy_file                = "function.zip"
  }
  expect_failures = [azurerm_linux_function_app.pipeline[0]]
}

run "diagnostics_default_disabled" {
  command = plan
  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.this) == 0
    error_message = "Diagnostics must remain disabled without a workspace."
  }
}

run "diagnostics_existing_workspace" {
  command = plan
  variables {
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.OperationalInsights/workspaces/example-law"
  }
  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.this) == 1
    error_message = "Legacy callers with a known workspace must retain diagnostics."
  }
}

run "diagnostics_explicit_disabled" {
  command = plan
  variables {
    diagnostics_enabled        = false
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.OperationalInsights/workspaces/example-law"
  }
  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.this) == 0
    error_message = "Explicit false must disable diagnostics."
  }
}

run "reject_diagnostics_missing_workspace" {
  command = plan
  variables { diagnostics_enabled = true }
  expect_failures = [azurerm_monitor_diagnostic_setting.this[0]]
}

run "reject_diagnostics_blank_workspace" {
  command = plan
  variables {
    diagnostics_enabled        = true
    log_analytics_workspace_id = "   "
  }
  expect_failures = [azurerm_monitor_diagnostic_setting.this[0]]
}

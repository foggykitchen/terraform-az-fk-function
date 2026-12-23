mock_provider "azurerm" {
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

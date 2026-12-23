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

run "diagnostics_unknown_workspace" {
  command = plan
  module { source = "./tests/fixtures/unknown_workspace" }
  assert {
    condition     = output.name == "example-function"
    error_message = "Planning must succeed when the workspace ID is unknown."
  }
}

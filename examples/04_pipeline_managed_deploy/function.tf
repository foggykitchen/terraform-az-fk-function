module "function" {
  source = "../../"

  name                = "fk-fn-external-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  service_plan_name = "fk-fn-external-plan-${random_string.suffix.result}"
  sku_name          = "Y1"

  storage_account_name       = module.storage.storage_account_name
  storage_account_access_key = module.storage.primary_access_key

  runtime_stack = {
    language = "python"
    version  = "3.12"
  }

  deployment_managed_by_pipeline = var.deployment_managed_by_pipeline
  tags                           = var.tags
}

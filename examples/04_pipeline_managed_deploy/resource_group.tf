resource "azurerm_resource_group" "this" {
  name     = "fk-fn-external-${random_string.suffix.result}"
  location = var.location
  tags     = var.tags
}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

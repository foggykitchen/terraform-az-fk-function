module "storage" {
  source = "github.com/foggykitchen/terraform-az-fk-storage?ref=v1.1.0"

  name                = "fkfnexternal${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  tags                = var.tags
}

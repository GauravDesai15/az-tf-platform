data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "rg" {
    name        = var.resource_group_name
    location    = var.location
}

resource "azurerm_service_plan" "plan" {
    name                = "test-linux-plan"
    resource_group_name = azurerm_resource_group.rg.name
    location            = azurerm_resource_group.rg.location
    os_type             = "Linux"
    sku_name            = "F1"
}

resource "azurerm_linux_web_app" "app" {
    name                = var.app_name
    resource_group_name = azurerm_resource_group.rg.name
    location            = azurerm_resource_group.rg.location
    service_plan_id     = azurerm_service_plan.plan.id

    site_config {
        always_on = false
        application_stack {
            python_version = "3.10"
        }
    }

    identity {
        type = "SystemAssigned"
    }
}

resource "azurerm_key_vault" "kv" {
    name                        = var.kv_name
    location                    = azurerm_resource_group.rg.location
    resource_group_name         = azurerm_resource_group.rg.name
    tenant_id                   = data.azurerm_client_config.current.tenant_id
    sku_name                    = "standard"

    enable_rbac_authorization   = true
    purge_protection_enabled    = false
    soft_delete_retention_days  = 7
}
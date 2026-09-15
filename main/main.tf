terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "nordstokke-tfstate-rg"
    storage_account_name = "nordstokketfstate"
    container_name       = "tfstate"
    key                  = "main.tfstate"
  }
}

provider "azurerm" {
  features {}
  subscription_id = "a85759b4-1983-48f8-a6bf-1cef709b9006"
}

# =============================================================================
# Resource Group
# =============================================================================

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = "nordstokke"
    environment = "learning"
    managed_by  = "terraform"
  }
}

# =============================================================================
# Virtual Network — AKS needs a subnet ready when we spin it up
# =============================================================================

resource "azurerm_virtual_network" "main" {
  name                = "nordstokke-vnet"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = ["10.10.0.0/16"]

  tags = azurerm_resource_group.main.tags
}

resource "azurerm_subnet" "aks" {
  name                 = "aks-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.10.1.0/24"]
}

resource "azurerm_subnet" "general" {
  name                 = "general-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.10.2.0/24"]
}

# =============================================================================
# Azure Container Registry — Basic tier, always on (~$5/month)
# =============================================================================

resource "azurerm_container_registry" "main" {
  name                = "nordstokkeacr"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false

  tags = azurerm_resource_group.main.tags
}

# =============================================================================
# Static Web App — hosts nordstokke.no (free tier)
# =============================================================================
# This creates the SWA resource. The actual deployment happens via a GitHub
# Actions workflow in the website repo, using the deployment token (api_key)
# that this resource generates. Think of it like creating an empty slot that
# the CI/CD pipeline fills with your built website.

resource "azurerm_static_web_app" "web" {
  name                = "nordstokke-web"
  resource_group_name = azurerm_resource_group.main.name
  location            = "westeurope" # SWA has limited region availability — norwayeast not supported
  sku_tier            = "Free"
  sku_size            = "Free"

  tags = azurerm_resource_group.main.tags


  # Azure writes repository_url/repository_branch onto the SWA itself when the
  # GitHub Actions workflow deploys using the API token. They can't be managed
  # here (repository_token must be set alongside them and can't be read back),
  # so Terraform would try to null them on every plan and CI would re-set them.
  # See: provider docs for azurerm_static_web_app, "repository_*" arguments.
  lifecycle {
    ignore_changes = [
      repository_url,
      repository_branch,
    ]
  }
}

# =============================================================================
# Budget Alert — critical cost protection
# =============================================================================

resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "nordstokke-monthly-budget"
  subscription_id = "/subscriptions/a85759b4-1983-48f8-a6bf-1cef709b9006"
  amount          = var.budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-05-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 70
    operator       = "GreaterThan"
    contact_emails = [var.budget_alert_email]
    threshold_type = "Actual"
  }

  notification {
    enabled        = true
    threshold      = 95
    operator       = "GreaterThan"
    contact_emails = [var.budget_alert_email]
    threshold_type = "Actual"
  }
}

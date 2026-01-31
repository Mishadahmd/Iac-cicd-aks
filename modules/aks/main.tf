terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.80.0"
    }
  }
}

provider "azurerm" {
  features {}
  
  skip_provider_registration = false
}

# Resource Group
resource "azurerm_resource_group" "aks_rg" {
  name       = var.resource_group_name
  location   = var.location
  
  tags = merge(
    var.common_tags,
    {
      Resource = "Resource Group"
      Name     = var.resource_group_name
    }
  )
}

# Virtual Network
resource "azurerm_virtual_network" "aks_vnet" {
  name                = var.vnet_name
  address_space       = var.vnet_address_space
  location            = azurerm_resource_group.aks_rg.location
  resource_group_name = azurerm_resource_group.aks_rg.name

  tags = merge(
    var.common_tags,
    {
      Resource = "Virtual Network"
      Name     = var.vnet_name
    }
  )
}

# Subnet for AKS
resource "azurerm_subnet" "aks_subnet" {
  name                 = var.aks_subnet_name
  resource_group_name  = azurerm_resource_group.aks_rg.name
  virtual_network_name = azurerm_virtual_network.aks_vnet.name
  address_prefixes     = var.aks_subnet_address_prefixes

  # Service endpoints for Azure services
  service_endpoints = [
    "Microsoft.Storage",
    "Microsoft.KeyVault",
    "Microsoft.ContainerRegistry"
  ]
}

# User Managed Identity for AKS
resource "azurerm_user_assigned_identity" "aks_identity" {
  name                = "${var.cluster_name}-msi"
  resource_group_name = azurerm_resource_group.aks_rg.name
  location            = azurerm_resource_group.aks_rg.location

  tags = merge(
    var.common_tags,
    {
      Resource = "User Assigned Identity"
      Name     = "${var.cluster_name}-msi"
    }
  )
}

# Role Assignment for AKS Identity - Network Contributor
resource "azurerm_role_assignment" "aks_network_contributor" {
  scope              = azurerm_virtual_network.aks_vnet.id
  role_definition_name = "Network Contributor"
  principal_id       = azurerm_user_assigned_identity.aks_identity.principal_id
}

# AKS Cluster
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.cluster_name
  location            = azurerm_resource_group.aks_rg.location
  resource_group_name = azurerm_resource_group.aks_rg.name
  kubernetes_version  = var.kubernetes_version
  dns_prefix          = var.dns_prefix != null ? var.dns_prefix : var.cluster_name
  
  # Define default node pool
  default_node_pool {
    name                        = var.default_node_pool_name
    node_count                  = var.default_node_pool_node_count
    vm_size                     = var.default_node_pool_vm_size
    os_disk_size_gb             = var.os_disk_size_gb
    vnet_subnet_id              = azurerm_subnet.aks_subnet.id
    availability_zones          = var.availability_zones
    enable_auto_scaling         = var.enable_auto_scaling
    min_count                   = var.enable_auto_scaling ? var.min_count : null
    max_count                   = var.enable_auto_scaling ? var.max_count : null
    temporary_name_for_rotation = var.temporary_name_for_rotation
    
    # Kubelet configuration
    kubelet_config {
      cpu_manager_policy        = var.cpu_manager_policy
      topology_manager_policy   = var.topology_manager_policy
      allowed_unsafe_sysctls    = var.allowed_unsafe_sysctls
      container_log_max_size_mb = var.container_log_max_size_mb
      container_log_max_file    = var.container_log_max_file
    }

    tags = merge(
      var.common_tags,
      {
        Resource = "Default Node Pool"
        Name     = var.default_node_pool_name
      }
    )
  }

  # Identity configuration with User Assigned Identity
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks_identity.id]
  }

  # Network configuration
  network_profile {
    network_plugin    = var.network_plugin
    network_policy    = var.network_policy
    service_cidr      = var.service_cidr
    dns_service_ip    = var.dns_service_ip
    docker_bridge_cidr = var.docker_bridge_cidr
    outbound_type     = var.outbound_type
    load_balancer_sku = var.load_balancer_sku
  }

  # API Server Access
  api_server_access_profile {
    authorized_ip_ranges = var.api_server_authorized_ip_ranges
    subnet_id            = var.api_server_subnet_id
  }

  # Azure Policy
  azure_policy_enabled = var.azure_policy_enabled

  # Monitoring and logging
  monitor_metrics {
    enabled = var.monitor_metrics_enabled
  }

  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }

  # Auto upgrade configuration
  automatic_channel_upgrade = var.automatic_channel_upgrade

  # Node OS Channel Upgrade
  node_os_channel_upgrade = var.node_os_channel_upgrade

  # RBAC
  role_based_access_control_enabled = var.rbac_enabled

  # Local accounts
  local_account_disabled = var.local_account_disabled

  tags = merge(
    var.common_tags,
    {
      Resource = "AKS Cluster"
      Name     = var.cluster_name
    }
  )

  depends_on = [
    azurerm_role_assignment.aks_network_contributor
  ]
}

# Additional Node Pool (optional)
resource "azurerm_kubernetes_cluster_node_pool" "additional_pools" {
  for_each = var.additional_node_pools

  name                  = each.key
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks.id
  node_count            = each.value.node_count
  vm_size               = each.value.vm_size
  os_disk_size_gb       = each.value.os_disk_size_gb
  availability_zones    = each.value.availability_zones
  enable_auto_scaling   = each.value.enable_auto_scaling
  min_count             = each.value.enable_auto_scaling ? each.value.min_count : null
  max_count             = each.value.enable_auto_scaling ? each.value.max_count : null
  vnet_subnet_id        = azurerm_subnet.aks_subnet.id
  priority              = each.value.priority
  spot_max_price        = each.value.priority == "Spot" ? each.value.spot_max_price : null
  eviction_policy       = each.value.priority == "Spot" ? each.value.eviction_policy : null
  node_labels           = each.value.node_labels
  node_taints           = each.value.node_taints

  tags = merge(
    var.common_tags,
    {
      Resource = "Node Pool"
      Name     = each.key
    }
  )
}

# Container Registry Role Assignment
resource "azurerm_role_assignment" "aks_acr_pull" {
  count              = var.container_registry_id != null ? 1 : 0
  scope              = var.container_registry_id
  role_definition_name = "AcrPull"
  principal_id       = azurerm_user_assigned_identity.aks_identity.principal_id
}

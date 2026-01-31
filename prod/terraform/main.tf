module "aks" {
  source = "../../modules/aks"

  # Resource Group and Location
  resource_group_name = var.resource_group_name
  location            = var.location

  # Cluster Configuration
  cluster_name       = var.cluster_name
  dns_prefix         = var.dns_prefix
  kubernetes_version = var.kubernetes_version

  # Virtual Network Configuration
  vnet_name                   = var.vnet_name
  vnet_address_space          = var.vnet_address_space
  aks_subnet_name             = var.aks_subnet_name
  aks_subnet_address_prefixes = var.aks_subnet_address_prefixes

  # Default Node Pool
  default_node_pool_name       = var.default_node_pool_name
  default_node_pool_node_count = var.default_node_pool_node_count
  default_node_pool_vm_size    = var.default_node_pool_vm_size
  os_disk_size_gb              = var.os_disk_size_gb
  availability_zones           = var.availability_zones

  # Auto Scaling
  enable_auto_scaling = var.enable_auto_scaling
  min_count           = var.min_count
  max_count           = var.max_count

  # Kubelet Configuration
  cpu_manager_policy      = var.cpu_manager_policy
  topology_manager_policy = var.topology_manager_policy
  allowed_unsafe_sysctls  = var.allowed_unsafe_sysctls
  container_log_max_size_mb = var.container_log_max_size_mb
  container_log_max_file  = var.container_log_max_file

  # Network Configuration
  network_plugin         = var.network_plugin
  network_policy         = var.network_policy
  service_cidr           = var.service_cidr
  dns_service_ip         = var.dns_service_ip
  docker_bridge_cidr     = var.docker_bridge_cidr
  outbound_type          = var.outbound_type
  load_balancer_sku      = var.load_balancer_sku

  # API Server Access
  api_server_authorized_ip_ranges = var.api_server_authorized_ip_ranges
  api_server_subnet_id            = var.api_server_subnet_id

  # Security and Features
  azure_policy_enabled      = var.azure_policy_enabled
  monitor_metrics_enabled   = var.monitor_metrics_enabled
  log_analytics_workspace_id = var.log_analytics_workspace_id

  # Automatic Upgrades
  automatic_channel_upgrade = var.automatic_channel_upgrade
  node_os_channel_upgrade   = var.node_os_channel_upgrade

  # RBAC
  rbac_enabled           = var.rbac_enabled
  local_account_disabled = var.local_account_disabled

  # Additional Node Pools
  additional_node_pools = var.additional_node_pools

  # Container Registry
  container_registry_id = var.container_registry_id

  # Tags
  common_tags = merge(
    var.common_tags,
    {
      Environment = "PROD"
      ManagedBy   = "Terraform"
    }
  )
}

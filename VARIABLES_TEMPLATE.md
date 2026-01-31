# Terraform Variables File Template
# Copy this file and customize for your environment

# NOTE: This file contains examples and should be customized for your specific setup
# Key points:
# - Never commit sensitive values to version control
# - Use different values for each environment
# - Store secrets in Azure Key Vault instead of tfvars
# - Always use terraform.tfvars for environment-specific values

resource_group_name = "rg-aks-myenv"
location            = "eastus"          # Options: eastus, westus, northeurope, etc.

cluster_name       = "aks-myenv-cluster"
dns_prefix         = "aks-myenv"
kubernetes_version = null  # null = default LTS version, or specify like "1.28"

# Virtual Network
vnet_name                   = "vnet-aks-myenv"
vnet_address_space          = ["10.0.0.0/16"]
aks_subnet_name             = "subnet-aks-myenv"
aks_subnet_address_prefixes = ["10.0.1.0/24"]

# Default Node Pool
default_node_pool_name       = "systempool"
default_node_pool_node_count = 3
default_node_pool_vm_size    = "Standard_D2s_v3"
os_disk_size_gb              = 128
availability_zones           = ["1", "2", "3"]

# Auto Scaling
enable_auto_scaling = true
min_count           = 2
max_count           = 10

# Kubelet Configuration
cpu_manager_policy        = "none"
topology_manager_policy   = "none"
allowed_unsafe_sysctls    = []
container_log_max_size_mb = 50
container_log_max_file    = 5

# Network Configuration
network_plugin     = "azure"      # azure or kubenet
network_policy     = "azure"      # azure, calico, or cilium
service_cidr       = "10.1.0.0/16"
dns_service_ip     = "10.1.0.10"
docker_bridge_cidr = "172.17.0.1/16"
outbound_type      = "loadBalancer"  # loadBalancer, userDefinedRouting, or managedNATGateway
load_balancer_sku  = "standard"      # standard or basic

# API Server Access
api_server_authorized_ip_ranges = []  # Empty = public, add IPs to restrict access
api_server_subnet_id            = null  # Set for private API server

# Security and Features
azure_policy_enabled       = true
monitor_metrics_enabled    = false
log_analytics_workspace_id = null  # Set your Log Analytics workspace ID

# Automatic Upgrades
automatic_channel_upgrade = "patch"  # patch, rapid, node-image, stable, or none
node_os_channel_upgrade   = "NodeImage"  # Unmanaged, SecurityPatch, Planned, or NodeImage

# RBAC and Access
rbac_enabled           = true
local_account_disabled = false  # true = disable local accounts (requires managed AAD)

# Additional Node Pools - Custom workload pools
additional_node_pools = {
  # Example workload pool
  # workload = {
  #   node_count         = 2
  #   vm_size            = "Standard_D2s_v3"
  #   os_disk_size_gb    = 128
  #   availability_zones = ["1", "2", "3"]
  #   enable_auto_scaling = true
  #   min_count          = 1
  #   max_count          = 5
  #   priority           = "Regular"  # Regular or Spot
  #   spot_max_price     = ""         # Only for Spot instances
  #   eviction_policy    = ""         # Delete or Deallocate for Spot
  #   node_labels = {
  #     workload = "general"
  #   }
  #   node_taints = []
  # }
}

# Container Registry
container_registry_id = null  # Set to ACR resource ID if using: /subscriptions/.../registries/myregistry

# Common Tags - Applied to all resources
common_tags = {
  Project             = "AKS-Infrastructure"
  Environment         = "MyEnv"
  CostCenter          = "Engineering"
  Owner               = "DevOps-Team"
  CreatedBy           = "Terraform"
  BackupRequired      = "false"
  DisasterRecovery    = "false"
  AutoShutdown        = "false"
  Compliance          = "SOC2"  # Add relevant compliance frameworks
  DataClassification  = "Internal"
}

# ============================================================================
# CUSTOMIZATION GUIDE
# ============================================================================
# 
# VM Size Options:
#   Testing/UAT: Standard_D2s_v3, Standard_B2s
#   Production: Standard_D4s_v3, Standard_D8s_v3, Standard_E4s_v3
#   GPU: Standard_NC6s_v3, Standard_ND6s
#
# Regions:
#   East US: eastus
#   West US: westus2
#   North Europe: northeurope
#   UK South: uksouth
#   East Asia: eastasia
#   Southeast Asia: southeastasia
#
# Network Policies:
#   azure: Azure-native, best for pure Kubernetes networking
#   calico: Open-source, flexible network policies
#   cilium: eBPF-based, advanced networking
#
# Upgrade Channels:
#   patch: Only patch updates (1.28.x)
#   rapid: Quick feature updates
#   stable: Stable, tested releases
#   none: Manual management
#
# Storage Classes and PVCs:
#   Remember to configure storage class for persistent data
#   See AKS documentation for storage options
#
# ============================================================================

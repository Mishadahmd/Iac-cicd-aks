variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9._-]{1,90}$", var.resource_group_name))
    error_message = "Resource group name must be 1-90 characters long and can only contain alphanumeric characters, periods, underscores, and hyphens."
  }
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  validation {
    condition     = can(regex("^[a-z]+$|^[a-z]+-[a-z]+(-[0-9]+)?$", replace(var.location, " ", "-")))
    error_message = "Location must be a valid Azure region."
  }
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,61}[a-zA-Z0-9]$", var.cluster_name))
    error_message = "Cluster name must be 1-63 characters, start with alphanumeric, end with alphanumeric, and can contain hyphens."
  }
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS cluster. If null, cluster_name is used"
  type        = string
  default     = null
}

variable "kubernetes_version" {
  description = "Kubernetes version to use for the cluster"
  type        = string
  default     = null # Uses default version if not specified
}

# VNet Configuration
variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
  validation {
    condition     = length(var.vnet_address_space) > 0
    error_message = "At least one address space must be specified."
  }
}

variable "aks_subnet_name" {
  description = "Name of the AKS subnet"
  type        = string
  default     = "aks-subnet"
}

variable "aks_subnet_address_prefixes" {
  description = "Address prefixes for the AKS subnet"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

# Default Node Pool Configuration
variable "default_node_pool_name" {
  description = "Name of the default node pool"
  type        = string
  default     = "systempool"
  validation {
    condition     = can(regex("^[a-z][a-z0-9]{0,11}$", var.default_node_pool_name))
    error_message = "Node pool name must be 1-12 characters, lowercase alphanumeric only, and start with a letter."
  }
}

variable "default_node_pool_node_count" {
  description = "Initial number of nodes in the default node pool"
  type        = number
  default     = 3
  validation {
    condition     = var.default_node_pool_node_count >= 1 && var.default_node_pool_node_count <= 1000
    error_message = "Node count must be between 1 and 1000."
  }
}

variable "default_node_pool_vm_size" {
  description = "VM size for nodes in the default node pool"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "os_disk_size_gb" {
  description = "Disk size (in GB) to provision for each node"
  type        = number
  default     = 128
  validation {
    condition     = var.os_disk_size_gb >= 30
    error_message = "OS disk size must be at least 30 GB."
  }
}

variable "availability_zones" {
  description = "List of availability zones where nodes should be created"
  type        = list(string)
  default     = ["1", "2", "3"]
}

# Auto Scaling Configuration
variable "enable_auto_scaling" {
  description = "Enable auto scaling for the default node pool"
  type        = bool
  default     = true
}

variable "min_count" {
  description = "Minimum number of nodes"
  type        = number
  default     = 3
  validation {
    condition     = var.min_count >= 1
    error_message = "Minimum node count must be at least 1."
  }
}

variable "max_count" {
  description = "Maximum number of nodes"
  type        = number
  default     = 10
  validation {
    condition     = var.max_count >= var.min_count
    error_message = "Maximum node count must be greater than or equal to minimum node count."
  }
}

variable "temporary_name_for_rotation" {
  description = "Temporary name for node pool rotation"
  type        = string
  default     = "tmppool"
}

# Kubelet Configuration
variable "cpu_manager_policy" {
  description = "CPU manager policy for kubelet"
  type        = string
  default     = "none"
  validation {
    condition     = contains(["none", "static"], var.cpu_manager_policy)
    error_message = "CPU manager policy must be either 'none' or 'static'."
  }
}

variable "topology_manager_policy" {
  description = "Topology manager policy for kubelet"
  type        = string
  default     = "none"
  validation {
    condition     = contains(["none", "best-effort", "restricted", "single-numa-node"], var.topology_manager_policy)
    error_message = "Topology manager policy must be one of: none, best-effort, restricted, single-numa-node."
  }
}

variable "allowed_unsafe_sysctls" {
  description = "List of allowed unsafe sysctls"
  type        = list(string)
  default     = []
}

variable "container_log_max_size_mb" {
  description = "Maximum size of container logs (in MB)"
  type        = number
  default     = 50
}

variable "container_log_max_file" {
  description = "Maximum number of container log files"
  type        = number
  default     = 5
}

# Network Configuration
variable "network_plugin" {
  description = "Network plugin for AKS (azure or kubenet)"
  type        = string
  default     = "azure"
  validation {
    condition     = contains(["azure", "kubenet"], var.network_plugin)
    error_message = "Network plugin must be either 'azure' or 'kubenet'."
  }
}

variable "network_policy" {
  description = "Network policy for AKS"
  type        = string
  default     = "azure"
  validation {
    condition     = contains(["azure", "calico", "cilium"], var.network_policy)
    error_message = "Network policy must be one of: azure, calico, cilium."
  }
}

variable "service_cidr" {
  description = "CIDR for Kubernetes service addresses"
  type        = string
  default     = "10.1.0.0/16"
}

variable "dns_service_ip" {
  description = "IP address within the service_cidr for DNS"
  type        = string
  default     = "10.1.0.10"
}

variable "docker_bridge_cidr" {
  description = "CIDR for Docker bridge network"
  type        = string
  default     = "172.17.0.1/16"
}

variable "outbound_type" {
  description = "Outbound type (loadBalancer, userDefinedRouting, or managedNATGateway)"
  type        = string
  default     = "loadBalancer"
  validation {
    condition     = contains(["loadBalancer", "userDefinedRouting", "managedNATGateway"], var.outbound_type)
    error_message = "Outbound type must be one of: loadBalancer, userDefinedRouting, managedNATGateway."
  }
}

variable "load_balancer_sku" {
  description = "SKU for the load balancer (standard or basic)"
  type        = string
  default     = "standard"
  validation {
    condition     = contains(["standard", "basic"], var.load_balancer_sku)
    error_message = "Load balancer SKU must be either 'standard' or 'basic'."
  }
}

# API Server Access
variable "api_server_authorized_ip_ranges" {
  description = "List of authorized IP ranges for API server access"
  type        = list(string)
  default     = []
}

variable "api_server_subnet_id" {
  description = "Subnet ID for API server. If provided, enables private API server endpoint"
  type        = string
  default     = null
}

# Security and Features
variable "azure_policy_enabled" {
  description = "Enable Azure Policy for AKS"
  type        = bool
  default     = true
}

variable "monitor_metrics_enabled" {
  description = "Enable monitor metrics for AKS"
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for AKS monitoring"
  type        = string
  default     = null
}

variable "automatic_channel_upgrade" {
  description = "Automatic upgrade channel (patch, rapid, node-image, stable, none)"
  type        = string
  default     = "patch"
  validation {
    condition     = contains(["patch", "rapid", "node-image", "stable", "none"], var.automatic_channel_upgrade)
    error_message = "Automatic channel upgrade must be one of: patch, rapid, node-image, stable, none."
  }
}

variable "node_os_channel_upgrade" {
  description = "Node OS upgrade channel (Unmanaged, SecurityPatch, Planned, NodeImage)"
  type        = string
  default     = "NodeImage"
  validation {
    condition     = contains(["Unmanaged", "SecurityPatch", "Planned", "NodeImage"], var.node_os_channel_upgrade)
    error_message = "Node OS channel upgrade must be one of: Unmanaged, SecurityPatch, Planned, NodeImage."
  }
}

variable "rbac_enabled" {
  description = "Enable RBAC for AKS"
  type        = bool
  default     = true
}

variable "local_account_disabled" {
  description = "Disable local account access (requires managed AAD)"
  type        = bool
  default     = false
}

# Additional Node Pools
variable "additional_node_pools" {
  description = "Additional node pools configuration"
  type = map(object({
    node_count         = number
    vm_size            = string
    os_disk_size_gb    = number
    availability_zones = list(string)
    enable_auto_scaling = bool
    min_count          = number
    max_count          = number
    priority           = string
    spot_max_price     = string
    eviction_policy    = string
    node_labels        = map(string)
    node_taints        = list(string)
  }))
  default = {}
}

# Container Registry
variable "container_registry_id" {
  description = "Container Registry ID for AcrPull role assignment"
  type        = string
  default     = null
}

# Tags
variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default     = {}
  validation {
    condition     = length(var.common_tags) <= 50
    error_message = "Maximum 50 tags are allowed."
  }
}

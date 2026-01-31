variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS cluster"
  type        = string
  default     = null
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = null
}

variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
}

variable "aks_subnet_name" {
  description = "Name of the AKS subnet"
  type        = string
}

variable "aks_subnet_address_prefixes" {
  description = "Address prefixes for the AKS subnet"
  type        = list(string)
}

variable "default_node_pool_name" {
  description = "Name of the default node pool"
  type        = string
}

variable "default_node_pool_node_count" {
  description = "Initial number of nodes in the default node pool"
  type        = number
}

variable "default_node_pool_vm_size" {
  description = "VM size for nodes in the default node pool"
  type        = string
}

variable "os_disk_size_gb" {
  description = "Disk size (in GB) for each node"
  type        = number
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}

variable "enable_auto_scaling" {
  description = "Enable auto scaling"
  type        = bool
}

variable "min_count" {
  description = "Minimum number of nodes"
  type        = number
}

variable "max_count" {
  description = "Maximum number of nodes"
  type        = number
}

variable "cpu_manager_policy" {
  description = "CPU manager policy"
  type        = string
}

variable "topology_manager_policy" {
  description = "Topology manager policy"
  type        = string
}

variable "allowed_unsafe_sysctls" {
  description = "List of allowed unsafe sysctls"
  type        = list(string)
}

variable "container_log_max_size_mb" {
  description = "Maximum size of container logs"
  type        = number
}

variable "container_log_max_file" {
  description = "Maximum number of container log files"
  type        = number
}

variable "network_plugin" {
  description = "Network plugin"
  type        = string
}

variable "network_policy" {
  description = "Network policy"
  type        = string
}

variable "service_cidr" {
  description = "CIDR for Kubernetes services"
  type        = string
}

variable "dns_service_ip" {
  description = "IP address for DNS service"
  type        = string
}

variable "docker_bridge_cidr" {
  description = "CIDR for Docker bridge"
  type        = string
}

variable "outbound_type" {
  description = "Outbound type"
  type        = string
}

variable "load_balancer_sku" {
  description = "Load balancer SKU"
  type        = string
}

variable "api_server_authorized_ip_ranges" {
  description = "List of authorized IP ranges for API server"
  type        = list(string)
}

variable "api_server_subnet_id" {
  description = "Subnet ID for API server"
  type        = string
  default     = null
}

variable "azure_policy_enabled" {
  description = "Enable Azure Policy"
  type        = bool
}

variable "monitor_metrics_enabled" {
  description = "Enable monitor metrics"
  type        = bool
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  type        = string
  default     = null
}

variable "automatic_channel_upgrade" {
  description = "Automatic upgrade channel"
  type        = string
}

variable "node_os_channel_upgrade" {
  description = "Node OS channel upgrade"
  type        = string
}

variable "rbac_enabled" {
  description = "Enable RBAC"
  type        = bool
}

variable "local_account_disabled" {
  description = "Disable local account"
  type        = bool
}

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
}

variable "container_registry_id" {
  description = "Container Registry ID"
  type        = string
  default     = null
}

variable "common_tags" {
  description = "Common tags"
  type        = map(string)
}

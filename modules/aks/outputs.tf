output "resource_group_id" {
  description = "ID of the AKS resource group"
  value       = azurerm_resource_group.aks_rg.id
}

output "resource_group_name" {
  description = "Name of the AKS resource group"
  value       = azurerm_resource_group.aks_rg.name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.aks_vnet.id
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.aks_vnet.name
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet"
  value       = azurerm_subnet.aks_subnet.id
}

output "aks_cluster_id" {
  description = "ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.id
}

output "aks_cluster_name" {
  description = "Name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.name
}

output "aks_fqdn" {
  description = "FQDN of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.fqdn
}

output "aks_kube_config_raw" {
  description = "Raw Kubernetes config from the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive   = true
}

output "aks_client_certificate" {
  description = "Client certificate for accessing the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate
  sensitive   = true
}

output "aks_client_key" {
  description = "Client key for accessing the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.kube_config[0].client_key
  sensitive   = true
}

output "aks_cluster_ca_certificate" {
  description = "Cluster CA certificate for accessing the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate
  sensitive   = true
}

output "aks_kube_config_host" {
  description = "Kubernetes API server host"
  value       = azurerm_kubernetes_cluster.aks.kube_config[0].host
}

output "aks_node_resource_group" {
  description = "Auto-generated Resource Group containing AKS resources"
  value       = azurerm_kubernetes_cluster.aks.node_resource_group
}

output "aks_identity_id" {
  description = "User Assigned Identity ID for the AKS cluster"
  value       = azurerm_user_assigned_identity.aks_identity.id
}

output "aks_identity_principal_id" {
  description = "Principal ID of the User Assigned Identity for the AKS cluster"
  value       = azurerm_user_assigned_identity.aks_identity.principal_id
}

output "aks_identity_client_id" {
  description = "Client ID of the User Assigned Identity for the AKS cluster"
  value       = azurerm_user_assigned_identity.aks_identity.client_id
}

output "kubelet_identity" {
  description = "Kubelet identity details"
  value = {
    client_id       = azurerm_kubernetes_cluster.aks.kubelet_identity[0].client_id
    object_id       = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
    user_assigned_identity_id = azurerm_kubernetes_cluster.aks.kubelet_identity[0].user_assigned_identity_id
  }
}

output "additional_node_pool_ids" {
  description = "IDs of the additional node pools"
  value = {
    for pool_name, pool in azurerm_kubernetes_cluster_node_pool.additional_pools :
    pool_name => pool.id
  }
}

output "aks_api_server_fqdn" {
  description = "FQDN of the API server"
  value       = azurerm_kubernetes_cluster.aks.api_server_fqdn
}

output "aks_private_fqdn" {
  description = "Private FQDN of the AKS cluster (if private endpoint is configured)"
  value       = azurerm_kubernetes_cluster.aks.private_fqdn
}

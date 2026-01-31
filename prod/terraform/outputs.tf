# Outputs for PROD AKS Cluster

output "resource_group_id" {
  description = "ID of the AKS resource group"
  value       = module.aks.resource_group_id
}

output "resource_group_name" {
  description = "Name of the AKS resource group"
  value       = module.aks.resource_group_name
}

output "aks_cluster_id" {
  description = "ID of the AKS cluster"
  value       = module.aks.aks_cluster_id
}

output "aks_cluster_name" {
  description = "Name of the AKS cluster"
  value       = module.aks.aks_cluster_name
}

output "aks_fqdn" {
  description = "FQDN of the AKS cluster"
  value       = module.aks.aks_fqdn
}

output "aks_kube_config_raw" {
  description = "Raw Kubernetes config from the AKS cluster"
  value       = module.aks.aks_kube_config_raw
  sensitive   = true
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.aks.vnet_id
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet"
  value       = module.aks.aks_subnet_id
}

output "aks_identity_principal_id" {
  description = "Principal ID of the User Assigned Identity"
  value       = module.aks.aks_identity_principal_id
}

output "aks_node_resource_group" {
  description = "Auto-generated Resource Group containing AKS resources"
  value       = module.aks.aks_node_resource_group
}

output "kubelet_identity" {
  description = "Kubelet identity details"
  value       = module.aks.kubelet_identity
  sensitive   = true
}

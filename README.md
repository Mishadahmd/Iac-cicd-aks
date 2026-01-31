# AKS Terraform Infrastructure - Complete Setup Guide

## Overview

This repository contains a production-grade Terraform infrastructure for managing Azure Kubernetes Service (AKS) clusters across UAT and PROD environments. The setup uses a modular approach with complete environment isolation, Azure Storage Account for state management, and Azure DevOps pipelines for CI/CD deployment.

## Repository Structure

```
aks_terraform_cicd/
├── modules/
│   └── aks/                          # Reusable AKS module
│       ├── main.tf                   # Main resource definitions
│       ├── variables.tf               # Input variables with validations
│       └── outputs.tf                 # Output values
│
├── uat/
│   └── terraform/
│       ├── providers.tf              # Provider configuration
│       ├── main.tf                   # Module instantiation
│       ├── variables.tf              # Local variable declarations
│       ├── terraform.tfvars          # UAT-specific values
│       └── outputs.tf                # Local outputs
│
├── prod/
│   └── terraform/
│       ├── providers.tf              # Provider configuration
│       ├── main.tf                   # Module instantiation
│       ├── variables.tf              # Local variable declarations
│       ├── terraform.tfvars          # PROD-specific values (enhanced security)
│       └── outputs.tf                # Local outputs
│
├── pipelines/
│   ├── uat-pipeline.yaml             # Azure DevOps UAT pipeline
│   └── prod-pipeline.yaml            # Azure DevOps PROD pipeline (enhanced approvals)
│
├── setup-backend.sh                  # Storage account setup script
├── .gitignore                        # Git ignore patterns
└── README.md                         # This file
```

## Key Features

### 1. **Modular Architecture**
- Single reusable AKS module for both environments
- Consistent infrastructure code reduces duplication
- Easy to maintain and update

### 2. **Complete Environment Isolation**
- Separate folders for UAT and PROD
- Separate Terraform state files in Azure Storage
- Different configurations (VM sizes, scaling, security)
- No resource name collisions

### 3. **Production-Grade Configuration**

#### UAT Environment
- Cost-optimized for testing
- Basic monitoring setup
- Open API server access
- Smaller node pools (2-5 nodes)
- Standard tier VMs (D2s_v3)

#### PROD Environment
- High availability setup
- Enhanced security controls
  - Local accounts disabled (enforces managed AAD)
  - Static CPU manager policy
  - Restricted topology manager
  - Azure Policy enabled
- Multi-tier approval process
- Larger node pools (4-20 nodes)
- Performance VMs (D4s_v3)
- Spot instances for cost optimization on batch workloads
- Separate workload and batch node pools

### 4. **Security Best Practices**
- User Assigned Managed Identities
- RBAC enabled
- Azure Policy support
- Network policies (Azure/Calico options)
- Service endpoints configured
- No hardcoded credentials
- Infrastructure as Code (IaC) for audit trails

### 5. **State Management**
- Azure Storage Account as Terraform backend
- Versioning enabled for state files
- Soft delete protection (30 days)
- Encrypted state storage
- Separate state files per environment

### 6. **CI/CD Integration**
- Azure DevOps pipelines for both environments
- Automated validation and formatting checks
- Security scanning (optional with tfsec)
- Manual approval gates
- Post-deployment validation

## Prerequisites

### Required Tools
- Terraform 1.3+
- Azure CLI 2.40+
- kubectl 1.25+
- Git

### Azure Resources
- Azure DevOps organization and project
- Azure subscription with appropriate permissions
- Service Principal or Managed Identity for CI/CD

### Permissions
- Subscription Contributor role (for creating resources)
- Storage Account Contributor (for backend)
- User Access Administrator (for RBAC assignments)

## Setup Instructions

### Step 1: Create Terraform Backend

Run the setup script to create the Azure Storage Account for Terraform state:

```bash
chmod +x setup-backend.sh
./setup-backend.sh uat
./setup-backend.sh prod
```

This will output configuration values needed for the next step.

### Step 2: Configure Azure DevOps Pipeline Variables

In your Azure DevOps project, create the following pipeline variables:

**For Both Pipelines:**
```
AZURE_SERVICE_CONNECTION: <your-service-connection-name>
BACKEND_RESOURCE_GROUP: rg-terraform-backend
BACKEND_STORAGE_ACCOUNT: <storage-account-name>
BACKEND_CONTAINER: tfstate
```

**For UAT Pipeline:**
```
APPROVAL_USERS: <email-list-of-approvers>
```

**For PROD Pipeline:**
```
SECURITY_TEAM: <email-list-of-security-team>
PLATFORM_ENGINEERS: <email-list-of-platform-engineers>
```

### Step 3: Create Azure DevOps Pipelines

1. Go to Azure DevOps Pipelines
2. Create new pipeline
3. Select your repository
4. Configure pipeline:
   - For UAT: Point to `pipelines/uat-pipeline.yaml`
   - For PROD: Point to `pipelines/prod-pipeline.yaml`
5. Save and run

### Step 4: Customize Terraform Variables

#### For UAT:
Edit `uat/terraform/terraform.tfvars`:
- Update `resource_group_name`, `location`
- Adjust `vnet_address_space` if needed
- Configure `api_server_authorized_ip_ranges` (optional)
- Set container registry ID if using ACR

#### For PROD:
Edit `prod/terraform/terraform.tfvars`:
- Update `resource_group_name`, `location`
- Configure `api_server_authorized_ip_ranges` with your IP ranges
- Set `log_analytics_workspace_id` for monitoring
- Configure node pool specifications
- Update approval user lists

### Step 5: Run Pipelines

The pipelines will:
1. Validate Terraform configuration
2. Generate and publish plan
3. Wait for approvals (PROD requires 2-stage approval)
4. Apply infrastructure
5. Validate cluster health

## Environment Differences

### UAT
```
Resource Group: rg-aks-uat
Cluster: aks-uat-cluster
VNet: 10.0.0.0/16
Node Count: 3 (min 2, max 5)
VM Size: Standard_D2s_v3
Disk: 128 GB
Security: Basic
Cost: Low
```

### PROD
```
Resource Group: rg-aks-prod
Cluster: aks-prod-cluster
VNet: 10.10.0.0/16
Node Count: 5 (min 4, max 20)
VM Size: Standard_D4s_v3
Disk: 256 GB
Security: Enhanced
Cost: Medium-High
```

## Terraform State Management

### State Files Location
```
UAT:  <storage-account>/tfstate/uat/terraform.tfstate
PROD: <storage-account>/tfstate/prod/terraform.tfstate
```

### State File Protection
- Versioning enabled (30-day retention)
- Soft delete enabled
- Access restricted to service connection
- Encrypted in transit (HTTPS)

### State Locking
Terraform automatically locks state during plan/apply to prevent concurrent modifications.

## Common Operations

### Local Development

#### Initialize Terraform:
```bash
cd uat/terraform
# or
cd prod/terraform

terraform init \
  -backend-config="resource_group_name=rg-terraform-backend" \
  -backend-config="storage_account_name=<account-name>" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=<uat|prod>/terraform.tfstate"
```

#### Plan Changes:
```bash
terraform plan -var-file=terraform.tfvars -out=tfplan
```

#### Apply Changes:
```bash
terraform apply tfplan
```

#### View Outputs:
```bash
terraform output
```

### Query Cluster Information

#### Get kubeconfig:
```bash
az aks get-credentials \
  --resource-group rg-aks-uat \
  --name aks-uat-cluster
```

#### Check cluster status:
```bash
kubectl cluster-info
kubectl get nodes
kubectl get pods --all-namespaces
```

## Monitoring and Logging

### Enable Log Analytics (Optional)

1. Create Log Analytics workspace:
```bash
az monitor log-analytics workspace create \
  --resource-group rg-aks-prod \
  --workspace-name aks-logs-prod
```

2. Update `terraform.tfvars`:
```hcl
log_analytics_workspace_id = "/subscriptions/.../providers/Microsoft.OperationalInsights/workspaces/aks-logs-prod"
monitor_metrics_enabled = true
```

### View Logs
```bash
# Get workspace ID
WORKSPACE_ID=$(az monitor log-analytics workspace show \
  --resource-group rg-aks-prod \
  --workspace-name aks-logs-prod \
  --query id -o tsv)

# Query logs (example)
az monitor log-analytics query \
  --workspace $WORKSPACE_ID \
  --analytics-query "ContainerLog | limit 10"
```

## Troubleshooting

### Terraform State Lock Issues
```bash
# Remove stuck lock
terraform force-unlock <LOCK-ID>
```

### AKS Cluster Access Issues
```bash
# Reset cluster admin credentials
az aks get-credentials \
  --resource-group <rg-name> \
  --name <cluster-name> \
  --overwrite-existing
```

### Pipeline Failures
1. Check Azure DevOps pipeline logs
2. Verify service connection permissions
3. Validate backend storage account access
4. Check Terraform state for corruption

## Scaling and Updates

### Scale Node Pool
Update `terraform.tfvars`:
```hcl
max_count = 20  # Increase maximum nodes
```

Apply changes:
```bash
terraform apply -var-file=terraform.tfvars
```

### Update Kubernetes Version
```hcl
kubernetes_version = "1.28"  # Update to desired version
```

### Add New Node Pool
Add to `additional_node_pools` in `terraform.tfvars`:
```hcl
additional_node_pools = {
  gpu = {
    node_count         = 2
    vm_size            = "Standard_NC6s_v3"
    os_disk_size_gb    = 256
    availability_zones = ["1", "2", "3"]
    enable_auto_scaling = true
    min_count          = 1
    max_count          = 5
    priority           = "Regular"
    spot_max_price     = ""
    eviction_policy    = ""
    node_labels = {
      workload = "gpu"
      tier     = "gpu"
    }
    node_taints = [
      "gpu=true:NoSchedule"
    ]
  }
}
```

## Cost Optimization

### UAT Environment
- Use Standard_D2s_v3 VMs (cost-effective)
- Enable auto-scaling to scale down unused nodes
- Disable unnecessary monitoring features
- Use spot instances where appropriate

### PROD Environment
- Monitor resource utilization
- Right-size node pool VMs
- Use spot instances for batch workloads
- Implement pod resource requests/limits

## Security Considerations

### Network Security
- Configure API server authorized IP ranges
- Use network policies for pod-to-pod communication
- Enable private endpoints (optional)

### Identity and Access
- User Assigned Managed Identities
- RBAC for all resources
- Managed AAD integration (PROD)

### Data Protection
- Encrypted disks (automatic)
- Encrypted networking
- State file versioning and retention

### Compliance
- Azure Policy for governance
- Resource tagging for cost center tracking
- Audit logging via state versioning

## Support and Documentation

### Terraform Documentation
- [AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [AKS Resources](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster)

### Azure Documentation
- [AKS Best Practices](https://learn.microsoft.com/azure/aks/best-practices)
- [AKS Networking](https://learn.microsoft.com/azure/aks/concepts-network)

## License

[Your License Here]

## Contributing

[Your Contribution Guidelines Here]

## Contact

For questions or issues, contact: platform-engineering@company.com

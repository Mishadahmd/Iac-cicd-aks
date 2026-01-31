# Quick Reference Guide

## Directory Structure
```
aks_terraform_cicd/
├── modules/aks/              # Reusable AKS module
├── uat/terraform/            # UAT environment configuration
├── prod/terraform/           # PROD environment configuration
├── pipelines/                # Azure DevOps pipeline YAMLs
├── README.md                 # Main documentation
├── PIPELINE_SETUP.md         # Pipeline configuration guide
├── VARIABLES_TEMPLATE.md     # Variables customization guide
├── setup-backend.sh          # Backend setup script
├── validate.sh               # Terraform validation script
├── init-local.sh             # Local initialization script
└── .gitignore                # Git ignore file
```

## Quick Start Commands

### 1. Setup Backend (First Time)
```bash
chmod +x setup-backend.sh
./setup-backend.sh uat
./setup-backend.sh prod
```

### 2. Validate Terraform
```bash
chmod +x validate.sh
./validate.sh
```

### 3. Initialize Local Environment
```bash
chmod +x init-local.sh
./init-local.sh uat    # For UAT
./init-local.sh prod   # For PROD
```

### 4. Plan and Apply
```bash
cd uat/terraform  # or prod/terraform
terraform plan -var-file=terraform.tfvars -out=tfplan
terraform apply tfplan
```

## Environment Comparison

| Aspect | UAT | PROD |
|--------|-----|------|
| **Resource Group** | rg-aks-uat | rg-aks-prod |
| **Cluster Name** | aks-uat-cluster | aks-prod-cluster |
| **VM Size** | D2s_v3 | D4s_v3 |
| **Node Count** | 3 (2-5) | 5 (4-20) |
| **Disk Size** | 128GB | 256GB |
| **Approvals** | 1 | 2 (Security + Platform) |
| **Security** | Basic | Enhanced |
| **Cost** | Low | Medium-High |

## File Purposes

### Module Files (modules/aks/)
- **main.tf** - Core AKS and networking resources
- **variables.tf** - Input variable definitions with validations
- **outputs.tf** - Output values for infrastructure details

### Environment Files (uat/terraform/ and prod/terraform/)
- **providers.tf** - Terraform and Azure provider configuration
- **main.tf** - Module instantiation
- **variables.tf** - Variable declarations (passed from tfvars)
- **terraform.tfvars** - Environment-specific values
- **outputs.tf** - Environment-specific outputs

### Pipeline Files (pipelines/)
- **uat-pipeline.yaml** - UAT CI/CD pipeline (single approval)
- **prod-pipeline.yaml** - PROD CI/CD pipeline (enhanced security)

## Key Configurations

### Network Configuration
```
UAT:  10.0.0.0/16   (Subnet: 10.0.1.0/24)
PROD: 10.10.0.0/16  (Subnet: 10.10.1.0/24)

Services:
UAT:  10.1.0.0/16   (DNS: 10.1.0.10)
PROD: 10.11.0.0/16  (DNS: 10.11.0.10)
```

### Node Pool Configuration
**UAT:**
- System Pool: 3 nodes (2-5), D2s_v3
- Workload Pool: 2 nodes (1-3), D2s_v3

**PROD:**
- System Pool: 5 nodes (4-20), D4s_v3
- Workload Pool: 3 nodes (3-10), D4s_v3
- Batch Pool: 2 nodes (1-5), D2s_v3, Spot instances

## Azure DevOps Pipeline Setup

### Variables to Set

**For Both:**
```
AZURE_SERVICE_CONNECTION: <your-connection>
BACKEND_RESOURCE_GROUP: rg-terraform-backend
BACKEND_STORAGE_ACCOUNT: <account-name>
BACKEND_CONTAINER: tfstate
```

**For UAT:**
```
APPROVAL_USERS: approver@company.com
```

**For PROD:**
```
SECURITY_TEAM: security@company.com
PLATFORM_ENGINEERS: platform@company.com
```

## Common Operations

### Get Cluster Credentials
```bash
az aks get-credentials \
  --resource-group rg-aks-uat \
  --name aks-uat-cluster
```

### Check Cluster Status
```bash
kubectl cluster-info
kubectl get nodes
kubectl get pods --all-namespaces
```

### Scale Node Pool
Edit `terraform.tfvars` and update `max_count`, then:
```bash
terraform plan -var-file=terraform.tfvars
terraform apply
```

### Update Kubernetes Version
Edit `kubernetes_version` in `terraform.tfvars`, then apply.

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Backend lock | Wait or `terraform force-unlock <id>` |
| Auth failed | Check service connection permissions |
| Plan diff locally vs pipeline | Ensure tfvars matches pipeline variables |
| Can't access cluster | Run `az aks get-credentials --overwrite-existing` |
| Node not ready | Check node logs: `kubectl describe node <name>` |

## Security Checklist

- [ ] API server IPs restricted (PROD only)
- [ ] Local accounts disabled (PROD)
- [ ] RBAC enabled
- [ ] Azure Policy enabled
- [ ] Network Policy configured
- [ ] Monitoring enabled (PROD)
- [ ] Tags applied to all resources
- [ ] State file versioning enabled
- [ ] Service connection has minimal permissions
- [ ] No hardcoded credentials in code

## Important Notes

1. **State Files**: Never delete or manually edit state files
2. **Credentials**: Use managed identities, never hardcode
3. **Testing**: Always test changes in UAT first
4. **Approvals**: PROD requires multi-level approvals
5. **Backups**: Terraform state is versioned automatically
6. **Scaling**: Test scaling operations in UAT before PROD

## Support Resources

- Terraform: https://www.terraform.io/docs
- Azure Provider: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs
- AKS Docs: https://learn.microsoft.com/azure/aks/
- Azure DevOps: https://learn.microsoft.com/azure/devops/

## Contact & Escalation

| Role | Email | Responsibility |
|------|-------|-----------------|
| DevOps Lead | devops-lead@company.com | Pipeline management |
| Platform Engineering | platform-eng@company.com | Infrastructure design |
| Security Team | security@company.com | Security review (PROD) |
| DBA/Storage | storage-admin@company.com | Backend state management |

---

**Last Updated:** January 30, 2026  
**Version:** 1.0  
**Terraform Version Required:** ≥ 1.3  
**Azure Provider Version:** ≥ 3.80.0

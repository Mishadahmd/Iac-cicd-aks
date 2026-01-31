# Documentation Index

## Getting Started 🚀

Start here! These files provide the quickest path to deployment:

1. **[IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)** - What has been created and ready-to-use status
2. **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Quick lookup guide with common commands
3. **[README.md](README.md)** - Complete comprehensive guide (start if doing deep dive)

## Step-by-Step Implementation 📋

Follow these guides in order:

1. **[DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)** - Detailed step-by-step deployment checklist (RECOMMENDED)
   - Phase 1: Backend Setup
   - Phase 2: Azure DevOps Pipeline Setup
   - Phase 3: Customize Terraform Variables
   - Phase 4: Local Testing
   - Phase 5: First UAT Pipeline Run
   - Phase 6: First PROD Pipeline Run
   - Phase 7: Post-Deployment Tasks

2. **[PIPELINE_SETUP.md](PIPELINE_SETUP.md)** - Detailed Azure DevOps pipeline configuration
   - Service connection setup
   - Variable configuration
   - Pipeline creation
   - Branch policies

3. **[VARIABLES_TEMPLATE.md](VARIABLES_TEMPLATE.md)** - Understanding and customizing variables
   - Variable explanations
   - VM size recommendations
   - Region options
   - Network policy choices

## Infrastructure Files 📁

### Reusable Module
- **modules/aks/main.tf** - AKS cluster and networking resources
- **modules/aks/variables.tf** - 50+ configurable input variables
- **modules/aks/outputs.tf** - Cluster information outputs

### UAT Environment
- **uat/terraform/main.tf** - Instantiate AKS module for UAT
- **uat/terraform/variables.tf** - Variable declarations
- **uat/terraform/terraform.tfvars** - UAT-specific configuration (EDIT THIS)
- **uat/terraform/outputs.tf** - UAT outputs
- **uat/terraform/providers.tf** - Provider configuration

### PROD Environment
- **prod/terraform/main.tf** - Instantiate AKS module for PROD
- **prod/terraform/variables.tf** - Variable declarations
- **prod/terraform/terraform.tfvars** - PROD-specific configuration (EDIT THIS)
- **prod/terraform/outputs.tf** - PROD outputs
- **prod/terraform/providers.tf** - Provider configuration

### CI/CD Pipelines
- **pipelines/uat-pipeline.yaml** - Azure DevOps UAT pipeline (4 stages)
- **pipelines/prod-pipeline.yaml** - Azure DevOps PROD pipeline (5+ stages, enhanced security)

## Automation Scripts 🔧

- **setup-backend.sh** - Create Azure Storage for Terraform state
- **validate.sh** - Validate all Terraform configurations
- **init-local.sh** - Initialize Terraform locally

## Reference Files 📖

- **[FILE_INVENTORY.md](FILE_INVENTORY.md)** - Complete file listing and descriptions
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Quick commands and configurations
- **.gitignore** - Git ignore patterns (don't commit secrets!)

---

## Reading Guide by Use Case

### "I want to deploy this immediately"
1. Read: [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)
2. Follow: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)
3. Reference: [QUICK_REFERENCE.md](QUICK_REFERENCE.md)

### "I need to understand everything"
1. Read: [README.md](README.md) - Complete guide
2. Read: [FILE_INVENTORY.md](FILE_INVENTORY.md) - What's what
3. Review: Actual Terraform files

### "I want to customize for my environment"
1. Read: [VARIABLES_TEMPLATE.md](VARIABLES_TEMPLATE.md)
2. Edit: `uat/terraform/terraform.tfvars`
3. Edit: `prod/terraform/terraform.tfvars`

### "I need to set up Azure DevOps pipelines"
1. Follow: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md) - Phase 2
2. Reference: [PIPELINE_SETUP.md](PIPELINE_SETUP.md) - Detailed steps

### "I'm debugging an issue"
1. Check: [README.md](README.md) - Troubleshooting section
2. Check: [QUICK_REFERENCE.md](QUICK_REFERENCE.md) - Common issues table
3. Review: Pipeline logs in Azure DevOps

---

## File Quick Reference

| Document | Purpose | Read Time |
|----------|---------|-----------|
| IMPLEMENTATION_SUMMARY.md | Overview of what's created | 5 min |
| QUICK_REFERENCE.md | Common commands and configs | 10 min |
| DEPLOYMENT_CHECKLIST.md | Step-by-step deployment (RECOMMENDED) | 30 min |
| README.md | Complete guide | 45 min |
| PIPELINE_SETUP.md | Pipeline configuration | 20 min |
| VARIABLES_TEMPLATE.md | Variable customization | 15 min |
| FILE_INVENTORY.md | Complete file listing | 10 min |

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│           Azure DevOps Pipelines                     │
│  ┌──────────────────┐        ┌──────────────────┐   │
│  │  UAT Pipeline    │        │  PROD Pipeline   │   │
│  │  (1 approval)    │        │  (2 approvals)   │   │
│  └────────┬─────────┘        └────────┬─────────┘   │
│           │                           │             │
└───────────┼───────────────────────────┼─────────────┘
            │                           │
┌───────────▼───────────────────────────▼──────────────┐
│              Terraform Modules (modules/aks/)         │
│                                                      │
│  ┌─────────────────────────────────────────────┐    │
│  │     Reusable AKS Module                     │    │
│  │  - Resource Groups, VNets, Subnets          │    │
│  │  - AKS Cluster                              │    │
│  │  - Node Pools (default + additional)        │    │
│  │  - Managed Identities & RBAC                │    │
│  │  - Network Policies & Azure Policy          │    │
│  └─────────────────────────────────────────────┘    │
└────────────┬──────────────────┬─────────────────────┘
             │                  │
    ┌────────▼──────────┐  ┌────▼──────────────┐
    │  UAT Config       │  │  PROD Config      │
    │  Environment      │  │  Environment      │
    │  Isolation        │  │  Isolation        │
    └───────────────────┘  └───────────────────┘
             │                  │
    ┌────────▼──────────┐  ┌────▼──────────────┐
    │  Azure Storage    │  │  Azure Storage    │
    │  State (UAT)      │  │  State (PROD)     │
    │  terraform.tfstate│  │  terraform.tfstate│
    └───────────────────┘  └───────────────────┘
```

---

## Key Concepts

### Modular Approach
- One AKS module used by both environments
- Each environment has separate configuration
- Variables control behavior, not code duplication

### Complete Isolation
- Separate resource groups per environment
- Separate VNets and subnets per environment
- Separate Terraform state files
- Separate pipelines and approval processes

### Production Grade
- Security hardening built-in
- High availability for PROD
- Cost optimization strategies
- Comprehensive monitoring setup
- Multi-level approvals for PROD

### Infrastructure as Code
- Everything defined in Terraform
- Reproducible deployments
- Version controlled changes
- Audit trails via state versioning

---

## Common Tasks Quick Links

### Setup & Initialization
- [Setup backend](DEPLOYMENT_CHECKLIST.md#phase-1-backend-setup-terraform-state)
- [Configure pipelines](PIPELINE_SETUP.md#step-2-set-up-pipeline-variables)
- [Initialize locally](init-local.sh)

### Customization
- [Customize variables](VARIABLES_TEMPLATE.md)
- [Change VM sizes](QUICK_REFERENCE.md#environment-comparison)
- [Add node pools](prod/terraform/terraform.tfvars)

### Deployment
- [Deploy UAT](DEPLOYMENT_CHECKLIST.md#phase-5-first-uat-pipeline-run)
- [Deploy PROD](DEPLOYMENT_CHECKLIST.md#phase-6-first-prod-pipeline-run)
- [Validate cluster](DEPLOYMENT_CHECKLIST.md#step-79-validate-prod-cluster)

### Operations
- [Get cluster credentials](QUICK_REFERENCE.md#common-operations)
- [Scale nodes](README.md#scale-node-pool)
- [Update Kubernetes version](README.md#update-kubernetes-version)
- [Troubleshoot](README.md#troubleshooting)

---

## Support & Resources

### External Documentation
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [AKS Documentation](https://learn.microsoft.com/azure/aks/)
- [Azure DevOps Pipelines](https://learn.microsoft.com/azure/devops/pipelines/)

### Files in This Repo
- All documentation is comprehensive and self-contained
- Every configuration file is documented
- Every script has usage examples

### Contact/Escalation
See [QUICK_REFERENCE.md](QUICK_REFERENCE.md#contact--escalation) for contact matrix

---

## Checklist: Before You Start

- [ ] Terraform 1.3+ installed
- [ ] Azure CLI 2.40+ installed
- [ ] kubectl 1.25+ installed
- [ ] Azure subscription access
- [ ] Azure DevOps organization
- [ ] Git repository created
- [ ] Service connection created
- [ ] This folder structure in your repo

---

## Version & Updates

**Version**: 1.0  
**Created**: January 30, 2026  
**Terraform Required**: ≥ 1.3  
**Azure Provider**: ≥ 3.80.0  
**Status**: Production Ready ✅

---

**Next Step**: Start with [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) or [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)

Need help? Check the [Troubleshooting section](README.md#troubleshooting) in README.md

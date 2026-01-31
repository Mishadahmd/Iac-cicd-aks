# Deployment Checklist & Implementation Guide

## Pre-Deployment Checklist

### Prerequisites ✓
- [ ] Terraform 1.3+ installed locally
- [ ] Azure CLI 2.40+ installed
- [ ] kubectl 1.25+ installed
- [ ] Git configured with SSH/HTTPS
- [ ] Azure subscription with appropriate permissions
- [ ] Azure DevOps organization and project created
- [ ] Service principal or managed identity configured

### Azure Resources ✓
- [ ] Subscription created and accessible
- [ ] Subscription ID noted: ___________________
- [ ] Service connection created in Azure DevOps
- [ ] Resource groups for backend ready
- [ ] Storage account (for backend) access validated

### Repository Setup ✓
- [ ] Repository created in Azure DevOps
- [ ] Code committed to main/develop branches
- [ ] .gitignore file configured
- [ ] Branch protection policies planned

---

## Phase 1: Backend Setup (Terraform State)

### Step 1.1: Create Backend Infrastructure
- [ ] Run backend setup script: `./setup-backend.sh uat`
- [ ] Run backend setup script: `./setup-backend.sh prod`
- [ ] Note backend values:
  ```
  Resource Group: ___________________
  Storage Account: ___________________
  Container: ___________________
  ```
- [ ] Verify storage account versioning enabled
- [ ] Verify soft delete enabled (30 days)
- [ ] Test storage account access

### Step 1.2: Secure Backend Access
- [ ] Restrict storage account access to service connection IP
- [ ] Enable HTTPS only on storage account
- [ ] Disable default network access (use service endpoints)
- [ ] Enable logging for audit trail
- [ ] Document backend access permissions

### Step 1.3: Validate Backend Setup
- [ ] Run: `terraform init -backend-config=...` (without applying)
- [ ] Confirm state bucket is empty and ready
- [ ] Test backend authentication from CI/CD environment

---

## Phase 2: Azure DevOps Pipeline Setup

### Step 2.1: Configure Service Connection
- [ ] Create service connection in Azure DevOps project
- [ ] Select Service Principal (manual or automatic)
- [ ] Verify it has Contributor role on subscription
- [ ] Test connection with query
- [ ] Note connection name: ___________________

### Step 2.2: Set Pipeline Variables
- [ ] Go to Pipelines → Library → Variable Groups (optional but recommended)
- [ ] Create variable group "TerraformBackend"
  - [ ] BACKEND_RESOURCE_GROUP = rg-terraform-backend
  - [ ] BACKEND_STORAGE_ACCOUNT = <your-account>
  - [ ] BACKEND_CONTAINER = tfstate

- [ ] For UAT Pipeline:
  - [ ] AZURE_SERVICE_CONNECTION = <connection-name>
  - [ ] APPROVAL_USERS = user1@company.com;user2@company.com

- [ ] For PROD Pipeline:
  - [ ] AZURE_SERVICE_CONNECTION = <connection-name>
  - [ ] SECURITY_TEAM = security@company.com
  - [ ] PLATFORM_ENGINEERS = platform-eng@company.com

### Step 2.3: Create UAT Pipeline
- [ ] Navigate to Pipelines → New Pipeline
- [ ] Select Azure Repos Git
- [ ] Select your repository
- [ ] Select "Existing Azure Pipelines YAML file"
- [ ] Path: `pipelines/uat-pipeline.yaml`
- [ ] Click "Continue"
- [ ] Review YAML (read through, don't modify yet)
- [ ] Click "Save" (don't run yet)
- [ ] Rename pipeline to "AKS-UAT-Deploy"

### Step 2.4: Create PROD Pipeline
- [ ] Repeat steps for PROD pipeline
- [ ] Path: `pipelines/prod-pipeline.yaml`
- [ ] Rename to "AKS-PROD-Deploy"
- [ ] **IMPORTANT**: Review security scanning and approval stages

### Step 2.5: Configure Branch Policies
- [ ] Go to Repos → Branches
- [ ] Select main branch
- [ ] Click "..." → Branch policies

**For main branch (both pipelines):**
- [ ] Require pull request review: Yes (minimum 1)
- [ ] Comment requirements: Resolved comments only
- [ ] Automatic approval: Allow/disallow as per policy

---

## Phase 3: Customize Terraform Variables

### Step 3.1: Update UAT Configuration
- [ ] Edit: `uat/terraform/terraform.tfvars`
- [ ] Update resource_group_name (if different)
- [ ] Update location (if different than eastus)
- [ ] Review and confirm all values
- [ ] Save and commit with message: "chore: customize UAT terraform variables"

### Step 3.2: Update PROD Configuration
- [ ] Edit: `prod/terraform/terraform.tfvars`
- [ ] Update resource_group_name (if different)
- [ ] Update location (if different than eastus)
- [ ] **IMPORTANT**: Set api_server_authorized_ip_ranges
  ```
  api_server_authorized_ip_ranges = [
    "YOUR.CORP.IP.0/24",  # Corporate network
    "YOUR.VPN.IP.0/24"    # VPN gateway
  ]
  ```
- [ ] **IMPORTANT**: Set log_analytics_workspace_id (if monitoring enabled)
- [ ] Review node pool configurations
- [ ] Save and commit with message: "chore: customize PROD terraform variables"

### Step 3.3: Validate Customizations
- [ ] Run: `./validate.sh`
- [ ] All validations should pass
- [ ] Review any warnings
- [ ] Commit validation passing status

---

## Phase 4: Local Testing (Optional but Recommended)

### Step 4.1: Test UAT Configuration Locally
- [ ] Run: `./init-local.sh uat`
- [ ] Navigate to `uat/terraform`
- [ ] Run: `terraform plan -var-file=terraform.tfvars`
- [ ] Review plan output
- [ ] **DO NOT APPLY** - just review
- [ ] Destroy local state: `terraform destroy` (if initialized with backend)

### Step 4.2: Test PROD Configuration Locally
- [ ] Run: `./init-local.sh prod`
- [ ] Navigate to `prod/terraform`
- [ ] Run: `terraform plan -var-file=terraform.tfvars`
- [ ] Review plan output
- [ ] Note any differences from UAT
- [ ] **DO NOT APPLY** - just review

### Step 4.3: Review Plans
- [ ] Carefully review resource names
- [ ] Check subnet/CIDR configurations
- [ ] Verify node pool settings
- [ ] Confirm tag values
- [ ] Document any questions

---

## Phase 5: First UAT Pipeline Run

### Step 5.1: Create Feature Branch
- [ ] Create branch: `git checkout -b feature/initial-aks-uat`
- [ ] Make minimal change (e.g., add comment in tfvars)
- [ ] Push branch: `git push origin feature/initial-aks-uat`

### Step 5.2: Create Pull Request
- [ ] Go to Azure Repos → Pull requests
- [ ] Click "New pull request"
- [ ] Source: feature/initial-aks-uat
- [ ] Target: develop (or main, per your branching strategy)
- [ ] Create PR

### Step 5.3: Monitor PR Build
- [ ] Wait for build to complete
- [ ] Review "Checks" section
- [ ] Verify Terraform validation passed
- [ ] Check formatting report
- [ ] Review posted comments

### Step 5.4: Approve and Merge
- [ ] Get code review from colleague
- [ ] Click "Approve" after review
- [ ] Click "Complete" to merge
- [ ] Choose "Squash commit" option
- [ ] Enable "Delete feature branch after merge"

### Step 5.5: Monitor UAT Pipeline Execution
- [ ] Go to Pipelines → AKS-UAT-Deploy
- [ ] Select the run triggered by main merge
- [ ] Monitor each stage:
  - [ ] TerraformPlan - should complete
  - [ ] ApprovalStage - wait for approval notification
  - [ ] TerraformApply - monitor progress
  - [ ] PostDeploymentValidation - verify cluster health

### Step 5.6: Approve Deployment
- [ ] Check email for approval notification
- [ ] Go to pipeline run
- [ ] Click "Review" button
- [ ] Review plan details in artifacts
- [ ] Click "Approve" (add comment if needed)
- [ ] Monitor TerraformApply stage

### Step 5.7: Validate UAT Cluster
- [ ] After ApplyStage completes, check PostDeploymentValidation
- [ ] Verify all checks pass:
  - [ ] `kubectl cluster-info` succeeds
  - [ ] `kubectl get nodes` shows 3 nodes
  - [ ] All pods are running
- [ ] Get kubeconfig: 
  ```bash
  az aks get-credentials \
    --resource-group rg-aks-uat \
    --name aks-uat-cluster
  ```
- [ ] Test cluster access: `kubectl version`
- [ ] Document cluster details for team

---

## Phase 6: First PROD Pipeline Run (After UAT Success)

### Step 6.1: Prepare Changes for PROD
- [ ] Create branch: `git checkout -b feature/initial-aks-prod`
- [ ] Make minimal change to prod configuration
- [ ] Push branch: `git push origin feature/initial-aks-prod`

### Step 6.2: Create PR with Enhanced Reviews
- [ ] Create PR: feature/initial-aks-prod → main
- [ ] **IMPORTANT**: Assign 2 code reviewers
- [ ] Add description of expected changes
- [ ] Note any differences from UAT
- [ ] Request review from platform engineering

### Step 6.3: Obtain Code Reviews
- [ ] Wait for 2 reviewers to approve (per branch policy)
- [ ] Address any comments or concerns
- [ ] Document approval from security team

### Step 6.4: Merge to Main
- [ ] After 2 approvals, complete PR
- [ ] Delete feature branch

### Step 6.5: Monitor PROD Pipeline Stages
The PROD pipeline has more stages:
- [ ] TerraformPlan - validation and planning
- [ ] SecurityScan - TFSec security scanning
- [ ] SecurityApproval - security team approval stage
  - [ ] Monitor email notification
  - [ ] Security team reviews plan in artifacts
  - [ ] Security team approves/rejects
- [ ] PlatformApproval - platform engineering approval stage
  - [ ] Monitor email notification
  - [ ] Platform team reviews plan
  - [ ] Platform team approves/rejects
- [ ] TerraformApply - deployment stage
- [ ] PostDeploymentValidation - health checks

### Step 6.6: Handle Approvals
- [ ] Notify security team of pending approval
- [ ] Provide access to plan artifacts
- [ ] Answer questions about security aspects
- [ ] Once approved, notify platform team
- [ ] Coordinate timing with operations

### Step 6.7: Final Deployment Approval
- [ ] Platform team reviews plan
- [ ] Reviews security scan results
- [ ] Approves deployment
- [ ] TerraformApply automatically starts

### Step 6.8: Monitor PROD Cluster Creation
- [ ] Watch TerraformApply stage
- [ ] Monitor resource creation progress
- [ ] Review any warnings or errors
- [ ] Wait for completion (15-30 minutes typical)

### Step 6.9: Validate PROD Cluster
- [ ] Get kubeconfig:
  ```bash
  az aks get-credentials \
    --resource-group rg-aks-prod \
    --name aks-prod-cluster
  ```
- [ ] Verify cluster specifications:
  - [ ] `kubectl cluster-info`
  - [ ] `kubectl get nodes` (should show 5+ nodes)
  - [ ] `kubectl get namespaces`
  - [ ] `kubectl top nodes`
- [ ] Check node distribution across AZs
- [ ] Verify pod networking
- [ ] Test cluster connectivity

---

## Post-Deployment Tasks

### Step 7.1: Documentation
- [ ] Document cluster endpoints:
  - [ ] UAT API Server: ___________________
  - [ ] PROD API Server: ___________________
- [ ] Document kubeconfig locations
- [ ] Update team wiki/documentation
- [ ] Create runbook for common operations

### Step 7.2: Access Management
- [ ] Create Azure AD groups for cluster access:
  - [ ] aks-uat-developers
  - [ ] aks-uat-admins
  - [ ] aks-prod-developers
  - [ ] aks-prod-admins
- [ ] Configure RBAC roles for groups
- [ ] Distribute access credentials
- [ ] Test access from user accounts

### Step 7.3: Monitoring Setup (Optional)
- [ ] Create Log Analytics workspace
- [ ] Configure container insights
- [ ] Set up alerts for:
  - [ ] Node CPU > 80%
  - [ ] Node memory > 80%
  - [ ] Pod evictions
  - [ ] API server latency
- [ ] Configure dashboards

### Step 7.4: Backup & Disaster Recovery
- [ ] Verify state file versioning is enabled
- [ ] Document backup retention (30 days)
- [ ] Plan disaster recovery procedures
- [ ] Document restore procedures
- [ ] Test backup/restore (optional)

### Step 7.5: Security Hardening (PROD)
- [ ] Review API server IP restrictions
- [ ] Enable Azure Policy (if not enabled)
- [ ] Configure network policies
- [ ] Set up pod security policies (if applicable)
- [ ] Configure RBAC roles for applications
- [ ] Enable Azure Security Center

### Step 7.6: Cost Optimization
- [ ] Review resource costs in Azure portal
- [ ] Verify auto-scaling is working
- [ ] Monitor node utilization
- [ ] Review spot instance usage (PROD)
- [ ] Plan cost optimization strategies

---

## Operational Procedures

### Regular Maintenance
- [ ] Weekly: Check cluster health
- [ ] Monthly: Review costs and resource usage
- [ ] Quarterly: Update Terraform and Azure provider
- [ ] Annually: Review security policies and configurations

### Monitoring & Alerts
- [ ] Set up email alerts for pipeline failures
- [ ] Configure Azure Monitor for cluster metrics
- [ ] Enable audit logging
- [ ] Review logs regularly

### Scaling Operations
- [ ] Document procedures for node scaling
- [ ] Document procedures for adding node pools
- [ ] Plan Kubernetes version upgrades
- [ ] Test scaling in UAT before PROD

---

## Troubleshooting Guide

### Issue: Pipeline Fails at Terraform Init
**Symptoms:** "Error: Failed to get Azure credentials"

**Resolution:**
- [ ] Verify service connection has Contributor role
- [ ] Check if service principal credentials are valid
- [ ] Verify storage account firewall rules
- [ ] Check if storage account exists and is accessible

### Issue: Terraform Plan Shows Many Unexpected Changes
**Symptoms:** Resources marked for deletion/recreation

**Resolution:**
- [ ] Verify terraform.tfvars matches intended configuration
- [ ] Check if state file is from different environment
- [ ] Run `terraform refresh` to update state
- [ ] Compare with previous successful plan

### Issue: AKS Cluster Not Accessible After Deployment
**Symptoms:** `kubectl` commands fail

**Resolution:**
- [ ] Verify kubeconfig is current: `az aks get-credentials --overwrite-existing`
- [ ] Check API server IPs restriction (PROD only)
- [ ] Verify network connectivity to API server
- [ ] Check Azure AD authentication (PROD)

### Issue: Nodes Not Reaching Ready State
**Symptoms:** `kubectl get nodes` shows NotReady

**Resolution:**
- [ ] Check node resource group for any failures
- [ ] Verify VM extensions installed successfully
- [ ] Review node logs: `kubectl describe node <name>`
- [ ] Check storage account access for kubelet

---

## Success Criteria

### UAT Deployment Success
- [ ] Pipeline completes without errors
- [ ] AKS cluster is accessible
- [ ] 3+ nodes are in Ready state
- [ ] System pods (core-dns, kube-proxy, etc.) are running
- [ ] DNS resolution works
- [ ] External connectivity works

### PROD Deployment Success
- [ ] All security reviews approved
- [ ] Pipeline completes successfully
- [ ] 5+ nodes across multiple AZs
- [ ] All node pools initialized
- [ ] High availability verified
- [ ] Monitoring and alerts configured
- [ ] Backup/restore tested

---

## Sign-Off

- [ ] Infrastructure Lead Approval: _________________ Date: _____
- [ ] Security Lead Approval: _________________ Date: _____
- [ ] Operations Lead Approval: _________________ Date: _____

---

**Document Version:** 1.0  
**Last Updated:** January 30, 2026  
**Next Review Date:** March 30, 2026

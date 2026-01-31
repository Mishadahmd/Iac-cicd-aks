# Azure DevOps Pipeline Setup Guide

## Prerequisites

Before setting up the pipelines, ensure you have:

1. **Azure DevOps Project** - Created and configured
2. **Azure Service Connection** - Set up for your Azure subscription
3. **Terraform Backend** - Storage account created (see backend setup)
4. **Repository** - Code pushed to Azure Repos

## Step 1: Create Service Connection

1. Go to Project Settings → Service Connections
2. Click "New service connection"
3. Choose "Azure Resource Manager"
4. Select "Service principal (automatic)" or "Service principal (manual)"
5. Name it (e.g., "terraform-connection")
6. Grant subscription access
7. Save

## Step 2: Set Up Pipeline Variables

### For Both Pipelines

1. Go to Pipelines → All pipelines
2. Select your pipeline
3. Edit → Variables
4. Add the following variables:

**Common Variables:**
```
AZURE_SERVICE_CONNECTION: terraform-connection
BACKEND_RESOURCE_GROUP: rg-terraform-backend
BACKEND_STORAGE_ACCOUNT: tfstate<timestamp>
BACKEND_CONTAINER: tfstate
```

**For UAT Pipeline only:**
```
APPROVAL_USERS: user1@company.com;user2@company.com
```

**For PROD Pipeline only:**
```
SECURITY_TEAM: security@company.com;secops@company.com
PLATFORM_ENGINEERS: platform-lead@company.com;devops@company.com
```

## Step 3: Create the Pipelines

### Create UAT Pipeline

1. Go to Pipelines → New Pipeline
2. Select "Azure Repos Git"
3. Select your repository
4. Select "Existing Azure Pipelines YAML file"
5. Choose path: `pipelines/uat-pipeline.yaml`
6. Click Continue
7. Review and Save

### Create PROD Pipeline

1. Repeat the same steps
2. Choose path: `pipelines/prod-pipeline.yaml`
3. Note: PROD pipeline requires additional approval gates

## Step 4: Configure Branch Policies

### For UAT

1. Go to Repos → Branches
2. Select `main` branch
3. Click "..." → Branch policies
4. Require pull request reviews: 1
5. Comment requirements: Resolved

### For PROD

1. Require pull request reviews: 2 (more restrictive)
2. Require successful builds
3. Dismiss pull request when new changes are pushed: Enabled
4. Build expiration: 1 day
5. Automatically include code reviewers: Enabled

## Step 5: Configure Approval Gates (PROD only)

### Security Team Gate

1. Go to Pipelines → PROD pipeline
2. Edit → Click "..." on SecurityApproval stage
3. Add pre-deployment approval
4. Approvers: Add security team members
5. Auto-reject after 30 days: Enabled

### Platform Engineering Gate

1. Add pre-deployment approval on PlatformApproval stage
2. Approvers: Add platform engineering team
3. Auto-reject after 30 days: Enabled

## Step 6: Test the Pipeline

### Test UAT Pipeline

1. Create a feature branch
2. Make a small change to `uat/terraform/terraform.tfvars`
3. Push and create pull request
4. Wait for pipeline validation
5. Merge to main/develop
6. Monitor pipeline execution

### Test PROD Pipeline

1. Ensure changes are tested in UAT first
2. Create PR to main
3. Require minimum 2 code reviews
4. Merge to main
5. PROD pipeline will start automatically
6. Security team reviews plan
7. Platform team approves deployment

## Running the Pipelines Manually

### For UAT
```bash
# Via Azure DevOps UI
1. Go to Pipelines → UAT Pipeline
2. Click "Run pipeline"
3. Select branch
4. Click Run
```

### For PROD
```bash
# Via Azure DevOps UI
1. Go to Pipelines → PROD Pipeline
2. Click "Run pipeline"
3. Select branch (should be main)
4. Click Run
5. Wait for approvals
```

## Pipeline Variables Reference

| Variable | Description | Example |
|----------|-------------|---------|
| AZURE_SERVICE_CONNECTION | Service connection name | terraform-connection |
| BACKEND_RESOURCE_GROUP | RG for Terraform state | rg-terraform-backend |
| BACKEND_STORAGE_ACCOUNT | Storage account for state | tfstate123456789 |
| BACKEND_CONTAINER | Container in storage account | tfstate |
| APPROVAL_USERS | UAT approvers | user@company.com |
| SECURITY_TEAM | PROD security approvers | sec@company.com |
| PLATFORM_ENGINEERS | PROD platform approvers | eng@company.com |

## Monitoring Pipeline Execution

### View Pipeline Logs

1. Go to Pipelines → Your Pipeline
2. Select the run
3. Click "View logs"
4. Each job shows detailed output

### Common Issues

**Issue: Backend state lock**
```
Error: Error acquiring the state lock
Solution: Check if another pipeline is running, wait or force unlock
```

**Issue: Service connection authentication failed**
```
Error: AADSTS...
Solution: Verify service principal has required permissions
```

**Issue: Terraform plan diffs between local and pipeline**
```
Solution: Ensure terraform.tfvars matches pipeline variables
```

## Security Best Practices

1. **Secrets Management**
   - Never commit credentials
   - Use Azure Key Vault for sensitive data
   - Rotate service principal keys regularly

2. **Approval Workflows**
   - Require multiple approvals for PROD
   - Keep approval lists updated
   - Log all approvals

3. **Audit Trail**
   - Enable pipeline run history
   - Archive build artifacts
   - Monitor state file access

4. **Access Control**
   - Limit pipeline editors
   - Use service principals with minimal permissions
   - Implement branch protection policies

## Troubleshooting

### Pipeline Won't Start
- Check trigger conditions in YAML
- Verify branch protection policies
- Ensure repository contains pipeline file

### Terraform Plan Shows No Changes
- Verify terraform.tfvars is committed
- Check for uncommitted changes in working directory
- Ensure backend state is current

### Approval Timeout
- Default timeout is 30 days
- Approvers should receive email notification
- Check spam folder if email not received

## Next Steps

1. Review and customize `terraform.tfvars` files
2. Set up monitoring and alerts
3. Configure backup strategy for state files
4. Document your environment-specific changes
5. Train team on pipeline operations

For more information, see [README.md](../README.md)

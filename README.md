# AWS EKS & VPC Terraform Deployment

## Project Overview

This project automates the deployment of an Amazon EKS (Elastic Kubernetes Service) cluster and its supporting VPC infrastructure on AWS using Terraform. It is designed for multi-environment deployments (dev, uat, prod) and leverages modular Terraform code for scalability, maintainability, and best practices in infrastructure-as-code.

## Project Structure

```
├── iam_policy.json                # Example IAM policy required for deployment
├── main.tf                        # Root Terraform configuration, wires modules together
├── output.tf                      # Outputs for EKS and VPC resources
├── provider.tf                    # AWS provider configuration
├── terraform.tfstate              # Terraform state file (managed automatically)
├── terraform.tfstate.backup       # Backup of the state file
├── variables.tf                   # Root-level variable definitions
├── environments/                  # Environment-specific variable files
│   ├── dev.tfvars                 # Variables for dev environment
│   ├── prod.tfvars                # Variables for prod environment
│   └── uat.tfvars                 # Variables for uat environment
├── module/                        # Custom Terraform modules
│   ├── eks/                       # EKS cluster module
│   │   ├── main.tf                # EKS resources (cluster, node groups, IAM roles)
│   │   ├── output.tf              # EKS module outputs
│   │   ├── variables.tf           # EKS module variables
│   │   └── test-eks.tftest.hcl    # EKS module tests
│   └── vpc/                       # VPC module
│       ├── main.tf                # VPC resources (VPC, subnets, gateways, routes)
│       ├── output.tf              # VPC module outputs
│       ├── variables.tf           # VPC module variables
│       └── test-vpc.tftest.hcl    # VPC module tests
├── remote-backend/                # Remote backend configuration for state storage
│   └── main.tf                    # S3 & DynamoDB backend resources
```

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) v1.0+
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- AWS account with permissions to create EKS, VPC, IAM, S3, and DynamoDB resources (see `iam_policy.json` for required actions)
- Configured AWS credentials (via `aws configure` or environment variables)

## Configuration

1. **Environment Variables:**
   - All environment-specific settings (region, cluster name, instance types, etc.) are defined in the `environments/` directory (`dev.tfvars`, `uat.tfvars`, `prod.tfvars`).
   - Edit these files to customize your deployment for each environment.

2. **IAM Policy:**
   - Ensure your AWS user/role has the permissions listed in `iam_policy.json`.
   - Attach the policy to your deployment user/role as needed.

## Deployment

1. **Initialize Terraform:**
   ```bash
   terraform init
   ```

2. **Select Environment and Apply:**
   ```bash
    # run deployment plan
    terraform plan -var-file="environments/dev.tfvars"
   
   # terraform apply
   terraform apply -var-file="environments/dev.tfvars"
   # or for uat/prod:
   terraform apply -var-file="environments/uat.tfvars"
   terraform apply -var-file="environments/prod.tfvars"
   ```
   - Review the plan and confirm to proceed.

3. **Outputs:**
   - After deployment, Terraform will display outputs such as cluster name, endpoint, VPC ID, and subnet IDs.

## Module Details

- **module/vpc/**
  - Provisions a dedicated VPC, public/private subnets, internet/NAT gateways, and route tables for EKS.
  - Outputs subnet IDs and VPC ID for use by other modules.

- **module/eks/**
  - Creates the EKS cluster, node groups, and required IAM roles/policies.
  - Configurable for cluster version, scaling, instance types, and capacity type.
  - Outputs cluster details and IAM role ARNs.

## Remote Backend

- **remote-backend/main.tf**
  - Provisions an S3 bucket for storing Terraform state and a DynamoDB table for state locking.
  - To use remote state, configure your `backend` block in your Terraform configuration to point to the created S3 bucket and DynamoDB table.

## Testing

- **.tftest.hcl files** (`test-eks.tftest.hcl`, `test-vpc.tftest.hcl`)
  - Contain automated tests for each module using [Terraform Test](https://developer.hashicorp.com/terraform/tutorials/testing/terraform-test).
  - Validate resource attributes, naming conventions, and supported values before deployment.
  - Run tests with:
    ```bash
    terraform test module/eks
    terraform test module/vpc
    ```

## Cleanup

To destroy all resources created by this project:

```bash
terraform destroy -var-file="environments/dev.tfvars"
# or for uat/prod:
terraform destroy -var-file="environments/uat.tfvars"
terraform destroy -var-file="environments/prod.tfvars"
```

---

For further customization, refer to the module variable files and adjust as needed. For troubleshooting, consult the Terraform and AWS documentation.

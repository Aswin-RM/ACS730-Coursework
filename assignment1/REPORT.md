# ACS730 Assignment 1: Multi-Environment Infrastructure Deployment

## 1. Overview

This assignment uses Terraform to deploy AWS infrastructure across development, staging, and production environments. A reusable Terraform module defines the infrastructure, while each environment maintains separate configuration and remote state.

GitHub Actions automates deployment. Staging deploys after changes are merged into main, while production requires manual reviewer approval.

## 2. Terraform Architecture

The reusable module is located at:

`assignment1/terraform/modules/web_stack/`

The module provisions:

- A VPC and public subnet.
- An internet gateway and public route table.
- A security group allowing HTTP traffic on port 80.
- An Amazon Linux 2023 EC2 instance running Nginx.
- A CloudWatch CPU utilization alarm.

Each environment uses a separate VPC CIDR:

| Environment | VPC CIDR |
|---|---|
| Dev | 10.61.0.0/16 |
| Staging | 10.62.0.0/16 |
| Prod | 10.63.0.0/16 |

Terraform state is stored in the S3 bucket `acs730-tfstate-983639779985`, in `us-east-1`. Each environment has its own state key:

- `assignment1/dev/terraform.tfstate`
- `assignment1/staging/terraform.tfstate`
- `assignment1/prod/terraform.tfstate`

The backend enables encryption and native S3 state locking.

## 3. GitHub Actions and Environment Protection

The deployment workflow is located at:

`.github/workflows/assignment1-deploy.yml`

The workflow deploys staging first. Production deployment depends on successful staging deployment.

GitHub Environments are configured as follows:

- Staging does not require manual reviewer approval.
- Prod requires at least one reviewer and restricts deployment branches to main.

The following AWS credentials are configured as environment-level secrets:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_SESSION_TOKEN`

This separates deployment credentials between environments.

## 4. AWS IAM OIDC Trust Policy

The following policy demonstrates how an IAM role can be restricted to GitHub Actions workflows running in this repository's production environment.

    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Principal": {
            "Federated": "arn:aws:iam::983639779985:oidc-provider/token.actions.githubusercontent.com"
          },
          "Action": "sts:AssumeRoleWithWebIdentity",
          "Condition": {
            "StringEquals": {
              "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
              "token.actions.githubusercontent.com:sub": "repo:Aswin-RM/ACS730-Coursework:environment:prod"
            }
          }
        }
      ]
    }

The `aud` condition ensures the identity token is intended for AWS STS. The `sub` condition restricts access to this repository's production environment. It does not use a repository-wide wildcard.

Implementation note: The current workflow uses environment-scoped AWS credentials. The policy above documents an OIDC configuration; it does not mean the current workflow is already using OIDC authentication.

## 5. AWS Systems Manager Parameter Store

The application configuration is stored in Systems Manager Parameter Store under:

`/assignment1/app/db_password`

Terraform retrieves the parameter using an `aws_ssm_parameter` data source rather than hardcoding its value in the configuration.

The module exposes only the parameter value's length as an output, not the value itself. The assignment uses a demonstration placeholder rather than a production password.

## 6. CloudWatch Monitoring

Terraform creates a CloudWatch alarm monitoring the EC2 instance's CPU utilization.

The alarm configuration includes:

- Namespace: `AWS/EC2`
- Metric: `CPUUtilization`
- Statistic: Average
- Period: 300 seconds
- Threshold: Greater than 70%
- Evaluation periods: 2

This provides basic monitoring for sustained high CPU utilization.

## ## 7. Deployment Evidence

The following evidence was collected during the assignment:

- Staging deployment screenshot showing the running Nginx web server.
- Production deployment screenshot showing the running Nginx web server.
- Successful GitHub Actions workflow runs for staging and production.
- Production reviewer approval through the GitHub Environment protection rule.
- Terraform outputs confirming the deployed VPC IDs, EC2 instance IDs, public IP addresses, and CloudWatch alarm names.
- CloudWatch alarm verification showing both CPU utilization alarms in the `OK` state.
- S3 listing confirming separate remote Terraform state files for staging and production.
- Terraform teardown evidence confirming that all eight staging resources and all eight production resources were destroyed.

Screenshots and teardown evidence are stored in `assignment1/evidence/` in the GitHub repository.

Both environments were successfully destroyed after deployment verification.

## 8. Recommendation: GitHub Actions vs AWS-Native CI/CD

I recommend GitHub Actions for this assignment because the source code and Terraform configuration are already maintained in GitHub.

Three factors support this recommendation:

1. **Source control integration:** GitHub Actions can trigger deployments from repository changes and pull requests. This keeps infrastructure code and deployment automation together.
2. **Approval controls:** GitHub Environments support required reviewers and deployment branch restrictions. This provides a manual approval step before production deployment.
3. **Configuration and maintenance:** Workflows are defined in YAML and can be reviewed and version-controlled alongside Terraform code.

AWS-native services such as CodePipeline and CodeBuild are useful for organizations that require centralized AWS pipeline management, deeper AWS service integration, and centralized governance.

For this assignment, GitHub Actions is the more practical option because it integrates directly with the existing repository and provides the required staging and production deployment controls without introducing additional pipeline services.

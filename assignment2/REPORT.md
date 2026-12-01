# ACS730 Assignment 2 - Ansible and Packer

## 1. Introduction

This assignment demonstrates automated configuration management and image-based deployment using Ansible, Packer, Terraform, AWS, and GitHub Actions.

The implementation compares two deployment approaches:

- Ansible configuration management to configure web servers after launch.
- Packer to create a preconfigured Golden AMI for faster deployment.

## 2. Environment and Architecture

The assignment was completed using AWS Academy in the `us-east-1` region.

Technologies used:

- AWS EC2 for hosting web server instances.
- Terraform for infrastructure provisioning.
- Ansible for server configuration management.
- Ansible dynamic inventory using the AWS EC2 plugin.
- AWS Systems Manager (SSM) for remote server management.
- Packer for creating a reusable Golden AMI.
- GitHub Actions for automated deployment.

The Terraform configuration provisions two `t3.micro` EC2 instances.

The instances use the `LabInstanceProfile` IAM instance profile and the following tags:

- `Project = acs730`
- `Lab = assignment2`
- `Role = web`

The security group allows inbound HTTP traffic on port 80. SSH access is not enabled.

## 3. Ansible Configuration Management

Ansible was organized using a reusable webserver role.

The role contains:

- `defaults/main.yml` for default variables.
- `handlers/main.yml` for service handlers.
- `tasks/main.yml` for configuration tasks.
- `templates/acs730-web.service.j2` for the web service template.
- `templates/index.html.j2` for website content.

Dynamic inventory discovers running EC2 instances using the `Lab=assignment2` tag. Instances are grouped using their `Role` tag.

AWS Systems Manager was selected as the Ansible connection method. This avoids requiring SSH access or inbound port 22.

### Idempotency Testing

Two Ansible runs were completed to verify idempotency.

First run:

- 8 tasks reported as OK.
- 6 changes made.
- 0 failed tasks.

Second run:

- 7 tasks reported as OK.
- 0 changes made.
- 0 failed tasks.

The second run confirms that the configuration was already applied and did not require additional changes.

## 4. Packer Golden AMI

Packer was used to create a reusable Amazon Machine Image containing the configured web server.

The build process included:

- Launching a temporary Amazon Linux 2023 instance.
- Installing and configuring web server components using Ansible.
- Adding the Assignment 2 website content.
- Creating the final AMI.
- Terminating the temporary builder instance.

The Packer build completed successfully.

Golden AMI details:

- AMI name: `acs730-assignment2-web-20261201-195509`
- AMI ID: `ami-04f01f28dbd52fd5e`
- Region: `us-east-1`
- Architecture: `x86_64`
- Root volume: 8 GB gp3
- AMI state: Available
- Snapshot ID: `snap-0ad4d4782e4784e6a`

The Golden AMI provides a reusable image with the web server configuration already installed.

## 5. GitHub Actions Automation

A GitHub Actions workflow was created for Assignment 2.

The workflow automates deployment using the Terraform and Ansible configuration.

The workflow:

- Runs when relevant Assignment 2 files are updated.
- Supports manual execution through workflow dispatch.
- Uses AWS credentials configured through GitHub secrets.
- Executes Terraform deployment steps.
- Runs Ansible configuration through AWS Systems Manager.

The workflow completed successfully. A screenshot of the successful GitHub Actions run is included in the evidence folder.

## 6. Deployment Performance Comparison

Two fresh EC2 deployment tests were performed to compare the time required for a web server to become available.

The measurement starts at the EC2 instance launch time and ends when the first successful HTTP 200 response is received.

### Ansible Deployment

- Instance ID: `i-0fb672d3c4852e487`
- Source AMI: `ami-000d209a4fc9822c4`
- Public IP: `54.90.149.103`
- Launch time: `2026-12-01 20:55:56 UTC`
- First HTTP 200: `2026-12-01 20:57:11.824 UTC`
- Launch-to-ready time: 75.82 seconds
- Ansible result: 8 OK, 6 changed, 0 unreachable, 0 failed

### Golden AMI Deployment

- Instance ID: `i-0ea4f3716aa0c8c7a`
- Golden AMI: `ami-04f01f28dbd52fd5e`
- Public IP: `54.87.9.123`
- Launch time: `2026-12-01 20:41:21 UTC`
- First HTTP 200: `2026-12-01 20:41:43.359 UTC`
- Launch-to-ready time: 22.36 seconds

### Results

| Measurement | Ansible | Golden AMI |
|---|---:|---:|
| Launch to first HTTP 200 | 75.82 seconds | 22.36 seconds |
| Configuration during deployment | Yes | Already included |
| Additional Ansible configuration after launch | Yes | No |

The Golden AMI deployment was 53.46 seconds faster in these tests, representing approximately a 70.5% reduction in launch-to-ready time.

These results are based on one recorded deployment test for each approach.

## 7. Analysis and Recommendation

Ansible provides flexibility because server configuration can be changed and applied after an instance has launched. This approach is useful when configurations need updates or when different servers require different configurations.

However, configuration tasks increase the time required before the application becomes available.

The Golden AMI approach reduces deployment time because the required software and configuration are already included in the image. New instances can start with the web server prepared, reducing post-launch configuration work.

Based on the recorded results, the Golden AMI approach is recommended when rapid and consistent web server deployment is the priority.

Ansible remains useful for configuration management, updates, and maintaining reusable infrastructure automation. Combining Ansible with Packer provides a repeatable way to build and deploy preconfigured server images.

## 8. Evidence

The `assignment2/evidence/` folder contains supporting evidence:

- `role-tree.txt` - Ansible role directory structure.
- `inventory-graph.txt` - Ansible dynamic inventory groups.
- `template-rendered.txt` - Rendered configuration template.
- `idempotency-run1.txt` - First Ansible execution.
- `idempotency-run2.txt` - Second Ansible execution.
- `packer-build.txt` - Packer build output.
- `packer-manifest.json` - Packer build manifest.
- `ami-describe.json` - Golden AMI details.
- `golden-ami.png` - Golden AMI screenshot.
- `golden-ami-timing.txt` - Golden AMI deployment timing.
- `ansible-deployment-timing.txt` - Fresh Ansible deployment timing.
- `ansible-http-check.txt` - HTTP availability checks.
- `assignment2-github-actions-success.png` - Successful GitHub Actions run.
- `pipeline-run.png` - Pipeline screenshot.

## 9. Conclusion

The assignment successfully demonstrated infrastructure provisioning, Ansible configuration management, idempotency testing, Packer image creation, and GitHub Actions automation.

Both deployment methods successfully produced working web servers. The recorded performance comparison showed that the Golden AMI approach reached its first successful HTTP response faster than the fresh Ansible configuration approach.

The results demonstrate the value of preconfigured machine images for faster and more consistent deployments, while Ansible remains an important tool for configuration automation and maintenance.

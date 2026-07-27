# Terraform AWS VPC Infrastructure with Jenkins CI/CD

## Project Overview

This project demonstrates how to create AWS infrastructure using **Terraform** and automate the Terraform workflow using **Jenkins**.

The Terraform configuration creates:

* AWS VPC
* Public Subnet
* Private Subnet
* Internet Gateway
* NAT Gateway
* Elastic IP for NAT Gateway
* Public Route Table
* Private Route Table
* Security Group
* EC2 Instance

Jenkins is used to automate:

* Terraform initialization
* Terraform formatting check
* Terraform validation
* Terraform plan
* Terraform apply
* Terraform destroy

---

## Architecture

```text
                         Internet
                            |
                            |
                    Internet Gateway
                            |
                     Public Subnet
                     10.0.1.0/24
                     us-east-1a
                            |
              +-------------+-------------+
              |                           |
         EC2 Instance                NAT Gateway
              |                           |
        Security Group                    |
              |                           |
              +-------------+-------------+
                            |
                     Private Subnet
                     10.0.2.0/24
                     us-east-1a
```

### Traffic Flow

#### Public Subnet

```text
EC2
 |
Public IP
 |
Internet Gateway
 |
Internet
```

#### Private Subnet

```text
Private Resources
       |
       v
NAT Gateway
       |
       v
Internet Gateway
       |
       v
Internet
```

The NAT Gateway allows resources in the private subnet to access the internet for outbound communication without assigning them public IP addresses.

---

## Project Structure

```text
terraform-aws-vpc/
│
├── main.tf
├── provider.tf
├── variables.tf
├── output.tf
├── Jenkinsfile
├── .gitignore
└── README.md
```

### File Description

| File           | Purpose                                                                  |
| -------------- | ------------------------------------------------------------------------ |
| `main.tf`      | Creates AWS VPC, subnets, gateways, route tables, security group and EC2 |
| `provider.tf`  | Configures the AWS provider and region                                   |
| `variables.tf` | Defines Terraform input variables                                        |
| `output.tf`    | Displays important infrastructure information                            |
| `Jenkinsfile`  | Defines the Jenkins CI/CD pipeline                                       |
| `.gitignore`   | Prevents Terraform state and temporary files from being committed        |
| `README.md`    | Project documentation                                                    |

---

## AWS Resources

### 1. VPC

CIDR:

```text
10.0.0.0/16
```

### 2. Public Subnet

CIDR:

```text
10.0.1.0/24
```

Availability Zone:

```text
us-east-1a
```

The public subnet has:

```text
map_public_ip_on_launch = true
```

so EC2 instances launched in this subnet can receive public IP addresses.

### 3. Private Subnet

CIDR:

```text
10.0.2.0/24
```

Availability Zone:

```text
us-east-1a
```

The private subnet does not directly route internet traffic through the Internet Gateway.

### 4. Internet Gateway

The Internet Gateway provides internet connectivity for the public subnet.

### 5. NAT Gateway

The NAT Gateway is deployed inside the public subnet.

It provides outbound internet connectivity for resources in the private subnet.

### 6. Elastic IP

An Elastic IP is attached to the NAT Gateway.

### 7. Route Tables

#### Public Route Table

```text
0.0.0.0/0 → Internet Gateway
```

#### Private Route Table

```text
0.0.0.0/0 → NAT Gateway
```

### 8. Security Group

A dedicated security group is created for the EC2 instance.

SSH access:

```text
Port: 22
Protocol: TCP
Source: 0.0.0.0/0
```

> For production environments, SSH access should be restricted to a trusted IP address instead of allowing access from anywhere.

### 9. EC2 Instance

The EC2 instance is deployed into the public subnet.

The AMI, instance type, and key pair are configured through Terraform variables.

---

## Terraform Variables

The project currently uses these variables:

| Variable              | Default                 |
| --------------------- | ----------------------- |
| `vpc_cidr`            | `10.0.0.0/16`           |
| `public_subnet_cidr`  | `10.0.1.0/24`           |
| `private_subnet_cidr` | `10.0.2.0/24`           |
| `ami_id`              | `ami-0b6d9d3d33ba97d99` |
| `instance_type`       | `t3.micro`              |
| `availability_zone`   | `us-east-1a`            |
| `key_name`            | `k8s`                   |

The AWS provider is configured for:

```text
us-east-1
```

Make sure the AMI and key pair exist in the selected AWS region.

---

## Terraform Outputs

After deployment, Terraform provides:

```text
ec2_public_ip
ec2_instance_id
vpc_id
public_subnet_id
private_subnet_id
nat_eip
```

These outputs make it easy to retrieve important resource information.

---

## Prerequisites

Before running the project, install/configure:

* AWS Account
* AWS CLI
* Terraform
* Git
* Jenkins
* GitHub repository
* AWS permissions for Terraform
* AWS EC2 key pair

Verify Terraform:

```bash
terraform version
```

Verify AWS CLI:

```bash
aws --version
```

Verify AWS authentication:

```bash
aws sts get-caller-identity
```

---

## Run Terraform Locally

Go to the project directory:

```bash
cd terraform-aws-vpc
```

### Step 1: Format

```bash
terraform fmt
```

### Step 2: Initialize

```bash
terraform init
```

### Step 3: Validate

```bash
terraform validate
```

Expected result:

```text
Success! The configuration is valid.
```

### Step 4: Plan

```bash
terraform plan
```

This shows what Terraform will create without creating the resources.

### Step 5: Apply

```bash
terraform apply
```

Type:

```text
yes
```

to create the infrastructure.

### Step 6: View Outputs

```bash
terraform output
```

### Step 7: Destroy

When the infrastructure is no longer required:

```bash
terraform destroy
```

Type:

```text
yes
```

to remove the resources.

---

# Jenkins CI/CD Pipeline

The project includes a `Jenkinsfile` to automate Terraform operations.

## Pipeline Flow

```text
GitHub
   |
   v
Jenkins
   |
   v
Checkout
   |
   v
Terraform Init
   |
   v
Terraform Format Check
   |
   v
Terraform Validate
   |
   v
Terraform Plan
   |
   +-------------------+
   |                   |
   v                   v
 APPLY               DESTROY
   |                   |
Approval             Approval
   |                   |
   v                   v
Terraform Apply     Terraform Destroy
```

---

## Jenkins Configuration

Create a Jenkins Pipeline job.

Select:

```text
Pipeline
```

Under **Definition**, select:

```text
Pipeline script from SCM
```

Select:

```text
SCM: Git
```

Enter your GitHub repository URL.

Set the branch:

```text
*/main
```

Set the Jenkinsfile path:

```text
Jenkinsfile
```

Jenkins will automatically retrieve the repository and execute the pipeline.

---

## Jenkins Parameters

The pipeline provides an `ACTION` parameter.

Available options:

```text
PLAN
APPLY
DESTROY
```

### PLAN

Runs:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

No infrastructure is created or destroyed.

### APPLY

Runs Terraform plan and then asks for manual approval before:

```bash
terraform apply -auto-approve
```

### DESTROY

Asks for manual approval before:

```bash
terraform destroy -auto-approve
```

This helps prevent accidental destruction of infrastructure.

---

## GitHub Repository

The following files should be stored in GitHub:

```text
Jenkinsfile
main.tf
provider.tf
variables.tf
output.tf
.gitignore
README.md
```

Terraform state files should **not** be committed to GitHub.

The `.gitignore` contains:

```gitignore
.terraform/
*.tfstate
*.tfstate.*
crash.log
crash.*.log
*.tfvars
```

This prevents Terraform state, downloaded providers, crash logs, and variable files from being tracked.

---

## Important Security Notes

Do not commit the following to GitHub:

```text
AWS Access Keys
AWS Secret Keys
SSH Private Keys
terraform.tfstate
terraform.tfvars
Passwords
API Tokens
Other Secrets
```

AWS credentials should be configured securely in Jenkins using Jenkins credentials or an appropriate IAM role.

For production environments, SSH access should also be restricted instead of using:

```text
0.0.0.0/0
```

---

## Terraform State

This project currently uses Terraform state to track the infrastructure.

For a production CI/CD environment, Terraform state should preferably be stored remotely using an **Amazon S3 backend** with state locking.

Example architecture:

```text
Jenkins
   |
   v
Terraform
   |
   v
Amazon S3
   |
   └── Terraform State
```

A remote backend allows multiple Terraform executions to use the same centralized state instead of depending on the Jenkins workspace.

---

## Technologies Used

* AWS
* Terraform
* Jenkins
* Git
* GitHub
* Linux

---

## Learning Objectives

This project demonstrates practical knowledge of:

* Terraform resource creation
* Terraform variables
* Terraform outputs
* AWS VPC networking
* Public and private subnets
* Internet Gateway
* NAT Gateway
* Route Tables
* Security Groups
* EC2 deployment
* Terraform validation and planning
* Terraform CI/CD with Jenkins
* Git and GitHub integration
* Jenkins pipeline parameters
* Manual approval before infrastructure changes
* Infrastructure destruction using Terraform

---

## Author

**Lokesh**

Terraform AWS VPC Infrastructure with Jenkins CI/CD


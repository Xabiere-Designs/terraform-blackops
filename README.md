# Intro
We appreciate the time you spent talking to us! Our platform engineering team is excited to continue the conversation with you. As a part of that conversation, we ask that you complete two straight forward coding samples for us first. The samples should take no longer than 1-2 hours total and will be reviewed by our engineering team promptly.

The challenge will be split into two code samples. One will be cloud infrastructure focused and one will be application (and Kubernetes) focused. There are two folders in this repository which correspond to the two samples (infrastructure and application)

For the cloud infrastructure code sample, we ask that you use Terraform to meet the requirements. While there are many tools that can manage cloud infrastructure, our organization has standardized on Terraform and your familiarity with it is an expectation of this role.

For the application code sample, you may utilize any deployment method you wish. Our main goal is to see how you deploy a production ready application into a Kubernetes cluster.

# Prerequisites

We will assume you are using a Mac or Linux workstation, but there are some Windows instructions below.

Before starting this challenge, ensure you have the following tools installed:

## Required Tools

- **Docker Desktop** (v20.10 or later)
  - [Download for Mac/Windows](https://www.docker.com/products/docker-desktop/)
  - Ensure Docker daemon is running before starting

- **Terraform** (v1.7.5 or later)
  - [Download from HashiCorp](https://www.terraform.io/downloads)
  - Minimum version 1.7.5 required (any Terraform 1.x version works)

- **Make** (for Mac/Linux users)
  - Pre-installed on Mac/Linux
  - Windows users: see [Windows Setup](#windows-setup) below

## Verify Installation

```bash
docker --version          # Should be 20.10+
terraform --version       # Should be 1.7.5 or later (1.x)
make --version           # For Mac/Linux users
```

# Quick Start

## 1. Start LocalStack

LocalStack provides a local AWS environment for development and testing.

```bash
# Start LocalStack container
make up

# Verify it's running
make status
```

## 2. Deploy Infrastructure with Terraform

```bash
cd infrastructure

# Initialize Terraform (first time only)
terraform init

# Preview changes
terraform plan

# Deploy infrastructure
terraform apply

# When done, clean up
terraform destroy
```

## 3. Stop LocalStack

```bash
# From project root
make down

# Or for complete cleanup (removes volumes)
make clean
```

## Available Make Commands

- `make up` - Start LocalStack with health check
- `make down` - Stop LocalStack
- `make status` - Check if LocalStack is running
- `make logs` - Follow LocalStack logs
- `make clean` - Stop and remove volumes (fresh start)

## Using AWS CLI with LocalStack

To interact with LocalStack using the AWS CLI, use the `--endpoint-url` flag and provide test credentials:

```bash
# Set credentials (required for LocalStack)
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test

# Example: List S3 buckets
aws --endpoint-url=http://localhost:4566 s3 ls --region us-east-1
```

**Note**: All AWS CLI commands require `--endpoint-url=http://localhost:4566` to point to LocalStack instead of real AWS.

# Windows Setup

Windows users have several options to complete this challenge:

## Option 1: WSL2 (Recommended)

Use Windows Subsystem for Linux for the best experience:

1. Install WSL2 with Ubuntu:
   ```powershell
   wsl --install
   ```

2. Install Docker Desktop and enable WSL2 integration
3. Open Ubuntu terminal and follow the [Quick Start](#quick-start) above
4. All commands work as documented

## Option 2: Git Bash

Git Bash includes Unix tools like `make`, `curl`, and `sleep`:

1. Install [Git for Windows](https://git-scm.com/download/win)
2. Open Git Bash terminal
3. Follow the [Quick Start](#quick-start) above

## Option 3: Direct Docker Compose

Skip the Makefile and use Docker Compose directly:

```powershell
# Start LocalStack
docker-compose -f localstack/docker-compose.yml up -d

# Stop LocalStack
docker-compose -f localstack/docker-compose.yml down

# Terraform commands work the same
cd infrastructure
terraform init
terraform apply
```

**Note**: If using PowerShell/CMD, ensure Docker Desktop is running before executing commands.


# Challenge

## The gist of the prompts
Submitted solutions must reflect how you would write production level code. The requirements are simple on purpose, but the code should reflect good, well modeled, reasonable engineering principles.

Submissions should not aim to accomplish the requests in the fewest lines of code, nor should submissions have needless complexity. Submissions should be well reasoned and all of the code should provide clear value.

Please add a small amount of input to the "Reasoning and Design" section at the bottom of this file. You do not need to include much, but listing the general thought process behind your code, as well as any assumptions made, would be helpful for reviewers reading the code.

When complete, push your solution up to github (pushing to `main` is fine). We will revoke access to this repository once the prompt has been completed.

## The prompts
### Cloud Infrastructure

We are deploying an application to Kubernetes (for simplicity, this application will only have one environment "production"). That application will need to read and write files as part of its workflow. We need to create supporting infrastructure for this application.

* When creating resources, unless otherwise stated, use defaults.
* Any Terraform code should successfully `init` and `apply` with LocalStack.
* There should be some level of testing provided for the Terraform code. Write a small shell script (or something comparable) in the `infrastructure` folder to invoke your preferred testing.

#### Mock EKS Cluster Details

For the purpose of this exercise, assume the following EKS cluster configuration:
- **Cluster name**: candidate-challenge-cluster
- **AWS Account ID**: 123456789012
- **AWS Region**: us-east-1
- **OIDC Provider URL**: oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE1234567890ABCDEF
- **OIDC Provider ARN**: arn:aws:iam::123456789012:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE1234567890ABCDEF

#### S3 Buckets

We need three S3 buckets:
- name: candidate-challenge-input
  - File creation date based lifecycle policy to move files older than 30 days to S3 Standard-IA class and files older than 90 days to S3 One Zone-IA.
- name: candidate-challenge-output
  - File creation date based lifecycle policy using Intelligent-Tiering.
- name: candidate-challenge-manual-review
  - Make sure versioning is enabled.

#### IAM Role for EKS IRSA

We need an IAM role that will be used by the application running in EKS:
- name: candidate-challenge-app-role
- **Service account name**: candidate-challenge-app
- **Namespace**: candidate-challenge
- The role should:
  - Have a trust policy configured for OIDC federation that allows the specific service account to assume it
  - Use proper condition keys to scope the trust to the exact namespace and service account
  - Have permissions to read and write files in the three S3 buckets above
  - Follow IAM best practices (least-privilege principles)
- **Outputs**: Include the IAM role ARN as a Terraform output (this would be needed for the Kubernetes service account annotation)

### Application

Deploy the web application to a local Kubernetes cluster in a production-ready manner.

#### Requirements
- Deploy to a local Kubernetes cluster (Kind, Minikube, or similar) using production-level best practices in the `candidate-challenge` namespace
- Use the public `nginx:alpine` image or an equivalent one (no custom image building needed)
- The `index.html` file is provided in `/application`
- Mount the HTML content using a Kubernetes ConfigMap to `/usr/share/nginx/html`
- Serve content on port 80
- Configure the deployment of the app to be production ready.
- There should be some level of testing provided for the deployment code. Write a small shell script in the `application` folder to invoke your preferred testing.

#### Deployment Method
We're evaluating structure, organization, and production readiness, not which tool you choose.

#### Verification
Include instructions showing:
- How to deploy the application
- How to access and verify the application is running

## Reasoning and Design
Reasoning & Design
Infrastructure Design
I chose to provision the S3 buckets and IAM role using Terraform to ensure declarative and repeatable infrastructure. Since this environment runs on LocalStack and not a real AWS account, I configured provider endpoint overrides and disabled account ID validation to avoid breaking initialization.
Key decisions:
•	Used skip_requesting_account_id due to LocalStack’s mocked identity behavior
•	Removed hardcoded credentials to reflect production best practices
•	Structured buckets with lifecycle policies to simulate cost-aware storage patterns
•	Used IRSA-style trust boundaries to enforce least privilege
________________________________________
Kubernetes Application Design
For the application layer, I deployed nginx into a dedicated namespace with two replicas and production-grade health checks. My focus was ensuring the deployment could tolerate rolling updates without traffic disruption.
Design considerations:
•	Separate readiness and liveness probes with tuned delays
•	Strict security context (non-root, no privilege escalation, read-only filesystem)
•	ConfigMap-mounted HTML to meet challenge requirements
•	Resource requests and limits to reflect real cluster behavior
________________________________________
Verification
Infrastructure can be deployed by starting LocalStack and applying the Terraform configuration.
•	From the project root: LocalStack
o	make up
•	From the /infrastructure: Terraform
o	cd infrastructure
o	terraform init
o	terraform plan -out=tfplan
o	terraform apply tfplan
•	To verify buckets were created:
o	export AWS_ACCESS_KEY_ID=test
o	export AWS_SECRET_ACCESS_KEY=test
o	aws --endpoint-url=http://localhost:4566 s3 ls --region us-east-1
•	To destroy infrastructure when finished: 
o	terraform destroy
o	cd ..
o	make down
The application can be deployed by applying the Kubernetes manifests to the candidate-challenge namespace.
•	Deployment steps:
o	kubectl create namespace candidate-challenge
o	kubectl -n candidate-challenge create configmap candidate-challenge-html --from-file=index.html=application/index.html
o	kubectl apply -f application/
o	kubectl -n candidate-challenge rollout status deploy/candidate-challenge-nginx
•	To verify the application is running:
o	kubectl -n candidate-challenge port-forward svc/candidate-challenge-nginx 8080:80
o	In another terminal: curl -i http://localhost:8080/
•	A 200 OK response confirms the deployment is healthy and accessible.



# Terraform AWS Infrastructure Automation

A modular Infrastructure as Code (IaC) project that provisions and
manages AWS infrastructure using **Terraform**, with **GitHub Actions**
for automated validation and planning, and **AWS OIDC federation** for
secure workflow authentication.

## Overview

This project demonstrates how cloud infrastructure can be defined in
code, reviewed before changes are applied, and managed through an
automated GitHub workflow instead of creating every resource manually in
the AWS Management Console.

The infrastructure is deployed in the AWS Mumbai region (`ap-south-1`).

## Architecture

``` text
Developer
   |
   | Pushes Terraform changes
   v
GitHub Repository
   |
   v
GitHub Actions
   |
   +---- Terraform CI
   |       - Formatting
   |       - Initialization
   |       - Validation
   |
   +---- Terraform Plan
   |       - Reviews proposed infrastructure changes
   |
   +---- OIDC Authentication
   |       - Requests an identity token from GitHub
   |       - Assumes an AWS IAM role
   |       - Receives temporary AWS credentials
   |
   v
Terraform
   |
   +---- AWS VPC and networking
   |       - VPC
   |       - Public subnet
   |       - Internet Gateway
   |       - Route table
   |       - Security Group
   |
   +---- Compute
   |       - EC2 instance (t3.micro)
   |       - 8 GiB gp3 EBS root volume
   |
   +---- Storage
           - Project S3 bucket
           - S3 remote Terraform state backend
```

## AWS Resources

  -----------------------------------------------------------------------
  Resource                            Purpose
  ----------------------------------- -----------------------------------
  Amazon VPC                          Provides an isolated virtual
                                      network

  Public subnet                       Hosts the EC2 instance

  Internet Gateway                    Enables internet connectivity when
                                      routes and security rules permit

  Route table                         Directs VPC and internet-bound
                                      traffic

  Security Group                      Controls instance network access;
                                      SSH is restricted to a specified
                                      public IP

  Amazon EC2                          Provides the virtual server
                                      (`t3.micro`)

  Amazon EBS                          Provides the EC2 root storage (8
                                      GiB gp3)

  Amazon S3                           Stores project objects

  Amazon S3 remote backend            Stores Terraform state centrally
  -----------------------------------------------------------------------

## Key Features

### 1. Infrastructure as Code with Terraform

-   Defines AWS infrastructure through version-controlled configuration.
-   Uses reusable Terraform modules for VPC and EC2 resources.
-   Uses variables and outputs to make configuration easier to maintain
    and inspect.
-   Uses Terraform planning to review proposed infrastructure changes.

### 2. Modular Terraform Structure

The configuration separates infrastructure into reusable components,
including: - **VPC module:** networking resources. - **EC2 module:**
compute instance configuration.

This structure makes the code easier to organize, maintain, and reuse.

### 3. Remote Terraform State on Amazon S3

The project uses an S3 backend for shared Terraform state management.

The backend is configured with: - Server-side encryption. - S3 bucket
versioning. - Native S3 state locking (`use_lockfile`).

Remote state helps authorized users and CI workflows work with the same
infrastructure state. State locking helps prevent concurrent Terraform
operations from conflicting.

> Terraform state can contain sensitive infrastructure information. Keep
> the state bucket private and restrict access to authorized identities.

### 4. GitHub Actions CI/CD

GitHub Actions workflows automate Terraform checks and AWS workflow
operations.

  -----------------------------------------------------------------------
  Workflow                            Purpose
  ----------------------------------- -----------------------------------
  `terraform-ci.yml`                  Runs Terraform quality checks

  `aws-oidc-test.yml`                 Tests GitHub-to-AWS OIDC
                                      authentication

  `terraform-plan.yml`                Runs Terraform planning

  `terraform-deploy.yml`              Handles the protected deployment
                                      workflow

  `aws-deploy-auth-test.yml`          Tests authentication using the
                                      deployment IAM role
  -----------------------------------------------------------------------

The repository also uses a protected GitHub environment named
`production` with approval and branch restrictions configured for the
protected deployment process.

### 5. Secure AWS Authentication with OIDC

GitHub Actions authenticates to AWS using OpenID Connect (OIDC), rather
than relying on long-lived AWS access keys stored in GitHub.

At a high level: 1. A GitHub Actions workflow requests an OIDC token. 2.
AWS Security Token Service (STS) validates the token against the
configured identity provider and IAM role trust policy. 3. AWS issues
temporary credentials when the trust conditions are satisfied. 4. The
workflow uses those credentials for the AWS actions allowed by the
assumed role.

The trust configuration is restricted to the intended GitHub repository
and the `main` branch.

### 6. IAM Role Separation

Separate IAM roles are configured for Terraform planning and deployment
operations. This supports more controlled permissions and follows the
principle of least privilege.

## Technology Stack

-   **Cloud:** Amazon Web Services (AWS)
-   **Infrastructure as Code:** Terraform
-   **Compute:** Amazon EC2
-   **Networking:** Amazon VPC, Subnets, Internet Gateway, Route Tables,
    Security Groups
-   **Storage:** Amazon S3, Amazon EBS
-   **Identity and access:** AWS IAM, AWS STS, OpenID Connect (OIDC)
-   **CI/CD:** GitHub Actions
-   **Version control:** Git and GitHub

## Repository Structure

The project is organized around root Terraform configuration, reusable
modules, and GitHub Actions workflows. The main components include:

``` text
Terraform-AWS-Infrastructure-Automation/
├── provider.tf
├── main.tf
├── variables.tf
├── outputs.tf
├── ec2.tf
├── modules/
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── ec2/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── .github/
    └── workflows/
        ├── terraform-ci.yml
        ├── aws-oidc-test.yml
        ├── terraform-plan.yml
        ├── terraform-deploy.yml
        └── aws-deploy-auth-test.yml
```

*This is a high-level view; consult the repository for the current
complete file layout.*

## Validation and Testing

The project was checked using Terraform and GitHub Actions.

Examples of validation performed:

``` bash
terraform fmt -check -recursive
terraform validate
terraform plan -input=false -no-color
git status
```

The Terraform formatting and validation checks completed successfully.
The plan reported:

``` text
No changes. Your infrastructure matches the configuration.
```

The Terraform CI, Terraform Plan, and AWS OIDC authentication test
workflows completed successfully in GitHub Actions. The deployment-role
authentication test was also configured and tested.

**Testing scope:** A successful no-change plan confirms that Terraform
detected no pending changes at that time. It does not, by itself, prove
that the deployment role can perform every possible future resource
creation, modification, or deletion. A fresh full deployment from an
empty environment was not part of the completed test.

## Getting Started

### Prerequisites

-   An AWS account with permissions to create the required
    infrastructure and IAM configuration.
-   Terraform CLI.
-   Git.
-   A GitHub repository.
-   An AWS region selected in the Terraform provider configuration.

### General workflow

1.  Clone this repository.
2.  Review the Terraform configuration, variables, and IAM policies
    before use.
3.  Configure the required AWS backend and GitHub OIDC trust
    relationship for your own repository.
4.  Configure the GitHub repository secrets and protected environment
    values expected by the workflows.
5.  Initialize and validate Terraform.
6.  Review the Terraform plan before applying any changes.
7.  Use the protected deployment workflow only after reviewing the
    proposed changes and required approvals.

Do not copy account-specific identifiers, role ARNs, bucket names, or
trust-policy conditions blindly. Update them for your own AWS account
and GitHub repository.

## Cost and Cleanup Notes

This project creates real AWS resources, which may incur charges.

-   EC2 compute charges generally stop while the instance is in the
    stopped state.
-   EBS volumes continue to incur storage charges while they exist.
-   S3 storage and other retained AWS resources may also incur charges.
-   Starting the EC2 instance for a demonstration can resume compute
    charges.
-   When finished testing, review the Terraform-managed resources and
    AWS billing before deciding whether to retain or destroy them.

The EC2 instance used during testing was stopped after validation to
reduce ongoing compute costs. Its EBS volume and S3 resources were
retained.

## What I Learned

-   Provisioning AWS infrastructure using Terraform.
-   Organizing infrastructure with reusable Terraform modules.
-   Designing basic AWS VPC networking.
-   Managing Terraform remote state using S3, versioning, encryption,
    and state locking.
-   Automating Terraform checks and planning with GitHub Actions.
-   Configuring IAM roles and OIDC-based federated authentication.
-   Using temporary AWS credentials through STS.
-   Reviewing infrastructure changes and considering cloud costs.

## Future Improvements

Possible extensions include: - Add automated infrastructure security and
policy checks. - Add a multi-environment configuration for development,
staging, and production. - Extend the architecture with additional
availability and scaling components. - Perform and document a fresh
end-to-end deployment test. - Add automated cleanup safeguards and cost
monitoring.

## Author

**Abhishek Sharma**

GitHub: [abhisheksharma-byte](https://github.com/abhisheksharma-byte)

------------------------------------------------------------------------

*This project was built for hands-on learning and demonstration of AWS
infrastructure automation with Terraform and GitHub Actions.*

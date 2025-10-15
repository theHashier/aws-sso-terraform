# 🚀 AWS SSO Landing Page – Terraform Deployment

This project automates the deployment of an **AWS SSO Landing Page** integrated with **Azure Entra ID (SAML)** using Terraform.  
It provisions all required AWS resources — SSO configuration, static S3 landing page hosting, CloudFront CDN distribution, and IAM permission sets — so that users can log in via Azure and directly access AWS accounts and roles from a single landing page.

---

## 📦 Features

- 🌐 Static **S3-hosted landing page** for AWS SSO
- 🔐 Seamless integration with **Azure Entra ID (SAML)**
- 👤 Pre-configured IAM permission sets and user assignments
- 🚀 Optional **CloudFront CDN** for global distribution
- 🛠️ Fully automated deployment using **Terraform**

---

## 📁 Project Structure

```bash
aws-sso-terraform/
├── main.tf              # Main Terraform configuration (SSO, IAM, etc.)
├── cdn.tf               # CloudFront CDN setup
├── variable.tf          # Input variables definitions
├── terraform.tfvars     # Example variable values (sanitized)
├── .gitignore           # Files and folders to exclude from Git
└── README.md            # Project documentation
```

---

## ⚙️ Prerequisites

Before deploying, make sure you have:

- ✅ [Terraform](https://developer.hashicorp.com/terraform/downloads) ≥ 1.0  
- ✅ AWS account with sufficient IAM permissions  
- ✅ Azure Entra ID tenant configured for SAML federation  
- ✅ AWS SSO (IAM Identity Center) enabled in your account

---

## 🚀 Deployment Steps

1. **Clone this repository:**

```bash
git clone https://github.com/<your-username>/aws-sso-terraform.git
cd aws-sso-terraform
```

2. **Edit `terraform.tfvars`** and fill in your actual values:

```hcl
account_id           = "<YOUR_AWS_ACCOUNT_ID>"
eugen_user_email     = "<YOUR_EMAIL>"
employer_user_email  = "<EMPLOYER_EMAIL>"
test_user_email      = "<TEST_USER_EMAIL>"
login_bucket_name    = "<S3_BUCKET_NAME>"
sso_start_url        = "<SSO_START_URL>"
aws_region           = "eu-central-1"
```

3. **Initialize Terraform:**

```bash
terraform init
```

4. **Review the plan:**

```bash
terraform plan
```

5. **Apply the configuration:**

```bash
terraform apply
```

---

## 📊 Outputs

After successful deployment, Terraform will provide:

- ✅ **S3 bucket URL** – static landing page  
- ✅ **CloudFront distribution URL** – global CDN (if configured)  
- ✅ **AWS SSO Start URL** – direct login page for users  

---

## 🛡️ Notes & Best Practices

- 🔒 Never commit `.terraform/`, `terraform.tfstate`, or `terraform.tfstate.backup` files.
- 🔑 Ensure SAML metadata from Azure is configured in AWS IAM Identity Center before deployment.
- 🔐 It’s recommended to keep this repository **private** if it contains internal information.
- 📁 Replace sensitive values in `terraform.tfvars` with placeholders before sharing publicly.

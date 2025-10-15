provider "aws" {
  region = var.aws_region
}

# 🔍 Get existing Identity Center instance
data "aws_ssoadmin_instances" "all" {}

locals {
  sso_instance_arn  = data.aws_ssoadmin_instances.all.arns[0]
  identity_store_id = data.aws_ssoadmin_instances.all.identity_store_ids[0]
}

# 👤 Auto-fetch SCIM users by email
data "aws_identitystore_user" "eugen" {
  identity_store_id = local.identity_store_id
  alternate_identifier {
    unique_attribute {
      attribute_path  = "UserName"
      attribute_value = var.eugen_user_email
    }
  }
}

data "aws_identitystore_user" "employer" {
  identity_store_id = local.identity_store_id
  alternate_identifier {
    unique_attribute {
      attribute_path  = "UserName"
      attribute_value = var.employer_user_email
    }
  }
}

data "aws_identitystore_user" "test" {
  identity_store_id = local.identity_store_id
  alternate_identifier {
    unique_attribute {
      attribute_path  = "UserName"
      attribute_value = var.test_user_email
    }
  }
}

# 🧑‍🔧 Admin permission set for Eugen
resource "aws_ssoadmin_permission_set" "admin" {
  instance_arn     = local.sso_instance_arn
  name             = "AdminAccess-Eugen"
  description      = "Full admin access for testing Terraform setup"
  session_duration = "PT1H"
}

resource "aws_ssoadmin_managed_policy_attachment" "admin_policy_attachment" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.admin.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# 🧑‍💼 Read-only permission set for employer
resource "aws_ssoadmin_permission_set" "employer" {
  instance_arn     = local.sso_instance_arn
  name             = "ReadOnlyAccess-Employer"
  description      = "Read-only access for employer to review Terraform SSO setup"
  session_duration = "PT1H"
}

resource "aws_ssoadmin_permission_set_inline_policy" "employer_inline_policy" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.employer.arn

  inline_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid    = "EC2Read",
        Effect = "Allow",
        Action = [
          "ec2:Describe*"
        ],
        Resource = "*"
      },
      {
        Sid    = "ListTerraformBucket",
        Effect = "Allow",
        Action = [
          "s3:ListBucket"
        ],
        Resource = "arn:aws:s3:::${var.login_bucket_name}"
      },
      {
        Sid    = "ReadTerraformFiles",
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion"
        ],
        Resource = "arn:aws:s3:::${var.login_bucket_name}/*"
      },
      {
        Sid    = "ListAllBuckets",
        Effect = "Allow",
        Action = "s3:ListAllMyBuckets",
        Resource = "*"
      }
    ]
  })
}

# 🔑 Assign permission sets
resource "aws_ssoadmin_account_assignment" "eugen_admin_assignment" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.admin.arn
  principal_type     = "USER"
  principal_id       = data.aws_identitystore_user.eugen.user_id
  target_id          = var.account_id
  target_type        = "AWS_ACCOUNT"
}

resource "aws_ssoadmin_account_assignment" "employer_assignment" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.employer.arn
  principal_type     = "USER"
  principal_id       = data.aws_identitystore_user.employer.user_id
  target_id          = var.account_id
  target_type        = "AWS_ACCOUNT"
}

resource "aws_ssoadmin_account_assignment" "test_assignment" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.employer.arn
  principal_type     = "USER"
  principal_id       = data.aws_identitystore_user.test.user_id
  target_id          = var.account_id
  target_type        = "AWS_ACCOUNT"
}

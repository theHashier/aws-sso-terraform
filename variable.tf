variable "account_id" {
  description = "Your AWS Account ID"
  type        = string
}

variable "eugen_user_email" {
  description = "Username (email) of your Entra user (you)"
  type        = string
}

variable "employer_user_email" {
  description = "Username (email) of your employer"
  type        = string
}

variable "test_user_email" {
  description = "Username (email) of your test viewer"
  type        = string
}

variable "login_bucket_name" {
  description = "Name of the S3 bucket for the login redirect page"
  type        = string
}

variable "sso_start_url" {
  description = "AWS SSO start URL"
  type        = string
}

variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "eu-central-1"
}
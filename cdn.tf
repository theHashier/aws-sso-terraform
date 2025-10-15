variable "login_bucket_name" {
  description = "S3 bucket that holds the redirect page"
  type        = string
}

variable "sso_start_url" {
  description = "Your AWS SSO start URL"
  type        = string
}

# --- S3 bucket for redirect page ---
resource "aws_s3_bucket" "login" {
  bucket = var.login_bucket_name
}

resource "aws_s3_bucket_versioning" "login" {
  bucket = aws_s3_bucket.login.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "login" {
  bucket                  = aws_s3_bucket.login.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

# --- Minimal redirect HTML file ---
resource "aws_s3_object" "redirect_page" {
  bucket       = aws_s3_bucket.login.id
  key          = "index.html"
  content_type = "text/html"
  content = <<HTML
<!DOCTYPE html>
<html>
<head>
  <meta http-equiv="refresh" content="0; url=${var.sso_start_url}">
  <script>window.location.replace("${var.sso_start_url}");</script>
</head>
<body>
  <p>Redirecting to AWS SSO login...</p>
</body>
</html>
HTML
}

# --- CloudFront Origin Access Control ---
resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "sso-login-oac"
  description                       = "OAC for S3 login redirect"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# --- CloudFront distribution ---
resource "aws_cloudfront_distribution" "sso_cdn" {
  enabled             = true
  default_root_object = "index.html"
  price_class         = "PriceClass_100"

  origin {
    origin_id                = "s3-login"
    domain_name              = aws_s3_bucket.login.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  default_cache_behavior {
    target_origin_id       = "s3-login"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

# --- S3 bucket policy: allow CloudFront to read ---
data "aws_iam_policy_document" "allow_cf_read" {
  statement {
    sid     = "AllowCloudFrontRead"
    effect  = "Allow"
    actions = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.login.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = ["arn:aws:cloudfront::${var.account_id}:distribution/${aws_cloudfront_distribution.sso_cdn.id}"]
    }
  }
}

resource "aws_s3_bucket_policy" "login" {
  bucket = aws_s3_bucket.login.id
  policy = data.aws_iam_policy_document.allow_cf_read.json
}

output "cdn_domain_name" {
  value = aws_cloudfront_distribution.sso_cdn.domain_name
}

# CorpConnect Local Infrastructure setup using Terraform
# Code has been split into modular files:
# - providers.tf: Configuration of Terraform settings and providers
# - variables.tf: Input variable definitions
# - networks.tf: Network resource definitions
# - db.tf: Database container infrastructure
# - redis.tf: Cache container infrastructure
# - outputs.tf: Production variable exports

data "aws_caller_identity" "current" {}

# 1. Create the Terraform state bucket
resource "aws_s3_bucket" "terraform_state" {
  bucket = "corpconnect-tfstate-${data.aws_caller_identity.current.account_id}-${var.aws_region}"

  force_destroy = false

  lifecycle {
    prevent_destroy = true
  }
}

# 2. Enable versioning
resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# 3. Enable server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4. Block all public access
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 5. Enforce bucket-owner ownership
resource "aws_s3_bucket_ownership_controls" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# 6. Deny insecure HTTP access
data "aws_iam_policy_document" "terraform_state" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.terraform_state.arn,
      "${aws_s3_bucket.terraform_state.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  policy = data.aws_iam_policy_document.terraform_state.json
}
locals {
  common_tags = merge(var.tags, {
    ManagedBy = "Terraform"
    Module    = "security-baseline"
  })
}

resource "aws_kms_key" "security" {
  description             = "KMS key for ${var.name} security logs"
  enable_key_rotation     = true
  deletion_window_in_days = var.kms_deletion_window_in_days

  tags = merge(local.common_tags, {
    Name = "${var.name}-security-logs"
  })
}

resource "aws_kms_alias" "security" {
  name          = "alias/${var.name}-security-logs"
  target_key_id = aws_kms_key.security.key_id
}

resource "aws_s3_bucket" "cloudtrail" {
  #checkov:skip=CKV2_AWS_62:Event notifications need a consumer queue/topic; out of baseline scope
  #checkov:skip=CKV_AWS_144:Cross-region replication doubles log storage cost; enable for production retention
  #checkov:skip=CKV_AWS_18:Access logging needs a separate log bucket; documented follow-up
  bucket        = var.cloudtrail_bucket_name
  force_destroy = var.log_bucket_force_destroy

  tags = merge(local.common_tags, {
    Name = var.cloudtrail_bucket_name
  })
}

resource "aws_s3_bucket_public_access_block" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.security.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

data "aws_iam_policy_document" "cloudtrail_bucket" {
  statement {
    sid    = "AWSCloudTrailAclCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.cloudtrail.arn]
  }

  statement {
    sid    = "AWSCloudTrailWrite"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions = ["s3:PutObject"]
    resources = [
      "${aws_s3_bucket.cloudtrail.arn}/AWSLogs/${var.account_id}/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }
}

resource "aws_s3_bucket_policy" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  policy = data.aws_iam_policy_document.cloudtrail_bucket.json
}

data "aws_iam_policy_document" "cloudtrail_kms" {
  #checkov:skip=CKV_AWS_356:KMS key policies require Resource "*" per AWS docs; scope is this key only
  #checkov:skip=CKV_AWS_111:KMS key policies require Resource "*" per AWS docs; scope is this key only
  #checkov:skip=CKV_AWS_109:KMS key policies require Resource "*" per AWS docs; scope is this key only
  statement {
    sid    = "EnableRootPermissions"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowCloudTrailToEncrypt"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions = [
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = ["*"]
  }
}

resource "aws_kms_key_policy" "security" {
  key_id = aws_kms_key.security.id
  policy = data.aws_iam_policy_document.cloudtrail_kms.json
}

resource "aws_cloudtrail" "this" {
  #checkov:skip=CKV_AWS_252:SNS delivery notifications out of baseline scope
  #checkov:skip=CKV2_AWS_10:CloudWatch Logs integration adds cost; S3+KMS is the baseline sink
  name                          = "${var.name}-trail"
  s3_bucket_name                = aws_s3_bucket.cloudtrail.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  kms_key_id                    = aws_kms_key.security.arn
  depends_on                    = [aws_s3_bucket_policy.cloudtrail, aws_kms_key_policy.security]

  tags = merge(local.common_tags, {
    Name = "${var.name}-trail"
  })
}

resource "aws_guardduty_detector" "this" {
  #checkov:skip=CKV2_AWS_3:Organization-wide GuardDuty is an org admin decision, not this module
  count = var.enable_guardduty ? 1 : 0

  enable = true

  tags = merge(local.common_tags, {
    Name = "${var.name}-guardduty"
  })
}


resource "aws_s3_bucket_lifecycle_configuration" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  rule {
    id     = "expire-old-logs"
    status = "Enabled"
    filter {}
    abort_incomplete_multipart_upload { days_after_initiation = 7 }
    expiration { days = 365 }
    noncurrent_version_expiration { noncurrent_days = 90 }
  }
}

locals {
  common_tags = merge(var.tags, {
    ManagedBy = "Terraform"
    Module    = "iam-least-privilege"
  })
}

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "application" {
  name                 = "${var.name}-application"
  assume_role_policy   = data.aws_iam_policy_document.ec2_assume_role.json
  permissions_boundary = var.permissions_boundary_arn
  tags                 = local.common_tags
}

resource "aws_iam_instance_profile" "application" {
  name = "${var.name}-application"
  role = aws_iam_role.application.name
  tags = local.common_tags
}

data "aws_iam_policy_document" "application_s3" {
  count = length(var.application_s3_bucket_arns) > 0 ? 1 : 0

  statement {
    sid       = "ListApprovedBuckets"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = var.application_s3_bucket_arns
  }

  statement {
    sid    = "ReadWriteApprovedObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]
    resources = [for arn in var.application_s3_bucket_arns : "${arn}/*"]
  }
}

resource "aws_iam_role_policy" "application_s3" {
  count = length(var.application_s3_bucket_arns) > 0 ? 1 : 0

  name   = "${var.name}-approved-s3"
  role   = aws_iam_role.application.id
  policy = data.aws_iam_policy_document.application_s3[0].json
}


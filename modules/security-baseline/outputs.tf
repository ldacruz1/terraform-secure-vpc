output "kms_key_arn" {
  description = "KMS key ARN for security logs."
  value       = aws_kms_key.security.arn
}

output "cloudtrail_bucket_name" {
  description = "CloudTrail log bucket name."
  value       = aws_s3_bucket.cloudtrail.bucket
}

output "cloudtrail_arn" {
  description = "CloudTrail ARN."
  value       = aws_cloudtrail.this.arn
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID when enabled."
  value       = try(aws_guardduty_detector.this[0].id, null)
}


output "vpc_id" {
  value       = module.vpc.vpc_id
  description = "Dev VPC ID."
}

output "private_subnet_ids" {
  value       = module.vpc.private_subnet_ids
  description = "Dev private subnet IDs."
}

output "s3_endpoint_id" {
  value       = module.vpc.s3_endpoint_id
  description = "Dev S3 gateway endpoint ID."
}

output "security_kms_key_arn" {
  value       = module.security_baseline.kms_key_arn
  description = "Security KMS key ARN."
}

output "application_role_arn" {
  value       = module.iam_least_privilege.role_arn
  description = "Least-privilege application role ARN."
}


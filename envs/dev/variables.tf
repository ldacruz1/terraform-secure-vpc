variable "region" {
  description = "AWS region for dev. Change this together with availability_zones."
  type        = string
  default     = "us-east-1"
}

variable "availability_zones" {
  description = "AZs for dev."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "account_id" {
  description = "AWS account ID for the CloudTrail bucket policy. Supply via tfvars or TF_VAR_account_id."
  type        = string
  sensitive   = true
}

variable "cloudtrail_bucket_name" {
  description = "Globally unique CloudTrail bucket name. Supply via tfvars or TF_VAR_cloudtrail_bucket_name."
  type        = string
}

variable "application_s3_bucket_arns" {
  description = "Explicit application S3 bucket ARNs; empty by default."
  type        = list(string)
  default     = []
}

variable "log_bucket_force_destroy" {
  description = "Dev-only switch for destroying a non-empty log bucket."
  type        = bool
  default     = false
}


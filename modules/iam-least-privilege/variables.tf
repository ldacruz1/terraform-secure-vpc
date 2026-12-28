variable "name" {
  description = "Name prefix for IAM resources."
  type        = string
}

variable "application_s3_bucket_arns" {
  description = "Explicit S3 bucket ARNs the application may access. Empty means no application policy is attached."
  type        = list(string)
  default     = []
}

variable "permissions_boundary_arn" {
  description = "Optional permissions boundary ARN."
  type        = string
  default     = null
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}


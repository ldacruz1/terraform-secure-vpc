variable "cloudtrail_bucket_name" {
  description = "Globally unique S3 bucket name for CloudTrail logs."
  type        = string
}

variable "enable_guardduty" {
  description = "Enable GuardDuty. Disabled by default to avoid charges."
  type        = bool
  default     = false
}

variable "kms_deletion_window_in_days" {
  description = "KMS deletion waiting period."
  type        = number
  default     = 7
}

variable "log_bucket_force_destroy" {
  description = "Allow destroying a non-empty dev log bucket. Never use for retained production logs."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}


variable "name" {
  description = "Name prefix for security resources."
  type        = string
}

variable "account_id" {
  description = "AWS account ID used in the CloudTrail bucket policy."
  type        = string
}


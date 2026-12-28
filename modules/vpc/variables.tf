variable "name" {
  description = "Name prefix for VPC resources."
  type        = string
}

variable "region" {
  description = "AWS region used to construct the S3 gateway endpoint service name."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "At least two AZs for the environment."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Provide at least two availability zones."
  }
}

variable "enable_nat_gateway" {
  description = "Create one NAT Gateway per AZ. Disabled by default to avoid cost."
  type        = bool
  default     = false
}

variable "s3_endpoint_policy_json" {
  description = "Optional JSON policy for the S3 gateway endpoint."
  type        = string
  default     = null
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}


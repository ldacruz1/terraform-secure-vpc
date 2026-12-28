module "vpc" {
  source = "../../modules/vpc"

  name                = "panteao-dev"
  region              = var.region
  vpc_cidr            = "10.42.0.0/16"
  availability_zones  = var.availability_zones
  enable_nat_gateway  = false
  tags                = { Environment = "dev" }
}

module "security_baseline" {
  source = "../../modules/security-baseline"

  name                         = "panteao-dev"
  account_id                   = var.account_id
  cloudtrail_bucket_name       = var.cloudtrail_bucket_name
  enable_guardduty             = false
  log_bucket_force_destroy     = var.log_bucket_force_destroy
  tags                         = { Environment = "dev" }
}

module "iam_least_privilege" {
  source = "../../modules/iam-least-privilege"

  name                       = "panteao-dev"
  application_s3_bucket_arns = var.application_s3_bucket_arns
  tags                       = { Environment = "dev" }
}


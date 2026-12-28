# Secure VPC Terraform scaffold

Local-only Terraform project for a small AWS VPC baseline. This repository is
a scaffold and has not been initialized, planned, applied, or authenticated
against AWS.

## Architecture

```text
VPC 10.42.0.0/16
├── Public subnets (one per configured AZ)
│   └── Internet Gateway + public route table
├── Private subnets (one per configured AZ)
│   └── No default Internet route when NAT is disabled
├── S3 Gateway VPC Endpoint
│   └── Associated with private route tables
├── CloudTrail → encrypted S3 log bucket
├── KMS key + alias for security logs
└── GuardDuty detector (disabled by default for cost control)
```

The `envs/dev` configuration sets `enable_nat_gateway = false`. That avoids
NAT Gateway hourly and data-processing charges and keeps private subnets
without general outbound Internet access. The S3 gateway endpoint is the
private path intended for S3 access.

## Layout

- `modules/vpc` — VPC, public/private subnets, route tables, optional NAT and
  S3 gateway endpoint.
- `modules/security-baseline` — KMS key, encrypted CloudTrail bucket,
  CloudTrail trail and optional GuardDuty detector.
- `modules/iam-least-privilege` — an EC2-assumable application role and an
  optional S3 policy limited to explicitly supplied bucket ARNs.
- `envs/dev` — development composition and variables.
- `.github/workflows/terraform.yml` — format, backendless validate and Checkov
  CI definition. It is not run by this task.

## Safety defaults

- No credentials are stored in this repository.
- No `apply` was run.
- NAT is disabled by default.
- GuardDuty is disabled by default to avoid charges until explicitly enabled.
- The IAM module creates no application permissions unless bucket ARNs are
  supplied.
- S3 public access is blocked and the CloudTrail bucket is encrypted with KMS.
- CloudTrail delivery is scoped to the encrypted S3 bucket; no external
  CloudWatch Logs role is required by this scaffold.
- This project does not create application workloads or public load balancers.

## Local validation

Run these only in an environment with Terraform and Checkov available. The
commands below are documentation; this task did not run them and they may
download providers if initialization is required.

```bash
cd terraform-secure-vpc/envs/dev
terraform fmt -check -recursive ../..
terraform init -backend=false
terraform validate
checkov -d ../.. --framework terraform
```

No AWS credentials are needed for `fmt`, and `validate` is intended to be run
with `-backend=false`; provider initialization may still require a local
provider cache or network access.

## Apply and destroy policy

This scaffold is intentionally not applied by Codex. If Mira later approves a
dev apply, first review the plan, set the region/AZs and any bucket ARNs, and
provide credentials through the normal AWS credential chain rather than files
in this repository.

```bash
cd terraform-secure-vpc/envs/dev
terraform init
terraform plan
# only after explicit approval:
terraform apply
terraform destroy
```

The no-cost posture is achieved by not applying resources, keeping NAT and
GuardDuty disabled, and destroying any approved dev resources immediately
after testing. CloudTrail, S3 storage/requests and KMS keys can incur AWS
charges once applied; `terraform destroy` removes managed resources, but a
non-empty log bucket may require the explicitly documented dev-only
`log_bucket_force_destroy = true` setting after reviewing data-retention
implications. Never use that setting for retained production logs.


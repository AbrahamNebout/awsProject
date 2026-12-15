data "aws_caller_identity" "current" {}

locals {
  prefix = "adp-dev-${data.aws_caller_identity.current.account_id}"
}

module "raw_bucket" {
  source        = "../../modules/s3_bucket"
  name          = "${local.prefix}-raw"
  force_destroy = true # dev uniquement : permet un terraform destroy propre
  tags          = { Zone = "raw" }
}

module "curated_bucket" {
  source        = "../../modules/s3_bucket"
  name          = "${local.prefix}-curated"
  force_destroy = true
  tags          = { Zone = "curated" }
}

output "account_id" {
  description = "ID du compte AWS"
  value       = data.aws_caller_identity.current.account_id
}

output "raw_bucket" {
  description = "Bucket de la zone raw"
  value       = module.raw_bucket.bucket_id
}

output "curated_bucket" {
  description = "Bucket de la zone curated"
  value       = module.curated_bucket.bucket_id
}
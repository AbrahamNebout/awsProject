module "vpc" {
  source     = "../../modules/vpc"
  name       = "adp-dev"
  region     = "eu-west-1"
  cidr_block = "10.0.0.0/16"
  az_count   = 3
}

output "vpc_id" {
  description = "ID du VPC"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "IDs des subnets privés"
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "IDs des subnets publics"
  value       = module.vpc.public_subnet_ids
}
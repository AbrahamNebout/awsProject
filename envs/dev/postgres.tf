module "postgres" {
  source    = "../../modules/postgres_ec2"
  name      = "adp-dev"
  region    = "eu-west-1"
  vpc_id    = module.vpc.vpc_id
  subnet_id = module.vpc.public_subnet_ids[0]
}

output "postgres_instance_id" {
  description = "ID de l'instance Postgres"
  value       = module.postgres.instance_id
}

output "postgres_private_ip" {
  description = "IP privée du Postgres"
  value       = module.postgres.private_ip
}

output "postgres_secret_name" {
  description = "Nom du secret des identifiants"
  value       = module.postgres.secret_name
}
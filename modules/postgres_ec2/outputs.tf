output "instance_id" {
  description = "ID de l'instance EC2"
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Adresse IP privée de la machine"
  value       = aws_instance.this.private_ip
}

output "security_group_id" {
  description = "ID du security group de la machine"
  value       = aws_security_group.this.id
}

output "secret_name" {
  description = "Nom du secret contenant les identifiants Postgres"
  value       = aws_secretsmanager_secret.postgres.name
}
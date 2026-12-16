variable "name" {
  type        = string
  description = "Préfixe de nommage des ressources réseau"
}

variable "region" {
  type        = string
  description = "Région AWS (sert à nommer l'endpoint S3)"
}

variable "cidr_block" {
  type        = string
  description = "Plage d'adresses du VPC"
  default     = "10.0.0.0/16"
}

variable "az_count" {
  type        = number
  description = "Nombre de zones de disponibilité utilisées"
  default     = 3

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count doit valoir 2 ou 3."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags supplémentaires"
  default     = {}
}
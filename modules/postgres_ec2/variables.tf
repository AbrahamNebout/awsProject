variable "name" {
  type        = string
  description = "Préfixe de nommage des ressources"
}

variable "region" {
  type        = string
  description = "Région AWS"
}

variable "vpc_id" {
  type        = string
  description = "ID du VPC"
}

variable "subnet_id" {
  type        = string
  description = "Subnet dans lequel placer la machine"
}

variable "instance_type" {
  type        = string
  description = "Type de machine EC2"
  default     = "t3.micro"
}

variable "volume_size" {
  type        = number
  description = "Taille du disque en Go"
  default     = 20
}

variable "tags" {
  type        = map(string)
  description = "Tags supplémentaires"
  default     = {}
}
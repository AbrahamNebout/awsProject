variable "name" {
  type        = string
  description = "Nom du bucket (unique dans tout AWS)"
}

variable "versioning_enabled" {
  type        = bool
  description = "Garder l'historique des versions des objets"
  default     = true
}

variable "force_destroy" {
  type        = bool
  description = "Autoriser la suppression du bucket même s'il contient des objets (dev uniquement)"
  default     = false
}

variable "noncurrent_expiration_days" {
  type        = number
  description = "Nombre de jours avant suppression des anciennes versions"
  default     = 30
}

variable "tags" {
  type        = map(string)
  description = "Tags supplémentaires"
  default     = {}
}
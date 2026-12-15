variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "github_repo" {
  type        = string
  description = "Repo GitHub autorisé, au format OWNER/REPO"
}
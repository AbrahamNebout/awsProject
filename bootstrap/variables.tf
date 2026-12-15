variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "github_repo_subject" {
  type        = string
  description = "Identifiant du repo tel qu'il apparaît dans le claim sub de GitHub (format OWNER@ID/REPO@ID)"
}
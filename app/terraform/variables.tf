variable "region" {
  type    = string
  default = "ap-south-1"
}
variable "team" {
  type    = string
  default = "vishvam-solo"
}
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "my_ip_cidr" {
  type        = string
  description = "Your public IP followed by /32"
}
variable "public_key_path" {
  type    = string
  default = "~/.ssh/gg.pub"
}
variable "alert_email" { type = string }
variable "github_owner" { type = string }
variable "github_owner_id" { type = string }
variable "github_repo" { type = string }
variable "github_repo_id" { type = string }
variable "create_oidc_provider" {
  type        = bool
  default     = true
  description = "false if your account already has the GitHub OIDC provider"
}

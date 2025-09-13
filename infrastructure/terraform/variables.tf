variable "aws_region" {
  description = "Region where the AWS services will be deploy"
  type        = string
  default     = "us-east-1"
}

variable "key_name" {
  description = "Name of the key pair for SSH access"
  type        = string
}

# variable "db_name" {
#   description = "The name of the database"
#   type        = string
# }

# variable "db_user" {
#   description = "The username for the database"
#   type        = string
# }

# variable "db_password" {
#   description = "The password for the database"
#   type        = string
#   sensitive   = true
# }
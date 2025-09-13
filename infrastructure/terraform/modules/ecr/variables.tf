variable "ecr_repository_name" {
  description = "The name of the ECR repository"
  type        = string
}

variable "AMI_platform" {
  description = "The platform of the AMI"
  type        = string
}

variable "app_directory" {
  description = "The directory of the app"
  type        = string
}
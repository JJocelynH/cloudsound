variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "Instance type for the EC2 instance"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet where the EC2 instance will be deployed"
  type        = string
}

variable "security_group_id" {
  description = "ID of the security group to attach to the EC2 instance"
  type        = string
}

variable "key_name" {
  description = "Name of the key pair for SSH access"
  type        = string
}



variable "region" {
  description = "AWS region where the ECR repository is located"
  type        = string
}

variable "ec2_tag" {
  description = "Tag for the EC2 instance"
  type        = string

}

variable "user_data" {
  description = "User data for the EC2 instance"
  type        = string

}
# module "vpc" {
#   source   = "./modules/vpc"
#   vpc_cidr = "10.0.0.0/16"
#   vpc_name = "MyApp VPC"
# }

# module "subnets" {
#   source             = "./modules/subnets"
#   vpc_id             = module.vpc.vpc_id
#   public_subnet_cidr = "10.0.1.0/24"
#   private_subnet_cidr = "10.0.2.0/24"
#   availability_zones = ["us-east-1a", "us-east-1b"]
# }

# module "internet_gateway" {
#   source           = "./modules/internet_gateway"
#   vpc_id           = module.vpc.vpc_id
#   public_subnet_id = module.subnets.public_subnet_id
# }

# module "security_groups" {
#   source = "./modules/security_groups"
#   vpc_id = module.vpc.vpc_id
# }

# module "rds" {
#   source            = "./modules/rds"
#   db_name           = var.db_name
#   db_user           = var.db_user
#   db_password       = var.db_password
#   subnet_ids        = [module.subnets.private_subnet_id]
#   security_group_id = module.security_groups.rds_sg_id
# }

# # Data source for Amazon Linux 2023 AMI
# data "aws_ami" "amazon_linux_2023" {
#   most_recent = true
#   owners      = ["amazon"]

#   filter {
#     name   = "name"
#     values = ["al2023-ami-2023*"]
#   }

#   filter {
#     name   = "virtualization-type"
#     values = ["hvm"]
#   }

#   filter {
#     name   = "root-device-type"
#     values = ["ebs"]
#   }

#   filter {
#     name   = "architecture"
#     values = ["x86_64"]
#   }
# }

# # EC2 Module
# module "ec2" {
#   source              = "./modules/ec2"
#   ami_id              = data.aws_ami.amazon_linux_2023.id
#   instance_type       = "t2.micro"
#   subnet_id           = module.subnets.public_subnet_id
#   security_group_id   = module.security_groups.ec2_sg_id
#   key_name            = var.key_name
#   ecr_repository_url  = "123456789012.dkr.ecr.us-east-1.amazonaws.com/sveltekit-frontend" # Reemplaza con tu URL de ECR
#   region              = var.aws_region
# }

# # Lambda Module
# module "lambda" {
#   source        = "./modules/lambda"
#   db_host       = module.rds.rds_endpoint
#   db_name       = var.db_name
#   db_user       = var.db_user
#   db_password   = var.db_password
#   subnet_ids    = [module.subnets.private_subnet_id]
#   security_group_id = module.security_groups.lambda_sg_id
# }

# # API Gateway Module
# module "api_gateway" {
#   source = "./modules/apigateway"
# }

# module "ecs" {
#     source = "./modules/ecs"
# }

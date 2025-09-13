module "ecr" {
  source              = "./modules/ecr"
  ecr_repository_name = "sveltekit-frontend"
  AMI_platform        = "linux/amd64"
  app_directory       = "../../frontend"

}

module "vpc" {
  source   = "./modules/vpc"
  vpc_cidr = "10.0.0.0/16"
  vpc_name = "MyApp VPC"
}

module "subnets" {
  source              = "./modules/subnets"
  vpc_id              = module.vpc.vpc_id
  public_subnet_cidr  = "10.0.1.0/24"
  private_subnet_cidr = "10.0.2.0/24"
  availability_zones  = ["us-east-1a", "us-east-1b"]
}

module "internet_gateway" {
  source           = "./modules/internet_gateway"
  vpc_id           = module.vpc.vpc_id
  public_subnet_id = module.subnets.public_subnet_id
}

module "security_groups" {
  source = "./modules/security_groups"
  vpc_id = module.vpc.vpc_id
}


# Data source for Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

#for now I will just use a count of 2 instance but 
#will change to variable object later
# EC2 Module
module "ec2" {
  depends_on        = [module.ecr]
  count             = 2
  source            = "./modules/ec2"
  ami_id            = data.aws_ami.amazon_linux_2023.id
  instance_type     = "t2.micro"
  subnet_id         = module.subnets.public_subnet_id
  security_group_id = module.security_groups.ec2_sg_id
  key_name          = var.key_name
  ec2_tag           = "sveltekit-frontend - ${count.index}"
  user_data = templatefile("${path.module}/../scripts/svelte/cloud_config.yaml.tpl", {
    region         = var.aws_region,
    user           = "ec2-user",
    repository_url = module.ecr.repository_url
    image_name     = "sveltekit-frontend"
    image_url      = module.ecr.image_url
    port           = 5173

  })
  region = var.aws_region
}

#upload the files to the s3 bucket
locals {

  // Define the root path for the datasets
  root = abspath("${path.module}/../../model/aws_sound_model/machine_datasets")

  // Get all files from their folders
  test_files = fileset("${local.root}/test", "**")
  train_files = fileset("${local.root}/train", "**")
  validate_files = fileset("${local.root}/validate", "**")


  // Create a path for S3 to upload
  s3_object_files = flatten(
    [
      [for file in local.test_files:{
        source = "${local.root}/test/${file}"
        key = "test/${file}"
      }],
      [for file in local.train_files:{
        source = "${local.root}/train/${file}"
        key = "train/${file}"
      }],
      [for file in local.validate_files:{
        source = "${local.root}/validate/${file}"
        key = "validate/${file}"
      }],
    ]
  )

  # s3_object_files = concat(
  #   [for file in local.test_files : "${local.dataset_relative}/test/${file}"],
  #   [for file in local.train_files : "${local.dataset_relative}/train/${file}"],
  #   [for file in local.validate_files : "${local.dataset_relative}/validate/${file}"]
  # )
}



module "upload_model_rekogniton_training_dataset" {
  source = "./modules/s3"
  bucket_name = "mizu-team6-sounds"
  files = local.s3_object_files
}
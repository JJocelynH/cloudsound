#create the ECR repository
resource "aws_ecr_repository" "this" {
  name = var.ecr_repository_name
}

#configure the docker provider and auth with the ECR creds
provider "docker" {
  registry_auth {
    address  = data.aws_ecr_authorization_token.ecr_auth.proxy_endpoint
    username = data.aws_ecr_authorization_token.ecr_auth.user_name
    password = data.aws_ecr_authorization_token.ecr_auth.password
  }

}

#build the docker image based on the directory path
resource "docker_image" "this" {
  name = "${aws_ecr_repository.this.repository_url}:latest"
  build {
    context = var.app_directory
  }
  platform = var.AMI_platform
}


#push the docker image to the ECR repository
resource "docker_registry_image" "this" {
  name = docker_image.this.name
}




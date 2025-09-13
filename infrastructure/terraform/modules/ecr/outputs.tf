output "repository_url" {
  value = aws_ecr_repository.this.repository_url
}

output "image_url" {
  value = docker_image.this.name
}


output "credential" {
  value = {
    endpoint = data.aws_ecr_authorization_token.ecr_auth.proxy_endpoint
    username = data.aws_ecr_authorization_token.ecr_auth.user_name
    password = data.aws_ecr_authorization_token.ecr_auth.password
  }

  sensitive = true
}

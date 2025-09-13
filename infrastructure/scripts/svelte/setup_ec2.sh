#!/bin/bash

# Variables (passed as arguments from Terraform)
ECR_REPOSITORY_URL=$1
REGION=$2

# Update the system
yum update -y

# Install Docker
yum install -y docker

# Start and enable Docker
systemctl start docker
systemctl enable docker

# Add the 'ec2-user' to the 'docker' group
usermod -a -G docker ec2-user

# Install AWS CLI
yum install -y aws-cli

# Authenticate with ECR
echo "Authenticating with ECR..."
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$ECR_REPOSITORY_URL"

# Pull the Docker image from ECR
echo "Pulling the Docker image from ECR..."
docker pull "$ECR_REPOSITORY_URL":latest

# Run the Docker container
echo "Running the Docker container..."
docker run -d -p 80:3000 --name sveltekit-frontend "$ECR_REPOSITORY_URL":latest

echo "Container successfully started!"
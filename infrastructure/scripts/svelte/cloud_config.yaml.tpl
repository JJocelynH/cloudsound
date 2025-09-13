#cloud-config
package_update: true

#packages to install
packages:
  - docker
  - aws-cli

runcmd:
   - sudo service docker start
   - sudo usermod -aG docker ${user}
   - echo "Authenticating with ECR..."
   - aws ecr get-login-password --region ${region} | docker login --username AWS --password-stdin ${repository_url}
   - echo "Pulling image from ECR..."
   - docker pull ${image_url}
   - echo "Running container..."
   - docker run -d -p --name ${image_name} 80:${port} ${image_url}
   - echo "Container successfully started!"

   
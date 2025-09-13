output "docker_image" {
  value = {
    name = module.ecr.image_url
  }
}

output "ec2_public_ips" {
  value = module.ec2[*].ec2_public_ip

}

output "rekognition_mizu_bucket_id" {
  value = module.upload_model_rekogniton_training_dataset.bucket_id
}

output "regognition_mizu_files" {
  value = module.upload_model_rekogniton_training_dataset.files_uploaded
}
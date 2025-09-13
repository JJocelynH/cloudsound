output "bucket_id" {
    value = aws_s3_bucket.this.id
}

output "files_uploaded" {
    value = [for file in var.files: "s3://${aws_s3_bucket.this.id}/${file.key}"]
}
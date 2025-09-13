#create the buckets
resource "aws_s3_bucket" "this" {
    bucket = var.bucket_name
}


#create upload all files
resource "aws_s3_object" "this" {
    depends_on = [ aws_s3_bucket.this ]
      for_each = {
    for idx, file in var.files :
    "${file.key}" => file
  }
    bucket = aws_s3_bucket.this.id
    key = each.value.key
    source = each.value.source
}
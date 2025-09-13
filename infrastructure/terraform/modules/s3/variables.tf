variable "bucket_name" {
    type = string
    description = "The name of the bucket"
}

variable "files" {
  type = list(object({
    source = string
    key    = string
  }))
}


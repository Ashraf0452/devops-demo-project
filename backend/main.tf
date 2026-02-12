resource "aws_s3_bucket" "my-bucket" {
  bucket = "demo-project-ashraf-devops"

  lifecycle {
    prevent_destroy = false
  }
}

################################################

resource "aws_s3_bucket_versioning" "my-bucket-versioning" {
  bucket = aws_s3_bucket.my-bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

############################################

resource "aws_s3_bucket_server_side_encryption_configuration" "bucket-encryption" {
  bucket = aws_s3_bucket.my-bucket.id
    rule {
        apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
        }
    }
}

##############################################

resource "aws_dynamodb_table" "terraform-state-lock" {
  name           = "demo-project-ashraf-devops"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "lockID"

  attribute {
    name = "lockID"
    type = "S"
  }
}

###############################################


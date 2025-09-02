provider "aws" {
  region = "us-west-1"
}


resource "aws_s3_bucket" "terraform-s3-backend" {
  bucket = "terraform-s3-backend7700" 

  lifecycle {
    prevent_destroy = false
  }

  tags = {
    Name        = "Backend"
    Environment = "Development"
  }
}


resource "aws_s3_bucket_versioning" "versioning_s3-backend" {
  bucket = aws_s3_bucket.terraform-s3-backend.id
  versioning_configuration {
    status = "Enabled"
    mfa_delete = "Disabled"
  }
}

resource "aws_dynamodb_table" "terraform-state-lock" {
  name         = "terraform-eks-state-lock77"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name        = "Backend"
    Environment = "Development"
  }
}
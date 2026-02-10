resource "aws_s3_bucket" "new_corp_bucket" {
  bucket = "new_corp-bucket" 
  tags = {
    Name        = "Bucket for assets"
  }
}


resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
  bucket = aws_s3_bucket.new_corp_bucket.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


resource "aws_s3_object" "new_corp_assets" {
  bucket  = aws_s3_bucket.new_corp_bucket.id
  key     = "assets/"  
}


resource "aws_s3_bucket_policy" "new_corp_bucket_policy" {
  bucket = aws_s3_bucket.new_corp_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AllowEC2ReadWriteAccess"
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.webserver_role.arn
        }
        Action = [
          "s3:ListBucket",
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = [
          aws_s3_bucket.new_corp_bucket.arn,
          "${aws_s3_bucket.new_corp_bucket.arn}/*"
        ]
      }
    ]
  })
}


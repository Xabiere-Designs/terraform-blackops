locals {
  input_bucket  = "candidate-challenge-input"
  output_bucket = "candidate-challenge-output"
  review_bucket = "candidate-challenge-manual-review"
}

resource "aws_s3_bucket" "input" {
  bucket = local.input_bucket
}

resource "aws_s3_bucket_lifecycle_configuration" "input" {
  bucket = aws_s3_bucket.input.id

  rule {
    id     = "transition-by-age"
    status = "Enabled"
    filter {}

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "ONEZONE_IA"
    }
  }
}

resource "aws_s3_bucket" "output" {
  bucket = local.output_bucket
}

resource "aws_s3_bucket_lifecycle_configuration" "output" {
  bucket = aws_s3_bucket.output.id

  rule {
    id     = "intelligent-tiering"
    status = "Enabled"
    filter {}

    transition {
      days          = 0
      storage_class = "INTELLIGENT_TIERING"
    }
  }
}

resource "aws_s3_bucket" "manual_review" {
  bucket = local.review_bucket
}

resource "aws_s3_bucket_versioning" "manual_review" {
  bucket = aws_s3_bucket.manual_review.id

  versioning_configuration {
    status = "Enabled"
  }
}
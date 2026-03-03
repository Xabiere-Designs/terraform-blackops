locals {
  oidc_issuer            = replace(var.oidc_provider_url, "https://", "")
  oidc_condition_key_sub = "${var.oidc_provider_url}:sub"
  oidc_condition_key_aud = "${var.oidc_provider_url}:aud"
  k8s_sub                = "system:serviceaccount:${var.namespace}:${var.service_account_name}"
}

data "aws_iam_policy_document" "assume_role_irsa" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = local.oidc_condition_key_sub
      values   = [local.k8s_sub]
    }

    condition {
      test     = "StringEquals"
      variable = local.oidc_condition_key_aud
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "app" {
  name               = var.app_role_name
  assume_role_policy = data.aws_iam_policy_document.assume_role_irsa.json
}

data "aws_iam_policy_document" "s3_access" {
  statement {
    sid     = "ListBucket"
    effect  = "Allow"
    actions = ["s3:ListBucket"]
    resources = [
      aws_s3_bucket.input.arn,
      aws_s3_bucket.output.arn,
      aws_s3_bucket.manual_review.arn
    ]
  }

  statement {
    sid    = "RWObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:AbortMultipartUpload",
      "s3:ListBucketMultipartUploads",
      "s3:ListMultipartUploadParts"
    ]
    resources = [
      "${aws_s3_bucket.input.arn}/*",
      "${aws_s3_bucket.output.arn}/*",
      "${aws_s3_bucket.manual_review.arn}/*"
    ]
  }
}

resource "aws_iam_policy" "app_s3" {
  name   = var.app_s3_policy_name
  policy = data.aws_iam_policy_document.s3_access.json
}

resource "aws_iam_role_policy_attachment" "app_attach" {
  role       = aws_iam_role.app.name
  policy_arn = aws_iam_policy.app_s3.arn
}
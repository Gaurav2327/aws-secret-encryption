resource "aws_kms_key" "secret_kms" {
  description = "KMS key for secrets"
  enable_key_rotation = true
  policy = data.aws_iam_policy_document.secret.json
  tags = {
    dbname = "test"
    source = "secret-repo"
  }
}

resource "aws_kms_alias" "secrets" {
  name = format("alias/%s","ssm")
  target_key_id = aws_kms_key.secret_kms.key_id
}
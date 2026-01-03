resource "aws_secretsmanager_secret" "terraform_secret" {
  description = "test to store secret using encrypted tf code"
  name = "terraform-secret"
  kms_key_id = data.aws_kms_alias.secretmanager.id
}

resource "aws_secretsmanager_secret_version" "terraform_secret" {
  secret_id = aws_secretsmanager_secret.terraform_secret.id
  secret_string = jsonencode({
    dbClusterIdentifier = "test"
    engine = "mysql"
    host = "test"
    password = data.aws_kms_secrets.secrets.plaintext.tfpass  //encrypted password for secret manager.
    port = "3306"
    username = "test"
  })
}
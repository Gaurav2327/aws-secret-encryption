resource "aws_ssm_parameter" "tpassword" {
  description = "ssm description"
  name = "zssm-terraform-secret"
  type = "SecureString"
  value = data.aws_kms_secrets.secrets1.plaintext.ssmsecred
}
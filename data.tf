data "aws_iam_policy_document" "secret" {
  statement {
    actions = ["kms:*"]

    principals {
      identifiers = ["*"]
      type = "AWS"
    }
    resources = ["*"]
  }
}

data "aws_kms_alias" "secretmanager" {
  name = "alias/ssm"
}

//aws kms encrypt --key-id alias/ssm --plaintext ([Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("ssmsecret"))) --output text --query CiphertextBlob


data "aws_kms_secrets" "secrets" {
  secret {
    name    = "tfpass"
    payload = "AQICAHgd5KLi7H6enFWngzkeZCWWjnRDpjLMxIg5vb8M3mmCPgHOMTffMFNyaA5J55FaoULoAAAAczBxBgkqhkiG9w0BBwagZDBiAgEAMF0GCSqGSIb3DQEHATAeBglghkgBZQMEAS4wEQQMPY0+2faylnD1lHM7AgEQgDCdUAECaK6VFSD2sjBU4XIG8X1dSiPn+rsdr3lnDTtH4fLt0YmyA0Aa4ydA1bGbakE=" //encrypted password for secret manager
  }
}

data "aws_kms_secrets" "secrets1" {
  secret {
    name    = "ssmsecred"
    payload = "AQICAHgd5KLi7H6enFWngzkeZCWWjnRDpjLMxIg5vb8M3mmCPgGY70N5glZv0ZBJ0O8HtkToAAAAaTBnBgkqhkiG9w0BBwagWjBYAgEAMFMGCSqGSIb3DQEHATAeBglghkgBZQMEAS4wEQQMpdAy82nrqesgNG1xAgEQgCZa4fyIakaL3i/HChwHH9cDe+PWvHc1G1r2LghoOdQrGaHwdjnyOg=="  // encrypted password for ssm
  }
}
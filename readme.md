# AWS Secret Encryption with Terraform

This Terraform configuration demonstrates how to securely manage secrets in AWS using KMS encryption, AWS Secrets Manager, and AWS Systems Manager Parameter Store.

## Overview

This project creates:
- **AWS KMS Key**: A customer-managed encryption key for encrypting/decrypting secrets
- **AWS Secrets Manager Secret**: Stores encrypted database credentials
- **AWS SSM Parameter**: Stores encrypted secrets in Parameter Store

The secrets are encrypted in the Terraform code itself using KMS, ensuring they are never stored in plaintext.

## Architecture

```
┌─────────────────┐
│  KMS Key        │
│  (alias/ssm)    │
└────────┬────────┘
         │
         ├─────────────────┬─────────────────┐
         │                 │                 │
         ▼                 ▼                 ▼
    ┌─────────┐    ┌──────────────┐   ┌──────────┐
    │ Encrypt │    │ Secrets      │   │ SSM       │
    │ Secrets │    │ Manager      │   │ Parameter│
    └─────────┘    └──────────────┘   └──────────┘
```

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
   ```bash
   aws configure
   ```
3. **Terraform** installed (version ~> 1.1)
   - Download from: https://www.terraform.io/downloads
4. **Required AWS IAM Permissions**:
   - `kms:CreateKey`
   - `kms:CreateAlias`
   - `kms:Encrypt`
   - `kms:Decrypt`
   - `secretsmanager:CreateSecret`
   - `secretsmanager:PutSecretValue`
   - `ssm:PutParameter`

## Step-by-Step Process

### Step 1: Clone and Navigate to the Project

```bash
cd aws-secret-encryption
```

### Step 2: Initialize Terraform

Initialize Terraform to download required providers:

```bash
terraform init
```

### Step 3: Encrypt Your Secrets (Before Deployment)

Before deploying, you need to encrypt your secrets using AWS KMS. You have two options, and make sure you have created kms key with alias ssm:

![KMS Encryption Process](demo/encryption.png)

#### Option A: Encrypt using AWS CLI (Recommended)

**For Windows PowerShell:**
```powershell
aws kms encrypt --key-id alias/ssm --plaintext ([Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("ssmsecret"))) --output text --query CiphertextBlob
```

#### Option B: Use Existing KMS Key (After First Deployment)

After the first deployment creates the KMS key with alias `alias/ssm`, you can use it:

**For Windows PowerShell:**
```powershell
$plaintext = "your-secret-password"
$base64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($plaintext))
aws kms encrypt --key-id alias/ssm --plaintext $base64 --output text --query CiphertextBlob
```

### Step 4: Update Terraform Configuration

1. **Update `data.tf`** with your encrypted secrets:
   - Replace the `payload` value in `aws_kms_secrets.secrets` (line 23) with your encrypted secret for Secrets Manager
   - Replace the `payload` value in `aws_kms_secrets.secrets1` (line 30) with your encrypted secret for SSM Parameter Store

2. **Update `secretmanager.tf`** (optional):
   - Modify the secret name, description, and JSON structure as needed
   - Update database connection details (host, port, username, etc.)

3. **Update `ssm.tf`** (optional):
   - Modify the parameter name and description as needed

4. **Update `backend.tf`** (optional):
   - Configure your Terraform backend (S3, etc.) if needed
   - Update AWS region if different from `us-east-1`

### Step 5: Review the Plan

Preview what Terraform will create:

```bash
terraform plan
```

This will show you:
- Resources that will be created
- Any changes that will be made
- Verify the configuration is correct

### Step 6: Deploy the Infrastructure

Apply the Terraform configuration:

```bash
terraform apply
```

Type `yes` when prompted to confirm the deployment.

**Expected Output:**
- KMS Key created with alias `alias/ssm`
- Secrets Manager secret created with encrypted password
- SSM Parameter created with encrypted password

### Step 7: Verify the Deployment

**Verify Secrets Manager:**
```bash
aws secretsmanager get-secret-value --secret-id terraform-secret
```

![AWS Secrets Manager](demo/secretmanager.png)

**Verify SSM Parameter:**
```bash
aws ssm get-parameter --name zssm-terraform-secret --with-decryption
```

![AWS SSM Parameter Store](demo/ssm.png)

## Important Notes

### Security Considerations

1. **KMS Key Policy**: The current policy in `data.tf` allows all AWS principals (`"*"`). **This is for testing only**. In production:
   - Restrict the policy to specific IAM roles/users
   - Use least privilege principles
   - Add conditions for specific actions

2. **Secret Storage**: 
   - Encrypted secrets in Terraform code are safer than plaintext, but consider:
     - Using Terraform Cloud/Enterprise for state management
     - Using external secret management tools (HashiCorp Vault, AWS Secrets Manager)
     - Never commit unencrypted secrets to version control

3. **State File Security**:
   - Configure a remote backend (S3) with encryption
   - Enable state file encryption
   - Restrict access to state files

### Updating Secrets

To update a secret:

1. Encrypt the new secret value using the same KMS key
2. Update the `payload` in `data.tf`
3. Run `terraform apply`

### Troubleshooting

**Error: "KMS key not found"**
- Ensure the KMS key alias exists before encrypting secrets
- Use AWS managed keys (`alias/secretsmanager` or `alias/ssm`) for initial encryption

**Error: "Access denied"**
- Verify your AWS credentials have the required permissions
- Check the KMS key policy allows your IAM user/role

**Error: "Invalid ciphertext"**
- Ensure the secret was encrypted with the correct KMS key
- Verify the base64 encoding is correct

## Cleanup

To destroy all created resources:

```bash
terraform destroy
```

**Warning**: This will permanently delete:
- The KMS key and alias
- The Secrets Manager secret
- The SSM parameter

Make sure to backup any important data before destroying.

## File Structure

```
aws-secret-encryption/
├── readme.md              # This documentation
├── backend.tf            # Terraform backend and provider configuration
├── kms.tf                # KMS key and alias resources
├── data.tf               # Data sources for KMS decryption
├── secretmanager.tf      # AWS Secrets Manager resources
└── ssm.tf                # AWS SSM Parameter Store resources
```

## Additional Resources

- [AWS KMS Documentation](https://docs.aws.amazon.com/kms/)
- [AWS Secrets Manager Documentation](https://docs.aws.amazon.com/secretsmanager/)
- [AWS Systems Manager Parameter Store](https://docs.aws.amazon.com/systems-manager/latest/userguide/systems-manager-parameter-store.html)
- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)


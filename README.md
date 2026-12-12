# Terraform: a private S3 bucket and one Lambda function

Terraform that provisions a small, self-contained AWS setup: one private S3
bucket with safe defaults, and one Lambda function that can read its name. It is
written to be planned safely and never applied by a pipeline.

## What it creates

- An S3 bucket that is private, encrypted (SSE-S3), versioned, with ACLs
  disabled, old versions expired after 30 days and incomplete multipart uploads
  aborted after 7 days.
- A Lambda function (Python 3.12, 128 MB, 5 second timeout) with an IAM role
  that can only write its own logs.
- A CloudWatch log group with 14 day retention, created by Terraform so the
  retention is set from the first log line instead of never expiring.

## What it costs

Nothing unless you apply it, and the plan workflow never applies anything.
If you do apply it: the bucket is a few cents a month for small files, and the
Lambda sits inside the AWS free tier (1 million requests and 400,000 GB-seconds
per month). Set `log_retention_days = 1` if you want to be strict about it.
`terraform destroy` removes everything.

## Use it

```bash
cp terraform.tfvars.example terraform.tfvars   # then edit bucket_name
terraform init
terraform fmt -recursive
terraform validate
terraform plan      # read this before applying anything
terraform apply     # only if you mean it
terraform destroy   # when you are done
```

The bucket name has to be globally unique, which is why it is a required
variable rather than a hard-coded string.

## Variables

| Name | Default | Notes |
| --- | --- | --- |
| `aws_region` | `eu-central-1` | Any region |
| `project_name` | `notes-api` | Prefix for every resource name |
| `environment` | `dev` | `dev`, `staging` or `prod` |
| `bucket_name` | none, required | Globally unique, 3 to 63 characters |
| `lambda_memory_mb` | `128` | 128 to 1024 |
| `log_retention_days` | `14` | One of 1, 3, 5, 7, 14, 30, 60, 90 |

Every variable has a validation rule, so a typo fails at plan time with a clear
message instead of halfway through an apply.

## Outputs

`bucket_name`, `bucket_arn`, `lambda_function_name`, `lambda_function_arn`,
`lambda_log_group`.

## The pipeline: format, validate, plan only

`.github/workflows/terraform-plan.yml` runs on pull requests and on `main`:

1. `terraform fmt -check -recursive` fails the run if the code is not formatted.
2. `terraform init -backend=false` then `terraform validate` check the
   configuration without touching AWS or needing credentials.
3. A separate `plan` job runs only when the repository sets the variable
   `AWS_PLAN_ENABLED` to `true` and has `AWS_PLAN_ROLE_ARN` in its secrets. It
   assumes that role through GitHub's OIDC provider, so there is no long-lived
   access key stored anywhere, and it runs `plan` only.

There is no `apply` step anywhere in the pipeline. Applying is a deliberate,
manual decision.

## No credentials in the repository

No access keys, no `.tfvars` with account IDs, no state file. `.gitignore`
covers `terraform.tfvars`, `*.tfstate`, `*.tfplan`, `.terraform/` and the local
`.build/` directory. The example variables file holds placeholders only.

State is local for this demo. A real project would use a remote backend with
locking, for example an S3 bucket plus DynamoDB table.

## Layout

```
versions.tf      Terraform and provider versions
main.tf          provider, naming and default tags
s3.tf            the bucket and its defaults
lambda.tf        the function, its role and log group
variables.tf     inputs, each with a validation rule
outputs.tf       what you need afterwards
lambda/handler.py
.github/workflows/terraform-plan.yml
```

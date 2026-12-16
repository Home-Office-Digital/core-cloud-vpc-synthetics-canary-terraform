VPC Connectivity Terraform Module
This Terraform module deploys CloudWatch Synthetics canary in a source VPC to test connectivity.

🚀 Features

- Deploys a CloudWatch Synthetics canary in a source VPC
- Canary tests connectivity to destination EC2 instances using private IPs
- Supports allowed and denied port scanning

### Prerequisites
Before using this module, ensure you have the following:

- AWS credentials configured.
- Terraform installed.
- A working knowledge of Terraform.
- An `aws` provider alias named `untagged`, configured by the caller **without** `default_tags`.

### Provider alias `aws.untagged`

The module uploads two zip files with `aws_s3_object` (the canary script and the Slack forwarder). S3 objects accept at most 10 tags, which is fewer than a typical org-wide `default_tags` set, so these objects use `provider = aws.untagged`. The module sets no tags on them.

The caller must configure that alias, for example in the generated `provider.tf`:

```hcl
provider "aws" {
  default_tags {
    tags = local.tags
  }
  region = "eu-west-2"
}

provider "aws" {
  alias  = "untagged"
  region = "eu-west-2"
}
```

When the module is called directly (not as a Terragrunt root), pass it with `providers = { aws.untagged = aws.untagged }`.

## Getting Started

1. **Define the Module**

Initially, it's essential to define a Terraform module, which is organized as a distinct directory encompassing Terraform configuration files. Within this module directory, input variables and output values must be defined in the variables.tf and outputs.tf files, respectively. The following illustrates an example directory structure:


```plaintext
synthetics/
|-- main.tf
|-- variables.tf
|-- outputs.tf
```


2. **Define Input Variables**

Inside the `variables.tf` or in `*.tfvars` file, you should define values for the variables that the module requires.

3. **Use the Module in Your Main Configuration**
In your main Terraform configuration file (e.g., main.tf), you can use the module. Specify the source of the module, and version, For Example

```hcl
module "vpc_connectivity_canary" {
  source = "./modules/canary"

  region             = var.region
  bucket_name        = "vpc-connectivity-canary-bucket"
  environment        = "dev"
  subnet_ids         = var.subnet_ids
  security_group_ids = var.security_group_ids

  target_ips         = var.target_ips
  allowed_ports      = var.allowed_ports
  denied_ports       = var.denied_ports
}
```

4. **Output Values**

Inside the `outputs.tf` file of the module, you can define output values that can be referenced in the main configuration. For example:

```hcl
output "canary_role_arn" {
  value = aws_iam_role.canary_role.arn
}
```

## Usage

```hcl
module "vpc_connectivity_canary" {
  source = "./modules/canary"

  region            = "eu-west-2"
  bucket_name       = "vpc-connectivity-canary-bucket"
  environment       = "dev"
  subnet_ids        = ["subnet-0123456789abcdef0"]
  security_group_ids = ["sg-0123456789abcdef0"]

  target_ips        = ["10.0.1.10", "10.0.2.20"]
  allowed_ports     = ["443", "80"]
  denied_ports      = ["22", "3306"]
}
```

## CI Artifact Packaging

This module packages both runtime artifacts during Terraform execution:

- Canary script archive (`connectivity_check.js.zip`)
- Slack forwarder Lambda archive (`slack_forwarder.zip`)

To keep CI runs reliable when `plan` and `apply` happen in different jobs or containers, the Terraform resources use inline content/S3-backed code paths instead of reading prebuilt local ZIP files at apply time.

This avoids errors such as:

- `open ./connectivity_check.js.zip: no such file or directory`
- `open ./slack_forwarder.zip: no such file or directory`

If you run locally, no manual ZIP build step is required.

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      # The caller must configure an `aws` provider alias "untagged" with no
      # default_tags. It is used for aws_s3_object, which allows max 10 tags.
      configuration_aliases = [aws.untagged]
    }
  }
}

# collect accunt information
data "aws_caller_identity" "this_account" {}
data "aws_region" "this_region" {}
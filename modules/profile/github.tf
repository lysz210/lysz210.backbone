resource "github_repository" "lysz210_profile" {
  name        = var.github_repo
  description = "Profile Module for lysz210.me"
  auto_init   = true
}

resource "github_branch" "develop" {
  repository = github_repository.lysz210_profile.name
  branch     = "develop"
  depends_on = [github_repository.lysz210_profile]
}
resource "github_branch_default" "default_branch" {
  repository = github_repository.lysz210_profile.name
  branch     = github_branch.develop.branch
}

data "aws_region" "current" {}

resource "github_actions_variable" "s3_bucket_region" {
  repository    = github_repository.lysz210_profile.name
  variable_name = "AWS_REGION"
  value         = data.aws_region.current.region
}
resource "github_actions_variable" "iam_role_arn" {
  repository    = github_repository.lysz210_profile.name
  variable_name = "AWS_ROLE_ARN"
  value         = aws_iam_role.github_actions_role.arn
}

resource "github_actions_variable" "s3_bucket" {
  repository    = github_repository.lysz210_profile.name
  variable_name = "S3_BUCKET_NAME"
  value         = aws_s3_bucket.lysz210_profile_storage.id
}

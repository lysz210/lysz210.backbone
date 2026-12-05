resource "github_repository" "lysz210_cv" {
  name        = var.github_repo
  description = "Curriculum Vitae Application"
  auto_init   = true
}

resource "github_branch" "develop" {
  repository = github_repository.lysz210_cv.name
  branch     = "develop"
  depends_on = [github_repository.lysz210_cv]
}
resource "github_branch_default" "default_branch" {
  repository = github_repository.lysz210_cv.name
  branch     = github_branch.develop.branch
}

data "aws_region" "current" {}

resource "github_actions_variable" "s3_bucket_region" {
  repository    = github_repository.lysz210_cv.name
  variable_name = "AWS_REGION"
  value         = data.aws_region.current.region
}

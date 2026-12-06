resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = ["sts.amazonaws.com"]

  # Fingerprint per GitHub (standard)
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1", "1c58a3a8518e8759bf075b76b750d4f2df264fcd"]
}

module "lysz210_host" {
  source = "./modules/host"

  app_name     = "lysz210_host"
  github_owner = "lysz210"
  github_repo  = "lysz210.host"
  aws_oidc_arn = aws_iam_openid_connect_provider.github.arn
}

module "lysz210_cv" {
  source = "./modules/cv"

  app_name     = "cv"
  github_owner = "lysz210"
  github_repo  = "lysz210.cv"
  aws_oidc_arn = aws_iam_openid_connect_provider.github.arn
}

module "lysz210_profile" {
  source = "./modules/profile"

  app_name     = "profile"
  github_owner = "lysz210"
  github_repo  = "lysz210.profile"
  aws_oidc_arn = aws_iam_openid_connect_provider.github.arn
}

locals {
  apps = {
    host    = module.lysz210_host
    cv      = module.lysz210_cv
    profile = module.lysz210_profile
  }
  mf_remotes_prefix = "/remotes"
}
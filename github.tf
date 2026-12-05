moved {
  from = module.lysz210_host.github_actions_variable.cloudfront_id
  to   = github_actions_variable.host_cloudfront_id
}

resource "github_actions_variable" "host_cloudfront_id" {
  repository    = module.lysz210_host.repo_name
  variable_name = "CLOUDFRONT_DISTRIBUTION_ID"
  value         = aws_cloudfront_distribution.lysz210_host_distribution.id
}
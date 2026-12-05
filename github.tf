
resource "github_actions_variable" "cloudfront_id" {
  for_each      = local.apps
  repository    = each.value.repo_name
  variable_name = "CLOUDFRONT_DISTRIBUTION_ID"
  value         = aws_cloudfront_distribution.lysz210_host_distribution.id
}

resource "github_actions_variable" "website_base_url" {
  for_each      = local.apps
  repository    = each.value.repo_name
  variable_name = "WEBSITE_BASE_URL"
  value         = local.website_base_url
}

resource "github_actions_variable" "mf_remote_prefix_url" {
  for_each      = local.apps
  repository    = each.value.repo_name
  variable_name = "MF_REMOTES_PATH_PREFIX"
  value         = local.mf_remotes_prefix
}
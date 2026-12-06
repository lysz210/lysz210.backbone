output "app_name" {
  value = var.app_name
}

output "mf_type" {
  value = "module"
}

output "repo_name" {
  value = github_repository.lysz210_cv.name
}

output "repo_url" {
  value = github_repository.lysz210_cv.html_url
}

output "repo_ssh" {
  value = github_repository.lysz210_cv.ssh_clone_url
}

output "s3_bucket_name" {
  value = aws_s3_bucket.lysz210_cv_storage.id
}

output "s3_bucket_arn" {
  value = aws_s3_bucket.lysz210_cv_storage.arn
}

output "s3_bucket_regional_domain_name" {
  value = aws_s3_bucket.lysz210_cv_storage.bucket_regional_domain_name
}

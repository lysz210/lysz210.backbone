variable "app_name" {
  description = "The name of the application."
  type        = string
}

variable "github_owner" {
  description = "The GitHub owner for the application."
  type        = string
}

variable "github_repo" {
  description = "The GitHub repo name"
  type        = string
}

variable "aws_oidc_arn" {
  description = "The ARN of the AWS OIDC Provider for GitHub Actions."
  type        = string
}

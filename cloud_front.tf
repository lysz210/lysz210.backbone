moved {
  from = aws_s3_bucket_policy.allow_cloudfront_host
  to   = aws_s3_bucket_policy.allow_cloudfront["host"]
}

# --- Relocated Edge Resources ---
locals {
  static_paths = [
    "/favicon.ico",
    "/_nuxt/*"
  ]
}

data "aws_cloudfront_cache_policy" "optimized" {
  name = "Managed-CachingOptimized"
}

resource "aws_cloudfront_origin_access_control" "lysz210_host_oac" {
  name                              = "lysz210-host-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_function" "rewrite_uri" {
  name    = "rewrite-uri"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = <<EOF
function handler(event) {
    var request = event.request;
    var uri = request.uri;
    
    // Se l'URI non ha estensione (es. non è .js, .css, .png), aggiungi index.html
    if (!uri.includes('.')) {
        if (uri.endsWith('/')) {
            request.uri += 'index.html';
        } else {
            request.uri += '/index.html';
        }
    }
    
    return request;
}
EOF
}

resource "aws_cloudfront_function" "strip_remote_prefix" {
  name    = "strip-remote-prefix"
  runtime = "cloudfront-js-2.0"
  comment = "Strips /remotes/<module> so remote S3 buckets stay flat"
  publish = true

  code = <<-EOT
    function handler(event) {
      var request = event.request;
      // Strips "/remotes/<module>" from "/remotes/<module>/remoteEntry.js" -> "/remoteEntry.js"
      request.uri = request.uri.replace(/^\/remotes\/[^\/]+/, '');
      if (request.uri === '' || request.uri === '/') {
        request.uri = '/index.html';
      }
      return request;
    }
  EOT
}

resource "aws_cloudfront_distribution" "lysz210_host_distribution" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  aliases             = ["lysz210.me"]

  origin {
    domain_name              = module.lysz210_host.s3_bucket_regional_domain_name
    origin_id                = "S3-Lysz210-Host"
    origin_access_control_id = aws_cloudfront_origin_access_control.lysz210_host_oac.id
  }

  dynamic "origin" {
    for_each = {
      for key, app in local.apps : key => app
      if app.mf_type == "module"
    }
    content {
      domain_name              = origin.value.s3_bucket_regional_domain_name
      origin_id                = "S3-Lysz210-${title(origin.value.app_name)}"
      origin_access_control_id = aws_cloudfront_origin_access_control.lysz210_host_oac.id
    }
  }

  dynamic "ordered_cache_behavior" {
    for_each = {
      for key, app in local.apps : key => app
      if app.mf_type == "module"
    }

    content {
      path_pattern           = "${local.mf_remotes_prefix}/${ordered_cache_behavior.value.app_name}/*"
      target_origin_id       = "S3-Lysz210-${title(ordered_cache_behavior.value.app_name)}"
      viewer_protocol_policy = "redirect-to-https"
      allowed_methods        = ["GET", "HEAD", "OPTIONS"]
      cached_methods         = ["GET", "HEAD"]
      cache_policy_id        = data.aws_cloudfront_cache_policy.optimized.id

      function_association {
        event_type   = "viewer-request"
        function_arn = aws_cloudfront_function.strip_remote_prefix.arn
      }
    }
  }

  dynamic "ordered_cache_behavior" {
    for_each = local.static_paths
    content {
      path_pattern     = ordered_cache_behavior.value
      target_origin_id = "S3-Lysz210-Host"

      allowed_methods = ["GET", "HEAD"]
      cached_methods  = ["GET", "HEAD"]

      viewer_protocol_policy = "redirect-to-https"
      cache_policy_id        = data.aws_cloudfront_cache_policy.optimized.id
    }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-Lysz210-Host"

    forwarded_values {
      query_string = false
      cookies { forward = "none" }
    }

    viewer_protocol_policy = "redirect-to-https"
    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.rewrite_uri.arn
    }
  }

  custom_error_response {
    error_code         = 403
    response_code      = 200
    response_page_path = "/index.html"
  }

  custom_error_response {
    error_code         = 404
    response_code      = 200
    response_page_path = "/index.html"
  }

  restrictions {
    geo_restriction { restriction_type = "none" }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate.wildcard.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

resource "aws_s3_bucket_policy" "allow_cloudfront" {
  for_each = local.apps

  bucket = each.value.s3_bucket_name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowCloudFrontServicePrincipalReadOnly"
      Effect    = "Allow"
      Principal = { Service = "cloudfront.amazonaws.com" }
      Action    = "s3:GetObject"
      Resource  = "${each.value.s3_bucket_arn}/*"
      Condition = {
        StringEquals = {
          "AWS:SourceArn" = aws_cloudfront_distribution.lysz210_host_distribution.arn
        }
      }
    }]
  })
}

resource "aws_route53_record" "lysz210_host_alias" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "lysz210.me"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.lysz210_host_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.lysz210_host_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}

locals {
  website_base_url = "https://${aws_route53_record.lysz210_host_alias.name}"
}
#
# AWS WAF definition for the Pet API
#
# Terraform and Provider Configuration


variable "rate_limit" {
  description = "Rate limit per IP address (ub rate window)"
  type        = number
  default     = 10
}
variable "rate_limit_window_sec" {
  description = "Rate window in seconds for rate limiting"
  type        = number
  default     = 60
}


# WAF Web ACL with Rate Limiting
resource "aws_wafv2_web_acl" "api_protection" {
  name        = "${aws_api_gateway_rest_api.pet_api.name}-waf"
  description = "WAF Web ACL for API Gateway with rate limiting"
  scope       = "REGIONAL" # Use "CLOUDFRONT" for CloudFront distributions

  # Default action - allow requests that don't match any rules
  default_action {
    allow {}
  }

  # Rate limiting rule based on IP address
  rule {
    name     = "rate-limit-per-ip"
    priority = 1

    # Block action when rate limit is exceeded
    action {
      block {
        custom_response {
          response_code            = 429
          custom_response_body_key = "rate_limit_exceeded"
        }
      }
    }

    statement {
      rate_based_statement {
        limit              = var.rate_limit
        aggregate_key_type = "IP"
        evaluation_window_sec = var.rate_limit_window_sec
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "RateLimitPerIP"
      sampled_requests_enabled   = true
    }
  }

  # Additional rule: Block known bad IPs (optional)
  rule {
    name     = "block-bad-ips"
    priority = 2

    action {
      block {}
    }

    statement {
      ip_set_reference_statement {
        arn = aws_wafv2_ip_set.blocked_ips.arn
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "BlockedIPs"
      sampled_requests_enabled   = true
    }
  }

  # Rule: AWS Managed Core Rule Set (recommended)
  rule {
    name     = "aws-managed-core-rule-set"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSManagedRulesCommonRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  # Rule: AWS Managed Known Bad Inputs Rule Set
  rule {
    name     = "aws-managed-known-bad-inputs"
    priority = 4

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSManagedRulesKnownBadInputsRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  # Custom response body for rate limit exceeded
  custom_response_body {
    key = "rate_limit_exceeded"
    content = jsonencode({
      error   = "Rate limit exceeded"
      message = "Too many requests from your IP address. Please try again later."
      code    = 429
    })
    content_type = "APPLICATION_JSON"
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${aws_api_gateway_rest_api.pet_api.name}-WAF"
    sampled_requests_enabled   = true
  }
}

# IP Set for blocked IPs (optional)
resource "aws_wafv2_ip_set" "blocked_ips" {
  name               = "${aws_api_gateway_rest_api.pet_api.name}-blocked-ips"
  description        = "IP addresses to block"
  scope              = "REGIONAL"
  ip_address_version = "IPV4"

  # Add IP addresses or CIDR blocks to block
  addresses = [
  ]
}

#
# Associate WAF Web ACL with API Gateway
resource "aws_wafv2_web_acl_association" "api_gateway" {
  resource_arn = aws_api_gateway_stage.pets_api_stage.arn
  web_acl_arn  = aws_wafv2_web_acl.api_protection.arn
}

# CloudWatch Log Group for WAF
resource "aws_cloudwatch_log_group" "waf_logs" {
  name              = "aws-waf-logs-pets-api"
  retention_in_days = 30
}

# WAF Logging Configuration
resource "aws_wafv2_web_acl_logging_configuration" "pets_waf_logging" {
  resource_arn            = aws_wafv2_web_acl.api_protection.arn
  log_destination_configs = [aws_cloudwatch_log_group.waf_logs.arn]

  logging_filter {
    default_behavior = "KEEP"

    filter {
      behavior = "DROP"

      condition {
        action_condition {
          action = "COUNT"
        }
      }

      requirement = "MEETS_ALL"
    }

    filter {
      behavior = "KEEP"

      condition {
        action_condition {
          action = "ALLOW"
        }
      }

      requirement = "MEETS_ANY"
    }
  }
}

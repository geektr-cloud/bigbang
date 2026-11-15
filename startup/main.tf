terraform {
  cloud {
    organization = "geektr-cloud-bigbang"
    workspaces { name = "startup" }
  }

  required_providers {
    mgcl = {
      source  = "registry.terraform.io/geektr-cloud/mgcl"
      version = "~> 0.2"
    }
  }
}

ephemeral "mgcl_secret" "bigbang" {
  name = "bigbang"
  lifecycle {
    postcondition {
      condition     = length(self.values.infra_id) > 0
      error_message = "Ensure bigbang/infra_id"
    }
    postcondition {
      condition     = length(self.values.base_domain) > 0
      error_message = "Ensure bigbang/base_domain"
    }
  }
}

ephemeral "mgcl_secret" "cloudflare" {
  name = "cloudflare"
  lifecycle {
    postcondition {
      condition     = length(self.values.email) > 0
      error_message = "Ensure cloudflare/email"
    }
    postcondition {
      condition     = length(self.values.account_id) > 0
      error_message = "Ensure cloudflare/account_id"
    }
    postcondition {
      condition     = length(self.values.api_key) > 0
      error_message = "Ensure cloudflare/api_key"
    }
  }
}

ephemeral "mgcl_secret" "aliyun" {
  name = "aliyun"
  lifecycle {
    postcondition {
      condition     = length(self.values.region) > 0
      error_message = "Ensure aliyun/region"
    }
    postcondition {
      condition     = length(self.values.access_key) > 0
      error_message = "Ensure aliyun/access_key"
    }
    postcondition {
      condition     = length(self.values.secret_key) > 0
      error_message = "Ensure aliyun/secret_key"
    }
  }
}

output "bootstrap_successed" { value = true }

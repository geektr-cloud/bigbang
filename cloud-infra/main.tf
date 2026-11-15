terraform {
  cloud {
    organization = "geektr-cloud-bigbang"
    workspaces { name = "cloud-infra" }
  }

  required_providers {
    alicloud = {
      source  = "aliyun/alicloud"
      version = "~> 1"
    }
    mgcl = {
      source  = "registry.terraform.io/geektr-cloud/mgcl"
      version = "~> 0.2"
    }
  }
}

ephemeral "mgcl_secret" "aliyun" { name = "aliyun" }
provider "alicloud" {
  region     = ephemeral.mgcl_secret.aliyun.values.region
  access_key = ephemeral.mgcl_secret.aliyun.values.access_key
  secret_key = ephemeral.mgcl_secret.aliyun.values.secret_key
}

data "alicloud_account" "this" {}

ephemeral "mgcl_secret" "bigbang" { name = "bigbang" }
resource "alicloud_resource_manager_resource_group" "infra" {
  resource_group_name = provider::mgcl::secret_value("bigbang/infra_id")
  display_name        = "Infrastructure"
}

resource "mgcl_secret_kv" "aliyun_infra" {
  key = "aliyun/infra"
  value = yamlencode({
    region         = provider::mgcl::secret_value("aliyun/region")
    vpc            = alicloud_vpc.infra
    vswitches      = alicloud_vswitch.infra
    resource_group = alicloud_resource_manager_resource_group.infra
  })
  ephemeral_mark = false
}

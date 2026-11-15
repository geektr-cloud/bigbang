resource "alicloud_log_project" "infra" { project_name = provider::mgcl::secret_value("bigbang/infra_id") }

resource "alicloud_ecs_key_pair" "keys" {
  for_each = provider::mgcl::secret_value("authorized_keys/*")

  key_pair_name     = each.key
  public_key        = each.value
  resource_group_id = alicloud_resource_manager_resource_group.infra.id
}

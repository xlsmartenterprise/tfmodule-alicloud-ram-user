# Group users by group for membership
locals {
  group_memberships = {
    for group_key, group in var.groups : group.name => [
      for user_key, user in var.users : user.name
      if user.group == group_key
    ]
  }
}

# Create Group Memberships
resource "alicloud_ram_group_membership" "this" {
  for_each = {
    for group_name, users in local.group_memberships : group_name => users
    if length(users) > 0
  }

  group_name = each.key
  user_names = each.value

  depends_on = [
    alicloud_ram_group.this,
    alicloud_ram_user.this
  ]
}

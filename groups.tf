# Create RAM Groups
resource "alicloud_ram_group" "this" {
  for_each = var.groups

  group_name = each.value.name
  comments   = each.value.comments
  force      = true
}

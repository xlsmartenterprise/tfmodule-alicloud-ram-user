# Create RAM Users
resource "alicloud_ram_user" "this" {
  for_each = var.users

  name         = each.value.name
  display_name = each.value.display_name
  comments     = each.value.comments
  force        = true
}

# Create Login Profiles (only for users with console access)
resource "alicloud_ram_login_profile" "this" {
  for_each = {
    for k, v in var.users : k => v
    if v.enable_console_access == true
  }

  user_name               = alicloud_ram_user.this[each.key].name
  password                = each.value.password
  password_reset_required = each.value.password_reset_required
  mfa_bind_required       = each.value.mfa_bind_required
}

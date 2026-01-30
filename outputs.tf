output "groups" {
  description = "Created RAM groups"
  value = {
    for k, v in alicloud_ram_group.this : k => {
      name = v.name
      id   = v.id
    }
  }
}

output "users" {
  description = "Created RAM users"
  value = {
    for k, v in alicloud_ram_user.this : k => {
      name                  = v.name
      id                    = v.id
      enable_console_access = var.users[k].enable_console_access
    }
  }
}

output "custom_policies" {
  description = "Created custom policies"
  value = {
    for k, v in alicloud_ram_policy.custom : k => {
      name = v.policy_name
      id   = v.id
    }
  }
}

output "network_admin_inline_policy" {
  description = "NetworkAdmin inline policy (if created)"
  value = var.create_network_admin_inline_policy ? {
    name = alicloud_ram_policy.network_admin_inline[0].policy_name
    id   = alicloud_ram_policy.network_admin_inline[0].id
  } : null
}

output "group_memberships" {
  description = "Group membership assignments"
  value       = local.group_memberships
}

output "group_policy_attachments" {
  description = "Summary of group policy attachments"
  value = {
    for group_key, group in var.groups : group.name => [
      for policy in group.policies : policy.name
    ]
  }
}

output "users_with_console_access" {
  description = "List of users with console access enabled"
  value = [
    for k, v in var.users : v.name
    if v.enable_console_access == true
  ]
}

output "users_without_console_access" {
  description = "List of users without console access (API/SDK only)"
  value = [
    for k, v in var.users : v.name
    if v.enable_console_access == false
  ]
}

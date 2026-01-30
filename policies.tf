# Create Custom Policies
resource "alicloud_ram_policy" "custom" {
  for_each = var.custom_policies

  policy_name     = each.value.name
  policy_document = each.value.policy_document
  description     = each.value.description
  force           = true
}

# Network Admin Inline Policy (if enabled)
resource "alicloud_ram_policy" "network_admin_inline" {
  count = var.create_network_admin_inline_policy ? 1 : 0

  policy_name     = "NetworkAdmin-InlinePolicy"
  policy_document = var.network_admin_inline_policy_document != "" ? var.network_admin_inline_policy_document : <<-EOF
  {
    "Version": "1",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": "ecs:*SecurityGroup*",
        "Resource": "*"
      }
    ]
  }
  EOF
  description     = "Custom inline policy for Network Administrators"
  force           = true
}

# Attach Policies to Groups
resource "alicloud_ram_group_policy_attachment" "this" {
  for_each = {
    for item in flatten([
      for group_key, group in var.groups : [
        for policy in group.policies : {
          key         = "${group_key}-${policy.name}"
          group_name  = group.name
          policy_name = policy.name
          policy_type = policy.type
        }
      ]
    ]) : item.key => item
  }

  policy_name = each.value.policy_name
  policy_type = each.value.policy_type
  group_name  = alicloud_ram_group.this[split("-", each.key)[0]].name

  depends_on = [
    alicloud_ram_policy.custom,
    alicloud_ram_policy.network_admin_inline
  ]
}

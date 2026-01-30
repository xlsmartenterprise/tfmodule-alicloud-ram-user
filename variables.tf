variable "groups" {
  description = "Map of RAM groups to create"
  type = map(object({
    name     = string
    comments = string
    policies = list(object({
      name = string
      type = string
    }))
  }))
  default = {}
}

variable "users" {
  description = "Map of RAM users to create"
  type = map(object({
    name                    = string
    display_name            = string
    comments                = string
    group                   = string
    enable_console_access   = optional(bool, true)
    password                = optional(string, "")
    password_reset_required = optional(bool, true)
    mfa_bind_required       = optional(bool, false)
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.users :
      v.enable_console_access == false || (v.enable_console_access == true && v.password != "")
    ])
    error_message = "Password is required when enable_console_access is true."
  }
}

variable "custom_policies" {
  description = "Map of custom RAM policies to create"
  type = map(object({
    name            = string
    policy_document = string
    description     = string
  }))
  default = {}
}

variable "create_network_admin_inline_policy" {
  description = "Whether to create NetworkAdmin inline policy"
  type        = bool
  default     = true
}

variable "network_admin_inline_policy_document" {
  description = "Policy document for NetworkAdmin inline policy"
  type        = string
  default     = ""
}

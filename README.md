# tfmodule-alicloud-ram-user

Terraform module for managing Alibaba Cloud RAM (Resource Access Management) Users, Groups, Policies, and their relationships. This module provides a comprehensive solution for IAM management including user creation with optional console access, group management, policy attachments, and group memberships.

## Features

- **RAM User Management**: Create RAM users with or without console access
- **Console Access Control**: Optional login profiles for console access
- **API-Only Users**: Create users for programmatic access only (no console login)
- **Group Management**: Create RAM groups and manage group memberships
- **Policy Management**: Support for both System and Custom policies
- **Group Policy Attachments**: Attach multiple policies to groups
- **Login Profile Configuration**: Configure password requirements and MFA settings for console users
- **Network Admin Policy**: Optional built-in NetworkAdmin inline policy
- **Flexible Architecture**: Map-based configuration for easy management

## Usage

### Basic Example
```hcl
module "ram_users" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-ram-user"

  groups = {
    developers = {
      name     = "Developers"
      comments = "Development team members"
      policies = [
        {
          name = "AliyunECSReadOnlyAccess"
          type = "System"
        }
      ]
    }
  }

  users = {
    john_doe = {
      name                    = "john.doe"
      display_name            = "John Doe"
      comments                = "Backend Developer"
      group                   = "developers"
      enable_console_access   = true
      password                = "SecureP@ssw0rd123!"
      password_reset_required = true
      mfa_bind_required       = false
    }
  }
}
```

### API-Only Users (Without Console Access)
```hcl
module "ram_api_users" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-ram-user"

  groups = {
    api_services = {
      name     = "APIServices"
      comments = "Service accounts for API access"
      policies = [
        {
          name = "AliyunECSFullAccess"
          type = "System"
        },
        {
          name = "AliyunOSSFullAccess"
          type = "System"
        }
      ]
    }
  }

  users = {
    backend_service = {
      name                  = "backend-service-account"
      display_name          = "Backend Service Account"
      comments              = "Service account for backend API"
      group                 = "api_services"
      enable_console_access = false  # No console login
    }
    monitoring_service = {
      name                  = "monitoring-service"
      display_name          = "Monitoring Service"
      comments              = "Service account for monitoring tools"
      group                 = "api_services"
      enable_console_access = false  # No console login
    }
  }
}
```

### Mixed Users (Console and API-Only)
```hcl
module "ram_users_mixed" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-ram-user"

  groups = {
    operations = {
      name     = "Operations"
      comments = "Operations team and automation accounts"
      policies = [
        {
          name = "AliyunECSFullAccess"
          type = "System"
        },
        {
          name = "AliyunVPCFullAccess"
          type = "System"
        }
      ]
    }
  }

  users = {
    # Human user with console access
    ops_engineer = {
      name                    = "ops.engineer"
      display_name            = "Operations Engineer"
      comments                = "Senior Operations Engineer"
      group                   = "operations"
      enable_console_access   = true
      password                = "OpsSecure@2024!"
      password_reset_required = true
      mfa_bind_required       = true
    }
    
    # Service account without console access
    automation_bot = {
      name                  = "automation-bot"
      display_name          = "Automation Bot"
      comments              = "Automation service account"
      group                 = "operations"
      enable_console_access = false  # API/SDK access only
    }
    
    # CI/CD service account
    cicd_deployer = {
      name                  = "cicd-deployer"
      display_name          = "CI/CD Deployment Account"
      comments              = "Service account for CI/CD pipeline"
      group                 = "operations"
      enable_console_access = false  # API/SDK access only
    }
  }
}
```

### Production Example with Multiple Groups and Custom Policies
```hcl
module "ram_users_production" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-ram-user"

  groups = {
    network_admins = {
      name     = "NetworkAdmins"
      comments = "Network infrastructure administrators"
      policies = [
        {
          name = "AliyunVPCFullAccess"
          type = "System"
        },
        {
          name = "NetworkAdmin-InlinePolicy"
          type = "Custom"
        }
      ]
    }
    developers = {
      name     = "Developers"
      comments = "Application developers"
      policies = [
        {
          name = "AliyunECSReadOnlyAccess"
          type = "System"
        },
        {
          name = "DeveloperCustomPolicy"
          type = "Custom"
        }
      ]
    }
    service_accounts = {
      name     = "ServiceAccounts"
      comments = "Automated service accounts"
      policies = [
        {
          name = "AliyunECSFullAccess"
          type = "System"
        },
        {
          name = "AliyunOSSFullAccess"
          type = "System"
        }
      ]
    }
  }

  users = {
    # Console users
    network_admin_1 = {
      name                    = "network.admin1"
      display_name            = "Alice Johnson"
      comments                = "Senior Network Administrator"
      group                   = "network_admins"
      enable_console_access   = true
      password                = "NetworkSecure@2024!"
      password_reset_required = true
      mfa_bind_required       = true
    }
    developer_1 = {
      name                    = "dev.john"
      display_name            = "John Developer"
      comments                = "Backend Developer"
      group                   = "developers"
      enable_console_access   = true
      password                = "DevPass@2024!"
      password_reset_required = true
      mfa_bind_required       = false
    }
    
    # API-only service accounts
    app_backend = {
      name                  = "app-backend-service"
      display_name          = "Application Backend"
      comments              = "Backend application service account"
      group                 = "service_accounts"
      enable_console_access = false
    }
    data_sync = {
      name                  = "data-sync-service"
      display_name          = "Data Sync Service"
      comments              = "Data synchronization service"
      group                 = "service_accounts"
      enable_console_access = false
    }
  }

  custom_policies = {
    developer_policy = {
      name        = "DeveloperCustomPolicy"
      description = "Custom policy for developers with limited ECS operations"
      policy_document = jsonencode({
        Version = "1"
        Statement = [
          {
            Effect = "Allow"
            Action = [
              "ecs:DescribeInstances",
              "ecs:StartInstance",
              "ecs:StopInstance",
              "ecs:RebootInstance"
            ]
            Resource = "*"
          }
        ]
      })
    }
  }

  create_network_admin_inline_policy = true
}
```

### Terraform/Ansible Service Accounts Example
```hcl
module "ram_automation_accounts" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-ram-user"

  groups = {
    automation = {
      name     = "AutomationAccounts"
      comments = "Infrastructure automation service accounts"
      policies = [
        {
          name = "AdministratorAccess"
          type = "System"
        }
      ]
    }
  }

  users = {
    terraform_deployer = {
      name                  = "terraform-deployer"
      display_name          = "Terraform Deployment Account"
      comments              = "Service account for Terraform infrastructure deployment"
      group                 = "automation"
      enable_console_access = false  # API/SDK only
    }
    ansible_provisioner = {
      name                  = "ansible-provisioner"
      display_name          = "Ansible Provisioning Account"
      comments              = "Service account for Ansible configuration management"
      group                 = "automation"
      enable_console_access = false  # API/SDK only
    }
    github_actions = {
      name                  = "github-actions-ci"
      display_name          = "GitHub Actions CI/CD"
      comments              = "Service account for GitHub Actions workflows"
      group                 = "automation"
      enable_console_access = false  # API/SDK only
    }
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| groups | Map of RAM groups to create | <pre>map(object({<br>  name     = string<br>  comments = string<br>  policies = list(object({<br>    name = string<br>    type = string<br>  }))<br>}))</pre> | `{}` | no |
| users | Map of RAM users to create | <pre>map(object({<br>  name                    = string<br>  display_name            = string<br>  comments                = string<br>  group                   = string<br>  enable_console_access   = optional(bool, true)<br>  password                = optional(string, "")<br>  password_reset_required = optional(bool, true)<br>  mfa_bind_required       = optional(bool, false)<br>}))</pre> | `{}` | no |
| custom_policies | Map of custom RAM policies to create | <pre>map(object({<br>  name            = string<br>  policy_document = string<br>  description     = string<br>}))</pre> | `{}` | no |
| create_network_admin_inline_policy | Whether to create NetworkAdmin inline policy | `bool` | `true` | no |
| network_admin_inline_policy_document | Policy document for NetworkAdmin inline policy | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| groups | Created RAM groups with their names and IDs |
| users | Created RAM users with their names, IDs, and console access status |
| custom_policies | Created custom policies with their names and IDs |
| network_admin_inline_policy | NetworkAdmin inline policy details (if created) |
| group_memberships | Group membership assignments showing which users belong to which groups |
| group_policy_attachments | Summary of policy attachments for each group |
| users_with_console_access | List of users with console access enabled |
| users_without_console_access | List of users without console access (API/SDK only) |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| alicloud | >= 1.210.0 |

## Notes

### Console Access vs API-Only Access

- **Console Access Users** (`enable_console_access = true`):
  - Can login to Alibaba Cloud Console
  - Require password configuration
  - Support password reset and MFA requirements
  - Suitable for human administrators and operators

- **API-Only Users** (`enable_console_access = false`):
  - Cannot login to Alibaba Cloud Console
  - No password required
  - Access via AccessKey/SecretKey only
  - Suitable for service accounts, automation tools, CI/CD pipelines
  - More secure for programmatic access (no password exposure)

### Security Best Practices

- Use **API-only users** for:
  - CI/CD pipelines (Jenkins, GitHub Actions, GitLab CI)
  - Infrastructure as Code tools (Terraform, Pulumi)
  - Configuration management (Ansible, Chef, Puppet)
  - Application service accounts
  - Monitoring and automation tools

- Use **Console access users** for:
  - Human administrators
  - DevOps engineers who need GUI access
  - Users who perform manual operations

### Additional Notes

- **Password Requirements**: Passwords must meet Alibaba Cloud RAM password requirements when `enable_console_access = true`
- **MFA Configuration**: MFA enforcement can be enabled per console user with `mfa_bind_required`
- **Policy Types**: Supports both "System" (Alibaba Cloud managed) and "Custom" (user-defined) policies
- **Group Assignment**: Users are assigned to groups via the `group` field referencing the group key
- **Force Delete**: Resources are created with `force = true` to allow deletion even if dependencies exist
- **AccessKey Management**: After creating API-only users, generate AccessKeys through Alibaba Cloud Console or API

## Changelog

See [CHANGELOG.md](./CHANGELOG.md) for version history and changes.
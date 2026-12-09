variable "netapp_volume_bucket_with_servers" {
  description = <<EOT
Map of netapp_volume_bucket_with_servers, attributes below
Required:
    - name
    - volume_id
    - server (block):
        - certificate_pem (optional)
        - fqdn (required)
        - on_certificate_conflict_action (optional)
Optional:
    - file_system_cifs_username
    - path
    - permissions
    - file_system_nfs_user (block):
        - group_id (required)
        - user_id (required)
    - key_vault (block):
        - certificate_key_vault_uri (required)
        - certificate_name (required)
        - credentials_key_vault_uri (required)
        - credentials_secret_name (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                      = string
    volume_id                 = string
    file_system_cifs_username = optional(string)
    path                      = optional(string)
    permissions               = optional(string)
    server = object({
      certificate_pem                = optional(string)
      fqdn                           = string
      on_certificate_conflict_action = optional(string)
    })
    file_system_nfs_user = optional(object({
      group_id = number
      user_id  = number
    }))
    key_vault = optional(object({
      certificate_key_vault_uri = string
      certificate_name          = string
      credentials_key_vault_uri = string
      credentials_secret_name   = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        (length(v.name) >= 3 && length(v.name) <= 63) && (can(regex("^[a-z0-9.\\-]+$", v.name))) && (can(regex("^[a-z0-9]", v.name))) && (can(regex("[a-z0-9]$", v.name))) && (!can(regex("\\.\\.|\\.\\-|\\-\\.", v.name))) && (!can(regex("^\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}$", v.name)))
      )
    ])
    error_message = "all of: must be between 3 and 63 characters; must contain only lowercase letters, numbers, hyphens or periods; must start with a lowercase letter or number; must end with a lowercase letter or number; must not contain consecutive periods or \".-\" / \"-.\" sequences; must not be formatted as an IPv4 address"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.file_system_nfs_user == null || (v.file_system_nfs_user.group_id >= 0)
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.file_system_nfs_user == null || (v.file_system_nfs_user.user_id >= 0)
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.file_system_cifs_username == null || (length(v.file_system_cifs_username) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.key_vault == null || (length(v.key_vault.certificate_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.key_vault == null || (length(v.key_vault.credentials_secret_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.path == null || ((can(regex("^/", v.path))) && (!can(regex("\\\\", v.path))))
      )
    ])
    error_message = "all of: must be an absolute POSIX-style path starting with \"/\"; must not contain backslashes"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.permissions == null || (contains(["ReadOnly", "ReadWrite"], v.permissions))
      )
    ])
    error_message = "must be one of: ReadOnly, ReadWrite"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        length(v.server.fqdn) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.server.certificate_pem == null || (can(base64decode(v.server.certificate_pem)))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_bucket_with_servers : (
        v.server.on_certificate_conflict_action == null || (contains(["Fail", "Update"], v.server.on_certificate_conflict_action))
      )
    ])
    error_message = "must be one of: Fail, Update"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}


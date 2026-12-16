variable "app_service_certificates" {
  description = <<EOT
Map of app_service_certificates, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - app_service_plan_id
    - key_vault_id
    - key_vault_secret_id
    - password
    - password_key_vault_id (with password_key_vault_secret_name, reads password from Key Vault instead)
    - password_key_vault_secret_name (with password_key_vault_id, reads password from Key Vault instead)
    - pfx_blob
    - pfx_blob_key_vault_id (with pfx_blob_key_vault_secret_name, reads pfx_blob from Key Vault instead)
    - pfx_blob_key_vault_secret_name (with pfx_blob_key_vault_id, reads pfx_blob from Key Vault instead)
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                       = string
    name                           = string
    resource_group_name            = string
    app_service_plan_id            = optional(string)
    key_vault_id                   = optional(string)
    key_vault_secret_id            = optional(string)
    password                       = optional(string)
    password_key_vault_id          = optional(string)
    password_key_vault_secret_name = optional(string)
    pfx_blob                       = optional(string)
    pfx_blob_key_vault_id          = optional(string)
    pfx_blob_key_vault_secret_name = optional(string)
    tags                           = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        (v.password_key_vault_id == null) == (v.password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both password_key_vault_id and password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        (v.pfx_blob_key_vault_id == null) == (v.pfx_blob_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both pfx_blob_key_vault_id and pfx_blob_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        v.pfx_blob == null || (can(base64decode(v.pfx_blob)))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        v.key_vault_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.key_vault_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_certificates : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 6 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}


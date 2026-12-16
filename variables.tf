variable "healthcare_medtech_services" {
  description = <<EOT
Map of healthcare_medtech_services, attributes below
Required:
    - device_mapping_json
    - eventhub_consumer_group_name
    - eventhub_name
    - eventhub_namespace_name
    - location
    - name
    - workspace_id
Optional:
    - tags
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    device_mapping_json          = string
    eventhub_consumer_group_name = string
    eventhub_name                = string
    eventhub_namespace_name      = string
    location                     = string
    name                         = string
    workspace_id                 = string
    tags                         = optional(map(string))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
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
      for k, v in var.healthcare_medtech_services : (
        can(regex("^[0-9a-zA-Z][-0-9a-zA-Z]{1,22}[0-9a-zA-Z]$", v.name))
      )
    ])
    error_message = "The service name must start with a letter or number.  The account name can contain letters, numbers, and dashes. The final character must be a letter or a number. The service name length must be from 3 to 24 characters."
  }
  validation {
    condition = alltrue([
      for k, v in var.healthcare_medtech_services : (
        can(regex("^(/[^/]+/[^/]+)+$", v.workspace_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthcare_medtech_services : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthcare_medtech_services : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.healthcare_medtech_services : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.healthcare_medtech_services : (
        can(regex("^[a-zA-Z][-a-zA-Z0-9]{4,48}[a-zA-Z0-9]$", v.eventhub_namespace_name))
      )
    ])
    error_message = "The namespace name can contain only letters, numbers and hyphens. The namespace must start with a letter, and it must end with a letter or number and be between 6 and 50 characters long."
  }
  validation {
    condition = alltrue([
      for k, v in var.healthcare_medtech_services : (
        can(regex("^[a-zA-Z0-9]([-._a-zA-Z0-9]{0,254}[a-zA-Z0-9])?$", v.eventhub_name))
      )
    ])
    error_message = "The event hub name can contain only letters, numbers, periods (.), hyphens (-),and underscores (_), up to 256 characters, and it must begin and end with a letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.healthcare_medtech_services : (
        can(regex("^[a-zA-Z0-9]([-._a-zA-Z0-9]{0,48}[a-zA-Z0-9])?$", v.eventhub_consumer_group_name))
      )
    ])
    error_message = "The consumer group name can contain only letters, numbers, periods (.), hyphens (-),and underscores (_), up to 50 characters, and it must begin and end with a letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.healthcare_medtech_services : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}


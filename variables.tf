variable "storage_blob_inventory_policies" {
  description = <<EOT
Map of storage_blob_inventory_policies, attributes below
Required:
    - storage_account_id
    - rules (block):
        - filter (optional, block):
            - blob_types (required)
            - exclude_prefixes (optional)
            - include_blob_versions (optional)
            - include_deleted (optional)
            - include_snapshots (optional)
            - prefix_match (optional)
        - format (required)
        - name (required)
        - schedule (required)
        - schema_fields (required)
        - scope (required)
        - storage_container_name (required)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    storage_account_id = string
    rules = list(object({
      filter = optional(object({
        blob_types            = set(string)
        exclude_prefixes      = optional(set(string))
        include_blob_versions = optional(bool)
        include_deleted       = optional(bool)
        include_snapshots     = optional(bool)
        prefix_match          = optional(set(string))
      }))
      format                 = string
      name                   = string
      schedule               = string
      schema_fields          = list(string)
      scope                  = string
      storage_container_name = string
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
      for k, v in var.storage_blob_inventory_policies : (
        length(v.rules) >= 1
      )
    ])
    error_message = "Each rules list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : ((can(regex("^\\$root$|^\\$web$|^[0-9a-z-]+$", item.storage_container_name))) && (length(item.storage_container_name) >= 3 && length(item.storage_container_name) <= 63) && (!can(regex("^-", item.storage_container_name))))])
      )
    ])
    error_message = "all of: only lowercase alphanumeric characters and hyphens allowed; must be between 3 and 63 characters; cannot begin with a hyphen"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : (contains(["Csv", "Parquet"], item.format))])
      )
    ])
    error_message = "must be one of: \"Csv\", \"Parquet\""
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : (contains(["Daily", "Weekly"], item.schedule))])
      )
    ])
    error_message = "must be one of: \"Daily\", \"Weekly\""
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : (contains(["Blob", "Container"], item.scope))])
      )
    ])
    error_message = "must be one of: \"Blob\", \"Container\""
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : (alltrue([for x in item.schema_fields : length(x) > 0]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : (item.filter == null || (alltrue([for x in item.filter.blob_types : contains(["blockBlob", "appendBlob", "pageBlob"], x)])))])
      )
    ])
    error_message = "must be one of: \"blockBlob\", \"appendBlob\", \"pageBlob\""
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : (item.filter == null || (item.filter.prefix_match == null || (alltrue([for x in item.filter.prefix_match : length(x) > 0]))))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_blob_inventory_policies : (
        alltrue([for item in v.rules : (item.filter == null || (item.filter.exclude_prefixes == null || (alltrue([for x in item.filter.exclude_prefixes : length(x) > 0]))))])
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}


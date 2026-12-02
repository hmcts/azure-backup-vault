# ---------------------------------------------------------------------------------------------------------------------
# REQUIRED VARIABLES
# These variables must be set when using this component.
# ---------------------------------------------------------------------------------------------------------------------

variable "resource_group_name" {
  type        = string
  description = "The name of the Resource Group where the Backup Vault should exist."
}

variable "location" {
  type        = string
  description = "The Azure Region where the Backup Vault should exist."
  default     = "uksouth"
}

variable "backup_vaults" {
  description = "Map of backup vault configurations. See https://github.com/hmcts/module-terraform-azurerm-backup-vault for complete module documentation."
  default     = {}
  type = map(object({
    # Vault Configuration
    location                     = optional(string, "uksouth")
    redundancy                   = optional(string, "GeoRedundant")
    datastore_type               = optional(string, "VaultStore")
    immutability                 = optional(string, "Unlocked")
    cross_region_restore_enabled = optional(bool, true)
    soft_delete                  = optional(string, "On")
    retention_duration_in_days   = optional(number, 14)

    # Identity Configuration
    enable_system_assigned_identity = optional(bool, true)
    user_assigned_identity_ids      = optional(list(string), [])

    # Backup Policy Flags
    enable_postgresql_crit4_5_policy = optional(bool, true)
    enable_postgresql_test_policy    = optional(bool, true)
    enable_adls_crit4_5_policy       = optional(bool, false)
    enable_adls_test_policy          = optional(bool, false)
    enable_blob_crit4_5_policy       = optional(bool, false)
    enable_blob_test_policy          = optional(bool, false)

    blob_crit4_5_backup_schedule = optional(string, "R/2026-11-09T02:00:00+00:00/P1D")
    blob_test_backup_schedule    = optional(string, "R/2026-11-09T03:00:00+00:00/P1D")

    # Postgres Crit4/5 Policy Configuration
    crit4_5_backup_schedule            = optional(string, "R/2024-01-07T02:00:00+00:00/P1W")
    crit4_5_timezone                   = optional(string, "UTC")
    crit4_5_default_retention_duration = optional(string, "P56D")
    crit4_5_enable_extended_retention  = optional(bool, true)
    crit4_5_weekly_retention_duration  = optional(string, "P56D")
    crit4_5_monthly_retention_duration = optional(string, "P2M")
    crit4_5_yearly_retention_duration  = optional(string, "P1Y")

    # ADLS Policy Schedules (retention is shared with the crit4_5 / test settings above)
    adls_crit4_5_backup_schedule = optional(string, "R/2026-11-09T02:00:00+00:00/P1D")
    adls_test_backup_schedule    = optional(string, "R/2026-11-09T02:00:00+00:00/P1D")

    # RBAC - Role assignments for the vault's managed identity
    role_assignments = optional(map(object({
      scope                = string
      role_definition_name = string
    })), {})

    # Action groups that receive the vault's built-in Azure Backup alerts
    alert_action_group_ids = optional(list(string), [])
  }))
}

variable "storage_accounts" {
  description = "Map of storage account configurations for vault restorations."
  default     = {}
  type = map(object({
    account_kind                  = optional(string, "StorageV2")
    replication_type              = optional(string, "LRS")
    public_network_access_enabled = optional(bool, true)
    default_action                = optional(string, "Deny")
    ip_rules                      = optional(list(string), [])
    virtual_network_subnets = optional(list(object({
      name                 = string
      virtual_network_name = string
      resource_group_name  = string
    })), [])
    bypass             = optional(list(string), ["AzureServices"])
    backup_vault_key   = optional(string, "cpp-backup-vault")
    endpoint_tenant_id = optional(string)
  }))
}

# ---------------------------------------------------------------------------------------------------------------------
# OPTIONAL VARIABLES - Tags
# ---------------------------------------------------------------------------------------------------------------------

variable "tags" {
  type        = map(string)
  description = "A mapping of tags to assign to the Backup Vault resource."
  default     = {}
}

variable "ado_service_connection_object_id" {
  type        = string
  description = "The object Id of the service connection that will be running the pipeline"
  default     = null
}

variable "storage_account_backup_onboarding_file" {
  type        = string
  description = "Path, relative to this component, of the YAML file listing storage accounts onboarded to the backup vault. No accounts are onboarded when null."
  default     = null
}

# ---------------------------------------------------------------------------------------------------------------------
# OPTIONAL VARIABLES - Common HMCTS Tags
# ---------------------------------------------------------------------------------------------------------------------

variable "namespace" {
  type        = string
  description = "Namespace, which could be an organization name or abbreviation, e.g. 'hmcts' or 'cpp'"
  default     = "cpp"
}

variable "application" {
  type        = string
  description = "Application to which the resource relates"
  default     = "backup"
}

variable "environment" {
  type        = string
  description = "Environment into which resource is deployed (e.g., dev, stg, prd)"
  default     = ""
}

variable "owner" {
  type        = string
  description = "Name of the project or squad within the PDU which manages the resource."
  default     = "platops"
}

variable "costcode" {
  type        = string
  description = "Name of the DWP PRJ number (obtained from the project portfolio in TechNow)"
  default     = ""
}

variable "type" {
  type        = string
  description = "Name of service type"
  default     = "backup"
}

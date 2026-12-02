variable "databricks_workspace_name" {
  description = "Name of the existing Databricks workspace. Bootstrap resolves its numeric ID from the account API."
  type        = string
  default     = "workspace"
}

variable "databricks_workspace_url" {
  description = "Existing Databricks workspace URL, including https://, used by the Domain execution workspace."
  type        = string

  validation {
    condition     = startswith(var.databricks_workspace_url, "https://")
    error_message = "databricks_workspace_url must start with https://."
  }
}

variable "databricks_metastore_name" {
  description = "Optional existing metastore name. When null, bootstrap requires exactly one metastore in the account."
  type        = string
  default     = null
  nullable    = true
}

variable "tfe_organization" {
  description = "HCP Terraform organization slug."
  type        = string
  default     = "vasukinagtech"
}

variable "execution_project_id" {
  description = "Optional HCP Terraform project ID for the Domain execution workspace. Null uses the Default Project."
  type        = string
  default     = null
  nullable    = true
}

variable "domain_execution_workspace_name" {
  description = "HCP Terraform workspace that runs as the Domain SP."
  type        = string
  default     = "domain-execution"
}

variable "tfe_github_app_owner" {
  description = "GitHub user or organization that owns the HCP Terraform GitHub App installation."
  type        = string
  default     = "vasukinagtech"
}

variable "tfe_vcs_repository" {
  description = "GitHub repository connected to the Domain execution workspace."
  type        = string
  default     = "vasukinagtech/tf"
}

variable "tfe_vcs_branch" {
  description = "Branch watched by the Domain execution workspace."
  type        = string
  default     = "main"
}

variable "domain_execution_working_directory" {
  description = "Repository-relative directory containing the Domain execution root module."
  type        = string
  default     = "domain-execution"
}

variable "domain_service_principal_name" {
  description = "Display name of the Databricks-managed Domain service principal."
  type        = string
  default     = "domain-poc-sp"
}

variable "domain_governance_group_name" {
  description = "Account-level governance group that receives the Domain SP and metastore privileges."
  type        = string
  default     = "domain-poc-governance"
}

variable "domain_metastore_privileges" {
  description = "Creation privileges delegated to the Domain governance group for steps 8-15."
  type        = set(string)
  default = [
    "CREATE_STORAGE_CREDENTIAL",
    "CREATE_EXTERNAL_LOCATION",
    "CREATE_SERVICE_CREDENTIAL",
    "CREATE_CONNECTION",
    "CREATE_CATALOG",
  ]
}

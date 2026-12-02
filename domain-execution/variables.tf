variable "databricks_account_id" {
  description = "Databricks account ID passed for downstream modules that require account context."
  type        = string
}

variable "databricks_workspace_id" {
  description = "Existing serverless Databricks workspace ID."
  type        = number
}

variable "databricks_workspace_url" {
  description = "Existing serverless Databricks workspace URL."
  type        = string
}

variable "databricks_metastore_id" {
  description = "Unity Catalog metastore assigned by bootstrap."
  type        = string
}

variable "domain_governance_group_name" {
  description = "Account group created by bootstrap and delegated to the Domain SP."
  type        = string
}

variable "domain_service_principal_application_id" {
  description = "Application ID of the Domain SP created by the bootstrap stage."
  type        = string
}

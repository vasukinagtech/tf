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
  description = "HCP Terraform workspace that authenticates as the Domain SP."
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
  description = "Repository-relative directory containing the next-stage Domain root module."
  type        = string
  default     = "domain-execution"
}

variable "domain_service_principal_name" {
  description = "Display name of the Databricks-managed Domain service principal."
  type        = string
  default     = "domain-poc-sp"
}

variable "domain_poc_grant_account_admin" {
  description = "Temporarily grant the Domain SP account_admin so the POC can create an account-level object. Disable after delegation is designed."
  type        = bool
  default     = true
}

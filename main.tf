data "tfe_github_app_installation" "github" {
  name = var.tfe_github_app_owner
}

# Reads the account ID already supplied through DATABRICKS_ACCOUNT_ID.
# It avoids duplicating that value as a Terraform input.
data "databricks_current_config" "account" {
  provider = databricks.account
  cloud    = "aws"
}

# Dedicated HCP Terraform workspace that will execute the next Domain stage.
resource "tfe_workspace" "domain_execution" {
  name         = var.domain_execution_workspace_name
  organization = var.tfe_organization
  project_id   = var.execution_project_id

  description           = "Account-level Domain execution workspace authenticated as the Databricks Domain SP through OIDC."
  auto_apply            = false
  queue_all_runs        = true
  file_triggers_enabled = true
  working_directory     = var.domain_execution_working_directory

  vcs_repo {
    identifier                 = var.tfe_vcs_repository
    branch                     = var.tfe_vcs_branch
    github_app_installation_id = data.tfe_github_app_installation.github.id
    ingress_submodules         = false
  }
}

# The only Databricks object created by this bootstrap stage.
resource "databricks_service_principal" "domain" {
  provider = databricks.account

  display_name             = var.domain_service_principal_name
  disable_as_user_deletion = false
}

# POC authorization only. OIDC federation proves identity but grants no
# authority. Account admin permits the Domain SP to perform the requested
# account-level create/read test. Replace this with delegated permissions in
# the production design.
resource "databricks_service_principal_role" "domain_account_admin" {
  count    = var.domain_poc_grant_account_admin ? 1 : 0
  provider = databricks.account

  service_principal_id = databricks_service_principal.domain.id
  role                 = "account_admin"
}

# Trust only the workload identity token issued to the newly created HCP
# Terraform workspace. This creates authentication, not extra authorization.
resource "databricks_service_principal_federation_policy" "domain_execution" {
  provider = databricks.account

  service_principal_id = tonumber(databricks_service_principal.domain.id)
  policy_id            = "hcp-${var.domain_execution_workspace_name}"
  description          = "Allow only HCP workspace ${tfe_workspace.domain_execution.id} to authenticate as ${var.domain_service_principal_name}."

  oidc_policy = {
    issuer        = "https://app.terraform.io"
    audiences     = ["databricks"]
    subject_claim = "terraform_workspace_id"
    subject       = tfe_workspace.domain_execution.id
  }
}

locals {
  domain_execution_environment = {
    DATABRICKS_ACCOUNT_ID          = data.databricks_current_config.account.account_id
    DATABRICKS_AUTH_TYPE           = "env-oidc"
    DATABRICKS_CLIENT_ID           = databricks_service_principal.domain.application_id
    DATABRICKS_HOST                = "https://accounts.cloud.databricks.com"
    DATABRICKS_OIDC_TOKEN_ENV      = "TFC_WORKLOAD_IDENTITY_TOKEN"
    TFC_WORKLOAD_IDENTITY_AUDIENCE = "databricks"
  }
}

# The next-stage workspace receives everything required for account-level
# Databricks OIDC authentication. No Databricks secret is created or stored.
resource "tfe_variable" "domain_execution_environment" {
  for_each = local.domain_execution_environment

  workspace_id = tfe_workspace.domain_execution.id
  category     = "env"
  key          = each.key
  value        = each.value
  sensitive    = false
  description  = "Managed by domain-bootstrap for Domain SP OIDC authentication."

  depends_on = [
    databricks_service_principal_federation_policy.domain_execution,
    databricks_service_principal_role.domain_account_admin,
  ]
}

resource "tfe_variable" "domain_service_principal_application_id" {
  workspace_id = tfe_workspace.domain_execution.id
  category     = "terraform"
  key          = "domain_service_principal_application_id"
  value        = databricks_service_principal.domain.application_id
  sensitive    = false
  description  = "Application ID of the Domain SP created by domain-bootstrap."
}

data "tfe_github_app_installation" "github" {
  name = var.tfe_github_app_owner
}

resource "tfe_workspace" "domain_execution" {
  name         = var.domain_execution_workspace_name
  organization = var.tfe_organization
  project_id   = var.execution_project_id

  description           = "Domain execution workspace. GitHub supplies code; HCP workload identity authenticates it as the Domain SP."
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

resource "databricks_service_principal" "domain" {
  provider = databricks.account

  display_name             = var.domain_service_principal_name
  disable_as_user_deletion = false
}

# Account-level governance group containing the Domain SP.
resource "databricks_group" "domain_governance" {
  provider = databricks.account

  display_name = var.domain_governance_group_name
}

resource "databricks_group_member" "domain_service_principal" {
  provider = databricks.account

  group_id  = databricks_group.domain_governance.id
  member_id = databricks_service_principal.domain.id
}

# USER gives the Domain SP basic access to this one existing workspace. It is
# deliberately not a workspace admin and not an account admin.
resource "databricks_mws_permission_assignment" "domain_workspace_user" {
  provider = databricks.account

  workspace_id = var.databricks_workspace_id
  principal_id = databricks_service_principal.domain.id
  permissions  = ["USER"]
}

# The workspace exists already; bootstrap owns the link to the selected UC
# metastore. Import this resource first if the assignment already exists.
resource "databricks_metastore_assignment" "domain_workspace" {
  provider = databricks.account

  workspace_id = var.databricks_workspace_id
  metastore_id = var.databricks_metastore_id
}

# Singular-principal grant: manages only this Domain group and does not replace
# grants belonging to other principals on the metastore.
resource "databricks_grant" "domain_metastore_creation" {
  provider = databricks.account

  metastore  = var.databricks_metastore_id
  principal  = databricks_group.domain_governance.display_name
  privileges = var.domain_metastore_privileges

  provider_config {
    workspace_id = var.databricks_workspace_id
  }

  depends_on = [
    databricks_group_member.domain_service_principal,
    databricks_mws_permission_assignment.domain_workspace_user,
    databricks_metastore_assignment.domain_workspace,
  ]
}

# Bind the Domain SP to this one HCP Terraform workspace. The generated HCP
# token must contain this exact terraform_workspace_id claim.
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
    DATABRICKS_AUTH_TYPE           = "env-oidc"
    DATABRICKS_CLIENT_ID           = databricks_service_principal.domain.application_id
    DATABRICKS_HOST                = trimsuffix(var.databricks_workspace_url, "/")
    DATABRICKS_OIDC_TOKEN_ENV      = "TFC_WORKLOAD_IDENTITY_TOKEN"
    TFC_WORKLOAD_IDENTITY_AUDIENCE = "databricks"
  }
}

resource "tfe_variable" "domain_execution_environment" {
  for_each = local.domain_execution_environment

  workspace_id = tfe_workspace.domain_execution.id
  category     = "env"
  key          = each.key
  value        = each.value
  sensitive    = false
  description  = "Managed by domain-bootstrap for Databricks OIDC authentication."

  depends_on = [databricks_service_principal_federation_policy.domain_execution]
}

resource "tfe_variable" "domain_governance_group_name" {
  workspace_id = tfe_workspace.domain_execution.id
  category     = "terraform"
  key          = "domain_governance_group_name"
  value        = var.domain_governance_group_name
  sensitive    = false
  description  = "Governance group delegated to the Domain SP."
}

resource "tfe_variable" "databricks_account_id" {
  workspace_id = tfe_workspace.domain_execution.id
  category     = "terraform"
  key          = "databricks_account_id"
  value        = var.databricks_account_id
  sensitive    = false
  description  = "Databricks account ID consumed by the Domain execution provider."
}

resource "tfe_variable" "databricks_workspace_id" {
  workspace_id = tfe_workspace.domain_execution.id
  category     = "terraform"
  key          = "databricks_workspace_id"
  value        = tostring(var.databricks_workspace_id)
  sensitive    = false
  description  = "Existing serverless Databricks workspace managed by this Domain."
}

resource "tfe_variable" "databricks_workspace_url" {
  workspace_id = tfe_workspace.domain_execution.id
  category     = "terraform"
  key          = "databricks_workspace_url"
  value        = trimsuffix(var.databricks_workspace_url, "/")
  sensitive    = false
  description  = "Workspace endpoint used by the Domain Databricks provider."
}

resource "tfe_variable" "databricks_metastore_id" {
  workspace_id = tfe_workspace.domain_execution.id
  category     = "terraform"
  key          = "databricks_metastore_id"
  value        = var.databricks_metastore_id
  sensitive    = false
  description  = "Unity Catalog metastore delegated to the Domain group."
}

resource "tfe_variable" "domain_service_principal_application_id" {
  workspace_id = tfe_workspace.domain_execution.id
  category     = "terraform"
  key          = "domain_service_principal_application_id"
  value        = databricks_service_principal.domain.application_id
  sensitive    = false
  description  = "Application ID used by the Domain stage to read back its own account identity."
}

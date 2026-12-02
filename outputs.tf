output "domain_execution_workspace" {
  description = "HCP Terraform workspace created for the Domain SP stage."
  value = {
    id                = tfe_workspace.domain_execution.id
    name              = tfe_workspace.domain_execution.name
    url               = tfe_workspace.domain_execution.html_url
    repository        = var.tfe_vcs_repository
    branch            = var.tfe_vcs_branch
    working_directory = var.domain_execution_working_directory
  }
}

output "domain_service_principal" {
  description = "Databricks Domain SP identity. The application_id is the OIDC client ID."
  value = {
    id             = databricks_service_principal.domain.id
    application_id = databricks_service_principal.domain.application_id
    display_name   = databricks_service_principal.domain.display_name
  }
}

output "domain_governance" {
  description = "Bootstrap resources delegated to the Domain SP."
  value = {
    group_id       = databricks_group.domain_governance.id
    group_name     = databricks_group.domain_governance.display_name
    workspace_name = var.databricks_workspace_name
    workspace_id   = local.databricks_workspace_id
    metastore_id   = local.databricks_metastore_id
    privileges     = sort(tolist(var.domain_metastore_privileges))
    workspace_role = "USER"
  }
}

output "domain_federation_policy" {
  description = "Workspace-scoped trust created between HCP Terraform and the Domain SP."
  value = {
    policy_id         = databricks_service_principal_federation_policy.domain_execution.policy_id
    subject_claim     = "terraform_workspace_id"
    subject_workspace = tfe_workspace.domain_execution.id
  }
}

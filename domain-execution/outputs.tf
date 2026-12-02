output "authenticated_domain_identity" {
  description = "Identity returned by Databricks for the OIDC-authenticated Domain run."
  value = {
    id             = data.databricks_service_principal.domain_sp.id
    application_id = data.databricks_service_principal.domain_sp.application_id
    display_name   = data.databricks_service_principal.domain_sp.display_name
  }
}

output "bootstrap_boundary" {
  description = "Resources handed to the Domain execution stage."
  value = {
    group_id      = data.databricks_group.domain_governance.id
    group_name    = data.databricks_group.domain_governance.display_name
    workspace_id  = var.databricks_workspace_id
    workspace_url = var.databricks_workspace_url
    metastore_id  = var.databricks_metastore_id
  }
}

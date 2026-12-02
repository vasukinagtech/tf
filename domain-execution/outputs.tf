output "domain_oidc_probe" {
  description = "Read-only proof of account-level OIDC provider configuration."
  value = {
    account_id               = data.databricks_current_config.domain.account_id
    account_host             = data.databricks_current_config.domain.host
    authentication_type      = data.databricks_current_config.domain.auth_type
    domain_sp_application_id = var.domain_service_principal_application_id
  }
}

output "domain_create_read_probe" {
  description = "Account group created and read back while authenticated as the Domain SP."
  value = {
    created_group_id  = databricks_group.domain_poc.id
    readback_group_id = data.databricks_group.domain_poc_readback.id
    display_name      = data.databricks_group.domain_poc_readback.display_name
  }
}

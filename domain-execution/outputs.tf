output "domain_oidc_probe" {
  description = "Read-only proof of account-level OIDC provider configuration."
  value = {
    account_id               = data.databricks_current_config.domain.account_id
    account_host             = data.databricks_current_config.domain.host
    authentication_type      = data.databricks_current_config.domain.auth_type
    domain_sp_application_id = var.domain_service_principal_application_id
  }
}

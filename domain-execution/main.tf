# Read proof: resolve the Domain SP through the account SCIM API.
data "databricks_service_principal" "domain_sp" {
  provider = databricks.workspace

  application_id = var.domain_service_principal_application_id
}

# Resolve the bootstrap-created group. Actual Domain resources (steps 8-15)
# are added to this stage after their external inputs are available.
data "databricks_group" "domain_governance" {
  provider = databricks.workspace

  display_name = var.domain_governance_group_name
}

# Read proof that the OIDC-authenticated Domain SP reached its assigned
# workspace and Unity Catalog metastore without copied workspace/metastore IDs.
data "databricks_current_metastore" "this" {
  provider = databricks.workspace
}

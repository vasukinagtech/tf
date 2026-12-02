# All authentication inputs are written into this HCP workspace by the
# domain-bootstrap stage. No Databricks secret is stored here.
provider "databricks" {
  alias = "workspace"
  host  = var.databricks_workspace_url
}

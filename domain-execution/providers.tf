# All authentication inputs are written into this HCP workspace by the
# domain-bootstrap stage. No Databricks secret is stored here.
provider "databricks" {
  alias = "workspace"
}

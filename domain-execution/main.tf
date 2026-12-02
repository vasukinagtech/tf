# Read-only proof that this HCP Terraform workspace authenticated to the
# Databricks account through the Domain SP federation policy.
data "databricks_current_config" "domain" {
  provider = databricks.account
  cloud    = "aws"
}

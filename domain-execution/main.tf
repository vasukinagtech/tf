# Read-only proof that this HCP Terraform workspace authenticated to the
# Databricks account through the Domain SP federation policy.
data "databricks_current_config" "domain" {
  provider = databricks.account
  cloud    = "aws"
}

# Harmless write proof: this account group is created by the Domain SP, not by
# the Admin SP bootstrap workspace.
resource "databricks_group" "domain_poc" {
  provider = databricks.account

  display_name = var.domain_poc_group_name
}

# Read proof against the object created above.
data "databricks_group" "domain_poc_readback" {
  provider = databricks.account

  display_name = databricks_group.domain_poc.display_name
}

# HCP Terraform authentication is supplied by the existing TFE_TOKEN
# environment variable in the domain-bootstrap workspace.
provider "tfe" {
  hostname = "app.terraform.io"
}

# Databricks authentication is supplied by the existing Admin SP OIDC
# environment variables attached to the domain-bootstrap workspace/project.
provider "databricks" {
  alias      = "account"
  host       = "https://accounts.cloud.databricks.com"
  account_id = var.databricks_account_id
}

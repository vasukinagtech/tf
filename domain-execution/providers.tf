# Authentication comes entirely from environment variables written by the
# domain-bootstrap workspace. This is account-level, not workspace-level.
provider "databricks" {
  alias = "account"
  host  = "https://accounts.cloud.databricks.com"
}

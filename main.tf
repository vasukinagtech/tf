terraform {
  required_version = ">= 1.5.0"

  required_providers {
    tfe = {
      source = "hashicorp/tfe"
    }
  }
}

# Deliberately empty: this POC tests whether an HCP Terraform run can use the
# TFE provider to create another workspace without an explicitly supplied
# TFE_TOKEN or provider token argument.
provider "tfe" {}

resource "tfe_workspace" "tokenless_probe" {
  name         = "tokenless-workspace-probe"
  organization = "vasukingatech"
  project_id   = "prj-9Z6PZvR6mNxkF8hE"

  description    = "Disposable POC created by domain-bootstrap to test tokenless TFE provider access."
  execution_mode = "remote"
  auto_apply     = false

  tags = ["poc", "tokenless-auth-test"]
}

output "tokenless_probe_workspace_id" {
  description = "Workspace ID when the tokenless creation probe succeeds."
  value       = tfe_workspace.tokenless_probe.id
}

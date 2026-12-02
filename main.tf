terraform {
  required_version = ">= 1.5.0"

  required_providers {
    tfe = {
      source = "hashicorp/tfe"
    }
  }
}

# Authentication is supplied only through the workspace's sensitive TFE_TOKEN
# environment variable. Never place the token in this configuration or state.
provider "tfe" {}

data "tfe_project" "dev_asns" {
  name         = "dev-ASNs"
  organization = "vasukingatech"
}

resource "tfe_workspace" "tokenless_probe" {
  name         = "tokenless-workspace-probe"
  organization = "vasukingatech"
  project_id   = data.tfe_project.dev_asns.id

  description = "Disposable POC created by domain-bootstrap to test tokenless TFE provider access."
  auto_apply  = false
}

output "tokenless_probe_workspace_id" {
  description = "Workspace ID when the tokenless creation probe succeeds."
  value       = tfe_workspace.tokenless_probe.id
}

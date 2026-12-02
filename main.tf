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

resource "tfe_workspace" "tokenless_probe" {
  name         = "tokenless-workspace-probe"
  organization = "vasukingatech"

  description = "Disposable POC used to verify organization-token workspace creation in the Default Project."
  auto_apply  = false
}

output "tokenless_probe_workspace_id" {
  description = "Workspace ID when the tokenless creation probe succeeds."
  value       = tfe_workspace.tokenless_probe.id
}

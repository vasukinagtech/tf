terraform {
  required_version = ">= 1.5.0"

  required_providers {
    tfe = {
      source = "hashicorp/tfe"
      version = "~> 0.84"
    }
  }
}

# Authentication is supplied through the TFE_TOKEN environment variable.
provider "tfe" {
  hostname = "app.terraform.io"
}



resource "tfe_workspace" "tokenless_probe" {
  name         = "tokenless-workspace-probe"
  organization = "vasukingatech"

  description = "Workspace creation POC."
  auto_apply  = false
}
output "validated_organization" {
  description = "Organization successfully read using the explicitly bound token."
  value       = data.tfe_organization.target.name
}

output "tokenless_probe_workspace_id" {
  description = "Workspace ID when the tokenless creation probe succeeds."
  value       = tfe_workspace.tokenless_probe.id
}

variable "domain_governance_group_name" {
  description = "Account group created by bootstrap and delegated to the Domain SP."
  type        = string
}

variable "domain_service_principal_application_id" {
  description = "Application ID of the Domain SP created by the bootstrap stage."
  type        = string
}

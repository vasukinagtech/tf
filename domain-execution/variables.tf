variable "domain_service_principal_application_id" {
  description = "Application ID of the Domain SP created by the bootstrap stage."
  type        = string
}

variable "domain_poc_group_name" {
  description = "Disposable account group created by the Domain SP to prove write authorization."
  type        = string
  default     = "domain-poc-created-by-domain-sp"
}

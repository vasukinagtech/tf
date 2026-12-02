# Domain identity bootstrap MVP

This root does not create AWS resources, a Databricks workspace, a metastore,
catalogs, or schemas. It establishes only the identity and HCP Terraform
execution boundary required for the next Domain stage.

## `domain-bootstrap` workspace

The existing HCP Terraform bootstrap workspace runs as the Databricks Admin SP
and creates, in order:

1. the HCP Terraform `domain-execution` workspace connected to this repository;
2. the Databricks Domain SP;
3. a temporary `account_admin` role for the Domain SP so this POC can perform
   an account-level create/read test;
4. an OIDC federation policy restricted to the exact HCP workspace ID;
5. the environment variables required for that workspace to authenticate as
   the Domain SP against the Databricks account endpoint.

The bootstrap workspace receives these environment variables from its existing
project/workspace variable set:

```text
DATABRICKS_ACCOUNT_ID
DATABRICKS_AUTH_TYPE=env-oidc
DATABRICKS_CLIENT_ID=<Admin-SP-application-id>
DATABRICKS_HOST=https://accounts.cloud.databricks.com
DATABRICKS_OIDC_TOKEN_ENV=TFC_WORKLOAD_IDENTITY_TOKEN
TFC_WORKLOAD_IDENTITY_AUDIENCE=databricks
TFE_TOKEN=<HCP-token-authorized-to-create-workspaces>
```

No Databricks Terraform input variables are required.

## `domain-execution` workspace

Bootstrap creates this workspace with repository working directory
`domain-execution`. It injects the same account host/account ID plus the newly
created Domain SP application ID and HCP workload-identity settings.

The checked-in next-stage root creates one harmless account group and reads it
back through a data source. This proves authentication and authorized resource
creation. The temporary account-admin role must be replaced by delegated
permissions for production.

# Domain identity bootstrap MVP

This root does not create AWS resources, a Databricks workspace, a metastore,
catalogs, or schemas. It establishes only the identity and HCP Terraform
execution boundary required for the next Domain stage.

## `domain-bootstrap` workspace

The existing HCP Terraform bootstrap workspace runs as the Databricks Admin SP
and creates, in order:

1. the HCP Terraform `domain-execution` workspace connected to this repository;
2. the Databricks Domain SP;
3. an OIDC federation policy restricted to the exact HCP workspace ID;
4. the environment variables required for that workspace to authenticate as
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

The checked-in next-stage root performs a read-only authentication probe. Add
the later Domain resources there only after deciding their delegated account or
Unity Catalog permissions. Federation proves identity; it does not grant the
Domain SP account-admin authority.

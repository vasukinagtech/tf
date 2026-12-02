# Domain MVP — VCS-triggered execution with Databricks OIDC

The existing Databricks workspace is selected by name. Its numeric ID and the
existing account metastore are discovered through Databricks APIs. Bootstrap
then creates/manages their assignment. This MVP creates no AWS resources and
no Databricks compute.

## Pipeline/stage 1: `domain-bootstrap`

The existing VCS-connected `domain-bootstrap` HCP workspace runs as the
Platform Account SP and creates:

1. the Databricks Domain SP;
2. the Domain governance account group and membership;
3. the Domain SP `USER` assignment to the existing Databricks workspace;
4. the assignment of the existing metastore to that workspace;
5. the five required metastore creation privileges for the Domain group;
6. the HCP workspace `domain-execution`;
7. the VCS connection from `domain-execution` to `vasukinagtech/tf`;
8. the working directory `domain-execution` on branch `main`;
9. the workspace-specific Databricks OIDC federation policy;
10. all OIDC and Terraform variables required by the execution stage.

Required bootstrap inputs:

```hcl
databricks_workspace_name = "workspace"
databricks_workspace_url = "https://dbc-....cloud.databricks.com"
```

If the account has multiple metastores, also set:

```hcl
databricks_metastore_name = "<existing-metastore-name>"
```

`DATABRICKS_ACCOUNT_ID` remains an environment variable in the existing HCP
project/workspace variable set. It authenticates the account provider and is
not duplicated as a Terraform input. `databricks_workspace_url` is retained
because the Databricks workspace-list data source exposes name-to-ID mappings,
but does not expose the URL of a pre-existing workspace.

Optional overrides:

```hcl
execution_project_id               = "prj-..."
tfe_github_app_owner               = "vasukinagtech"
tfe_vcs_repository                 = "vasukinagtech/tf"
tfe_vcs_branch                     = "main"
domain_execution_working_directory = "domain-execution"
```

## Pipeline/stage 2: `domain-execution`

The execution code lives in this repository layout:

```text
vasukinagtech/tf
└── domain-execution/
    ├── versions.tf
    ├── providers.tf
    ├── variables.tf
    ├── main.tf
    └── outputs.tf
```

After bootstrap creates the workspace, HCP Terraform watches that directory.
A commit that changes `domain-execution/` automatically queues a run in the
`domain-execution` workspace. HCP clones the repository, changes to the working
directory, generates the workload identity token, and runs Terraform as the
Domain SP.

There is no configuration-version API upload, desktop `terraform apply`, or
Databricks client secret in this path.

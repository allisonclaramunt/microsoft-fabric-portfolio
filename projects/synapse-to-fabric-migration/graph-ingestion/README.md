# Multi-tenant Microsoft Graph ingestion

Microsoft Graph data from many Microsoft 365 tenants in one lakehouse, with every run and every read limited to one tenant.

**A project of its own.** It shares a folder with the [Synapse to Fabric migration](../README.md), but was not part of it.

From my work: rebuilt from the ingestion I led for an AI agent platform that served 89 Microsoft 365 tenants.

Client code and data are confidential, so every name, number and row here is invented.

## The real project and this rebuild

| | Real project | This rebuild |
|---|---|---|
| Orchestration | Azure Data Factory | A Fabric data pipeline: Lookup, then ForEach |
| Storage | Fabric lakehouse in Medallion layers, read through its SQL endpoint | Fabric lakehouse, Bronze layer |
| Tenants | 89 | 3 invented tenants, 2 of them active |
| Access | One multi-tenant app registration; admin consent through the Microsoft partner relationship (GDAP) | The same pattern, with placeholder IDs |

The code is written from scratch to show the pattern. It is not a copy of the original pipelines.

## How a run works

![Tenant-scoped ingestion](../diagrams/03_tenant_scoped_ingestion.svg)

1. **Find the tenants.** `pl_ingest_graph` reads the active tenants from the control table `meta.graph_tenant` and runs the notebook once per tenant, 4 in parallel.
2. **Get a token.** The notebook asks for an app-only token in that tenant (OAuth 2.0 client credentials). The client secret comes from Key Vault.
3. **Read every page.** It follows `@odata.nextLink` to the last page, and waits and retries when Graph answers 429, 503 or 504.
4. **Check before writing.** Every row is stamped with its tenant. The run stops if a row belongs to another one.
5. **Write one tenant.** Only that tenant's rows are replaced in the Delta table.
6. **Read one tenant.** People read a view that returns only the tenants granted to them. In Python, `scoped_query` refuses any other tenant.

## Files

| File | What it holds |
|---|---|
| [pl_ingest_graph](fabric/pl_ingest_graph.DataPipeline/pipeline-content.json) | The pipeline: one notebook run per active tenant |
| [nb_ingest_graph](fabric/nb_ingest_graph.Notebook/notebook-content.py) | Token, paging, retries, tenant check and write |
| [01_meta_graph_tenant.sql](sql/01_meta_graph_tenant.sql) | The control table of tenants |
| [02_v_graph_users_scoped.sql](sql/02_v_graph_users_scoped.sql) | The view that limits each reader to their tenants |
| [tenant_scope.py](tenant_scope.py) | The same rule for reads from Python |

The fake Graph pages are in [../data/graph/](../data/graph/).

## Tests

From the repository root; no network and no Fabric workspace needed:

```
.venv\Scripts\python -m pytest projects/synapse-to-fabric-migration/tests
```

## What it does not cover

- **Only Bronze is built.** The Silver and Gold layers and the AI agent are not here.
- **Full reload.** Each run replaces the tenant's rows; Graph delta queries are not used.
- **Not run live.** The tests cover paging, flattening, the tenant checks and the read rule. The token request and the Delta write run only in Fabric.

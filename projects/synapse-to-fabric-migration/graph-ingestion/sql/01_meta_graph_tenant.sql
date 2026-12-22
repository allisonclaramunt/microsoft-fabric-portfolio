-- sqldb_meta: one row per tenant whose Microsoft Graph data is loaded. pl_ingest_graph reads the active rows.
-- The ids are all-zero placeholders; the client secret itself is never stored here, only its Key Vault secret name.
-- One multi-tenant app registration reaches every tenant, so app_id and secret_name are the same in every row.

IF OBJECT_ID('meta.graph_tenant') IS NULL
BEGIN
    CREATE TABLE meta.graph_tenant
    (
        tenant_id     VARCHAR(30)   NOT NULL PRIMARY KEY,   -- short code stamped on every Bronze row
        tenant_name   VARCHAR(100)  NOT NULL,
        directory_id  CHAR(36)      NOT NULL,               -- Entra directory (tenant) id
        app_id        CHAR(36)      NOT NULL,               -- client id of the multi-tenant app registration
        secret_name   VARCHAR(100)  NOT NULL,               -- Key Vault secret with its client secret
        is_active     BIT           NOT NULL DEFAULT 1
    );
END;
GO

-- Seed: two active tenants and one onboarded but not yet active
MERGE meta.graph_tenant AS t
USING (VALUES
    ('contoso',   'Contoso',   '00000000-0000-0000-0000-0000000040d1', '00000000-0000-0000-0000-0000000040f1', 'graph-ingestion-app', 1),
    ('fabrikam',  'Fabrikam',  '00000000-0000-0000-0000-0000000040d2', '00000000-0000-0000-0000-0000000040f1', 'graph-ingestion-app', 1),
    ('northwind', 'Northwind', '00000000-0000-0000-0000-0000000040d3', '00000000-0000-0000-0000-0000000040f1', 'graph-ingestion-app', 0)
) AS s (tenant_id, tenant_name, directory_id, app_id, secret_name, is_active)
ON t.tenant_id = s.tenant_id
WHEN NOT MATCHED THEN
    INSERT (tenant_id, tenant_name, directory_id, app_id, secret_name, is_active)
    VALUES (s.tenant_id, s.tenant_name, s.directory_id, s.app_id, s.secret_name, s.is_active);
GO

SELECT tenant_id, tenant_name, secret_name, is_active FROM meta.graph_tenant ORDER BY tenant_id;

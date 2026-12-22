-- Control table: which SAP value fields make each KPI, per SAP source system, and with which sign.
-- Costs are stored positive in the CO-PA value fields; sign -1 makes them negative, so margins are plain sums.
-- Adding a field to a KPI is a new row here, not a code change.

CREATE TABLE meta.kpi_field (
    kpi_name      varchar(50) NOT NULL,  -- ex_factory_sales, material_costs, raw_material_costs, production_costs, fixed_production_costs
    source_system varchar(10) NOT NULL,
    sap_table     varchar(30) NOT NULL,
    sap_field     varchar(30) NOT NULL,  -- SAP field code, e.g. VV716 (never a Silver name)
    sign          smallint    NOT NULL CONSTRAINT ck_kpi_field_sign CHECK (sign IN (-1, 1)),
    is_active     bit         NOT NULL DEFAULT 1,
    CONSTRAINT pk_kpi_field PRIMARY KEY (kpi_name, source_system, sap_field)
);
GO

INSERT INTO meta.kpi_field (kpi_name, source_system, sap_table, sap_field, sign) VALUES
    ('ex_factory_sales', 'SYS_A', 'CE1OC01', 'VV610', 1),
    ('ex_factory_sales', 'SYS_B', 'CE1OC02', 'VV610', 1),
    ('material_costs', 'SYS_A', 'CE1OC01', 'VV700', -1),
    ('material_costs', 'SYS_A', 'CE1OC01', 'VV705', -1),
    ('material_costs', 'SYS_A', 'CE1OC01', 'VV710', -1),
    ('material_costs', 'SYS_A', 'CE1OC01', 'VV715', -1),
    ('material_costs', 'SYS_A', 'CE1OC01', 'VV790', 1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV710', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV711', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV712', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV713', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV714', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV715', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV716', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV717', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV718', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV719', -1),
    ('material_costs', 'SYS_B', 'CE1OC02', 'VV720', -1),
    ('raw_material_costs', 'SYS_A', 'CE1OC01', 'VV700', -1),
    ('raw_material_costs', 'SYS_A', 'CE1OC01', 'VV705', -1),
    ('raw_material_costs', 'SYS_B', 'CE1OC02', 'VV712', -1),
    ('raw_material_costs', 'SYS_B', 'CE1OC02', 'VV715', -1),
    ('production_costs', 'SYS_A', 'CE1OC01', 'VV800', -1),
    ('fixed_production_costs', 'SYS_A', 'CE1OC01', 'VV810', -1),
    ('production_costs', 'SYS_B', 'CE1OC02', 'VV800', -1),
    ('fixed_production_costs', 'SYS_B', 'CE1OC02', 'VV810', -1);
GO

-- The same three rules as the notebook, one step earlier, on the control rows themselves:
-- every KPI field must have exactly one Silver column (0 = the notebook will warn, 2+ = it will stop).
CREATE VIEW meta.v_kpi_field_coverage AS
SELECT k.kpi_name,
       k.source_system,
       k.sap_table,
       k.sap_field,
       COUNT(c.silver_column) AS silver_columns,
       CASE WHEN COUNT(c.silver_column) = 1 THEN 'ok'
            WHEN COUNT(c.silver_column) = 0 THEN 'missing: warning, not added'
            ELSE 'duplicate: the run stops' END AS verdict
FROM   meta.kpi_field AS k
LEFT JOIN meta.column_map AS c
       ON  c.sap_table = k.sap_table
       AND c.silver_column LIKE '%[_]' + k.sap_field
WHERE  k.is_active = 1
GROUP  BY k.kpi_name, k.source_system, k.sap_table, k.sap_field;
GO

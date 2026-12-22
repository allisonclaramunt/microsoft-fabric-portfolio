-- Control table: the Silver name of every SAP column. Silver only renames; it never computes.
-- Rule: silver_column = <long name>_<SAP field>. The long name may change when the map is regenerated;
-- the SAP field code at the end never does, so the transformation finds its columns by that code.
-- Seed: the state AFTER the regeneration that renamed the SYS_B value fields (data/column_map_after_rename.csv).
-- Before it, SYS_B VV710 to VV720 were named matcost_VV710 ... (data/column_map_before_rename.csv).

CREATE TABLE meta.column_map (
    sap_table     varchar(30)  NOT NULL,
    source_column varchar(30)  NOT NULL,  -- SAP field, e.g. VV716
    silver_column varchar(128) NOT NULL,  -- e.g. unlabelled_VV716
    CONSTRAINT pk_column_map PRIMARY KEY (sap_table, source_column),
    CONSTRAINT ck_column_map_suffix CHECK (silver_column LIKE '%[_]' + source_column)
);
GO

INSERT INTO meta.column_map (sap_table, source_column, silver_column) VALUES
    ('CE1OC01', 'BELNR', 'document_number_BELNR'),
    ('CE1OC01', 'POSNR', 'item_POSNR'),
    ('CE1OC01', 'PERIO', 'period_PERIO'),
    ('CE1OC01', 'BUKRS', 'company_code_BUKRS'),
    ('CE1OC01', 'WERKS', 'plant_code_WERKS'),
    ('CE1OC01', 'ARTNR', 'material_ARTNR'),
    ('CE1OC01', 'PALEDGER', 'currency_type_PALEDGER'),
    ('CE1OC01', 'VV610', 'ex_factory_sales_VV610'),
    ('CE1OC01', 'VV700', 'raw_material_VV700'),
    ('CE1OC01', 'VV705', 'purchased_parts_VV705'),
    ('CE1OC01', 'VV710', 'components_VV710'),
    ('CE1OC01', 'VV715', 'packaging_VV715'),
    ('CE1OC01', 'VV790', 'material_cost_credit_VV790'),
    ('CE1OC01', 'VV800', 'production_costs_VV800'),
    ('CE1OC01', 'VV810', 'fixed_production_costs_VV810'),
    ('CE1OC02', 'BELNR', 'document_number_BELNR'),
    ('CE1OC02', 'POSNR', 'item_POSNR'),
    ('CE1OC02', 'PERIO', 'period_PERIO'),
    ('CE1OC02', 'BUKRS', 'company_code_BUKRS'),
    ('CE1OC02', 'WERKS', 'plant_code_WERKS'),
    ('CE1OC02', 'ARTNR', 'material_ARTNR'),
    ('CE1OC02', 'PALEDGER', 'currency_type_PALEDGER'),
    ('CE1OC02', 'VV610', 'ex_factory_sales_VV610'),
    ('CE1OC02', 'VV710', 'raw_material_misc_VV710'),
    ('CE1OC02', 'VV711', 'unlabelled_VV711'),
    ('CE1OC02', 'VV712', 'unlabelled_VV712'),
    ('CE1OC02', 'VV713', 'unlabelled_VV713'),
    ('CE1OC02', 'VV714', 'unlabelled_VV714'),
    ('CE1OC02', 'VV715', 'packaging_material_VV715'),
    ('CE1OC02', 'VV716', 'unlabelled_VV716'),
    ('CE1OC02', 'VV717', 'unlabelled_VV717'),
    ('CE1OC02', 'VV718', 'unlabelled_VV718'),
    ('CE1OC02', 'VV719', 'unlabelled_VV719'),
    ('CE1OC02', 'VV720', 'semi_finished_goods_VV720'),
    ('CE1OC02', 'VV721', 'unlabelled_VV721'),
    ('CE1OC02', 'VV770', 'unlabelled_VV770'),
    ('CE1OC02', 'VV800', 'production_costs_VV800'),
    ('CE1OC02', 'VV810', 'fixed_production_costs_VV810');
GO

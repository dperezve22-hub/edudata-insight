USE edudata_insight;
GO

SELECT 
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

USE edudata_insight;
GO

DECLARE @sql NVARCHAR(MAX) = N'';

SELECT @sql = @sql +
    'SELECT N''' + s.name + '.' + t.name +
    ''' AS tabla, COUNT_BIG(*) AS registros FROM ' +
    QUOTENAME(s.name) + '.' + QUOTENAME(t.name) +
    ' UNION ALL '
FROM sys.tables t
INNER JOIN sys.schemas s
    ON t.schema_id = s.schema_id
WHERE t.is_ms_shipped = 0;

SET @sql = LEFT(@sql, LEN(@sql) - 10);

EXEC sp_executesql @sql;

USE edudata_insight;
GO

EXEC sp_help 'dbo.stg_trayectoria_2021';
GO

EXEC sp_help 'dbo.stg_servicios_educativos';
GO

EXEC sp_help 'dbo.stg_dre_ugel';
GO


USE edudata_insight;
GO

SELECT
    t.name AS tabla,
    c.column_id AS orden,
    c.name AS columna,
    TYPE_NAME(c.user_type_id) AS tipo_dato,
    c.max_length AS longitud
FROM sys.tables t
INNER JOIN sys.columns c
    ON t.object_id = c.object_id
WHERE t.name IN (
    'stg_trayectoria_2021',
    'stg_servicios_educativos',
    'stg_dre_ugel'
)
ORDER BY t.name, c.column_id;

USE edudata_insight;
GO

SELECT
    t.name AS tabla,
    STRING_AGG(
        CAST(c.name AS NVARCHAR(MAX)),
        ', '
    ) WITHIN GROUP (ORDER BY c.column_id) AS columnas
FROM sys.tables t
INNER JOIN sys.columns c
    ON t.object_id = c.object_id
WHERE t.name IN (
    'stg_trayectoria_2021',
    'stg_servicios_educativos',
    'stg_dre_ugel'
)
GROUP BY t.name
ORDER BY t.name;

USE edudata_insight;
GO

SELECT
    column_id AS orden,
    name AS columna,
    TYPE_NAME(user_type_id) AS tipo_dato
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_trayectoria_2021')
ORDER BY column_id;


SELECT
    column_id,
    name AS nombre_completo
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_trayectoria_2021')
  AND column_id >= 23
ORDER BY column_id;

USE edudata_insight;
GO

SELECT
    t.name AS tabla,
    COUNT(c.column_id) AS cantidad_columnas
FROM sys.tables t
INNER JOIN sys.columns c
    ON t.object_id = c.object_id
WHERE t.name IN (
    'stg_trayectoria_2021',
    'stg_trayectoria_2022',
    'stg_trayectoria_2023',
    'stg_trayectoria_2024'
)
GROUP BY t.name
ORDER BY t.name;


USE edudata_insight;
GO

SELECT
    c.column_id AS orden,
    c.name AS columna_2021,
    c22.name AS columna_2022,
    c23.name AS columna_2023,
    c24.name AS columna_2024
FROM sys.columns c
INNER JOIN sys.columns c22
    ON c22.object_id = OBJECT_ID('dbo.stg_trayectoria_2022')
    AND c22.column_id = c.column_id
INNER JOIN sys.columns c23
    ON c23.object_id = OBJECT_ID('dbo.stg_trayectoria_2023')
    AND c23.column_id = c.column_id
INNER JOIN sys.columns c24
    ON c24.object_id = OBJECT_ID('dbo.stg_trayectoria_2024')
    AND c24.column_id = c.column_id
WHERE c.object_id = OBJECT_ID('dbo.stg_trayectoria_2021')
ORDER BY c.column_id;


USE edudata_insight;
GO

SELECT
    c.column_id AS orden,
    c.name AS columna_2021,
    c22.name AS columna_2022,
    c23.name AS columna_2023,
    c24.name AS columna_2024
FROM sys.columns c
LEFT JOIN sys.columns c22
    ON c22.object_id = OBJECT_ID('dbo.stg_trayectoria_2022')
    AND c22.column_id = c.column_id
LEFT JOIN sys.columns c23
    ON c23.object_id = OBJECT_ID('dbo.stg_trayectoria_2023')
    AND c23.column_id = c.column_id
LEFT JOIN sys.columns c24
    ON c24.object_id = OBJECT_ID('dbo.stg_trayectoria_2024')
    AND c24.column_id = c.column_id
WHERE c.object_id = OBJECT_ID('dbo.stg_trayectoria_2021')
AND (
    c.name <> c22.name OR
    c.name <> c23.name OR
    c.name <> c24.name
)
ORDER BY c.column_id;

USE edudata_insight;
GO

SELECT '2021' AS anio, PromocionGuiada AS valor, COUNT(*) AS cantidad
FROM dbo.stg_trayectoria_2021
GROUP BY PromocionGuiada

UNION ALL

SELECT '2022', PromocionGuiada, COUNT(*)
FROM dbo.stg_trayectoria_2022
GROUP BY PromocionGuiada

UNION ALL

SELECT '2023', Desaprobado, COUNT(*)
FROM dbo.stg_trayectoria_2023
GROUP BY Desaprobado

UNION ALL

SELECT '2024', Desaprobado, COUNT(*)
FROM dbo.stg_trayectoria_2024
GROUP BY Desaprobado;


USE edudata_insight;
GO

SELECT
    '2021' AS anio,
    COUNT(*) AS registros,
    COUNT(DISTINCT TRY_CONVERT(INT, PromocionGuiada)) AS valores_diferentes,
    MIN(TRY_CONVERT(INT, PromocionGuiada)) AS valor_minimo,
    MAX(TRY_CONVERT(INT, PromocionGuiada)) AS valor_maximo
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT
    '2022',
    COUNT(*),
    COUNT(DISTINCT TRY_CONVERT(INT, PromocionGuiada)),
    MIN(TRY_CONVERT(INT, PromocionGuiada)),
    MAX(TRY_CONVERT(INT, PromocionGuiada))
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT
    '2023',
    COUNT(*),
    COUNT(DISTINCT TRY_CONVERT(INT, Desaprobado)),
    MIN(TRY_CONVERT(INT, Desaprobado)),
    MAX(TRY_CONVERT(INT, Desaprobado))
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT
    '2024',
    COUNT(*),
    COUNT(DISTINCT TRY_CONVERT(INT, Desaprobado)),
    MIN(TRY_CONVERT(INT, Desaprobado)),
    MAX(TRY_CONVERT(INT, Desaprobado))
FROM dbo.stg_trayectoria_2024;


USE edudata_insight;
GO

SELECT TOP 10
    '2021' AS anio,
    cod_mod,
    Nombre,
    TotalEstudiantes,
    Aprobado,
    PromocionGuiada AS indicador_columna_20,
    Retirado,
    tot_atraso
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT TOP 10
    '2022',
    cod_mod,
    Nombre,
    TotalEstudiantes,
    Aprobado,
    PromocionGuiada,
    Retirado,
    tot_atraso
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT TOP 10
    '2023',
    cod_mod,
    Nombre,
    TotalEstudiantes,
    Aprobado,
    Desaprobado,
    Retirado,
    tot_atraso
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT TOP 10
    '2024',
    cod_mod,
    Nombre,
    TotalEstudiantes,
    Aprobado,
    Desaprobado,
    Retirado,
    tot_atraso
FROM dbo.stg_trayectoria_2024;




USE edudata_insight;
GO

SELECT
    '2021' AS anio,
    SUM(TRY_CONVERT(BIGINT, TotalEstudiantes)) AS total_estudiantes,
    SUM(TRY_CONVERT(BIGINT, Aprobado)) AS aprobados,
    SUM(TRY_CONVERT(BIGINT, PromocionGuiada)) AS promocion_guiada,
    SUM(TRY_CONVERT(BIGINT, Retirado)) AS retirados,
    SUM(TRY_CONVERT(BIGINT, tot_atraso)) AS total_atraso
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT
    '2022',
    SUM(TRY_CONVERT(BIGINT, TotalEstudiantes)),
    SUM(TRY_CONVERT(BIGINT, Aprobado)),
    SUM(TRY_CONVERT(BIGINT, PromocionGuiada)),
    SUM(TRY_CONVERT(BIGINT, Retirado)),
    SUM(TRY_CONVERT(BIGINT, tot_atraso))
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT
    '2023',
    SUM(TRY_CONVERT(BIGINT, TotalEstudiantes)),
    SUM(TRY_CONVERT(BIGINT, Aprobado)),
    SUM(TRY_CONVERT(BIGINT, Desaprobado)),
    SUM(TRY_CONVERT(BIGINT, Retirado)),
    SUM(TRY_CONVERT(BIGINT, tot_atraso))
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT
    '2024',
    SUM(TRY_CONVERT(BIGINT, TotalEstudiantes)),
    SUM(TRY_CONVERT(BIGINT, Aprobado)),
    SUM(TRY_CONVERT(BIGINT, Desaprobado)),
    SUM(TRY_CONVERT(BIGINT, Retirado)),
    SUM(TRY_CONVERT(BIGINT, tot_atraso))
FROM dbo.stg_trayectoria_2024;

USE edudata_insight;
GO

SELECT
    '2021' AS anio,
    SUM(TRY_CONVERT(BIGINT, Hombre)) AS hombres,
    SUM(TRY_CONVERT(BIGINT, Mujer)) AS mujeres,
    SUM(TRY_CONVERT(BIGINT, TotalEstudiantes)) AS matricula
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT
    '2022',
    SUM(TRY_CONVERT(BIGINT, Hombre)),
    SUM(TRY_CONVERT(BIGINT, Mujer)),
    SUM(TRY_CONVERT(BIGINT, TotalEstudiantes))
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT
    '2023',
    SUM(TRY_CONVERT(BIGINT, Hombre)),
    SUM(TRY_CONVERT(BIGINT, Mujer)),
    SUM(TRY_CONVERT(BIGINT, TotalEstudiantes))
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT
    '2024',
    SUM(TRY_CONVERT(BIGINT, Hombre)),
    SUM(TRY_CONVERT(BIGINT, Mujer)),
    SUM(TRY_CONVERT(BIGINT, TotalEstudiantes))
FROM dbo.stg_trayectoria_2024;

USE edudata_insight;
GO

SELECT
    '2021' AS anio,
    COUNT(*) AS total_registros,
    SUM(CASE
        WHEN TRY_CONVERT(BIGINT, Hombre)
           + TRY_CONVERT(BIGINT, Mujer)
           <> TRY_CONVERT(BIGINT, TotalEstudiantes)
        THEN 1 ELSE 0
    END) AS registros_con_diferencias
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT
    '2022',
    COUNT(*),
    SUM(CASE
        WHEN TRY_CONVERT(BIGINT, Hombre)
           + TRY_CONVERT(BIGINT, Mujer)
           <> TRY_CONVERT(BIGINT, TotalEstudiantes)
        THEN 1 ELSE 0
    END)
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT
    '2023',
    COUNT(*),
    SUM(CASE
        WHEN TRY_CONVERT(BIGINT, Hombre)
           + TRY_CONVERT(BIGINT, Mujer)
           <> TRY_CONVERT(BIGINT, TotalEstudiantes)
        THEN 1 ELSE 0
    END)
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT
    '2024',
    COUNT(*),
    SUM(CASE
        WHEN TRY_CONVERT(BIGINT, Hombre)
           + TRY_CONVERT(BIGINT, Mujer)
           <> TRY_CONVERT(BIGINT, TotalEstudiantes)
        THEN 1 ELSE 0
    END)
FROM dbo.stg_trayectoria_2024;



USE edudata_insight;
GO

SELECT
    '2021' AS anio,
    COUNT(*) AS registros,
    SUM(CASE WHEN TRY_CONVERT(BIGINT, tot_atraso) IS NULL
        THEN 1 ELSE 0 END) AS valores_invalidos,
    SUM(TRY_CONVERT(BIGINT, tot_atraso)) AS total_atraso
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT
    '2022',
    COUNT(*),
    SUM(CASE WHEN TRY_CONVERT(BIGINT, tot_atraso) IS NULL
        THEN 1 ELSE 0 END),
    SUM(TRY_CONVERT(BIGINT, tot_atraso))
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT
    '2023',
    COUNT(*),
    SUM(CASE WHEN TRY_CONVERT(BIGINT, tot_atraso) IS NULL
        THEN 1 ELSE 0 END),
    SUM(TRY_CONVERT(BIGINT, tot_atraso))
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT
    '2024',
    COUNT(*),
    SUM(CASE WHEN TRY_CONVERT(BIGINT, tot_atraso) IS NULL
        THEN 1 ELSE 0 END),
    SUM(TRY_CONVERT(BIGINT, tot_atraso))
FROM dbo.stg_trayectoria_2024;


USE edudata_insight;
GO

INSERT INTO dbo.dim_tiempo (anio, periodo)
SELECT v.anio, 'Anual'
FROM (VALUES
    (2021),
    (2022),
    (2023),
    (2024)
) AS v(anio)
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.dim_tiempo d
    WHERE d.anio = v.anio
);
GO

SELECT *
FROM dbo.dim_tiempo
ORDER BY anio;


USE edudata_insight;
GO

SELECT TOP 10
    COD_DEP,
    D_DEP,
    COD_PROV,
    D_PROV,
    COD_DIST,
    D_DIST,
    UBIGEO
FROM dbo.stg_servicios_educativos;


USE edudata_insight;
GO

SELECT
    column_id AS orden,
    name AS columna,
    TYPE_NAME(user_type_id) AS tipo_dato
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_servicios_educativos')
ORDER BY column_id;

USE edudata_insight;
GO

SELECT
    column_id AS orden,
    name AS columna
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_servicios_educativos')
AND (
    name LIKE '%DEP%'
    OR name LIKE '%PROV%'
    OR name LIKE '%DIST%'
    OR name LIKE '%UBIGEO%'
    OR name LIKE '%LOC%'
)
ORDER BY column_id;



USE edudata_insight;
GO

SELECT
    column_id AS orden,
    name AS columna
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_servicios_educativos')
ORDER BY column_id;



USE edudata_insight;
GO

SELECT TOP 15
    CODGEO,
    D_DPTO,
    D_PROV,
    D_DIST
FROM dbo.stg_servicios_educativos
WHERE CODGEO IS NOT NULL;



USE edudata_insight;
GO

INSERT INTO dbo.dim_ubicacion
    (departamento, provincia, distrito, ubigeo)
SELECT DISTINCT
    LTRIM(RTRIM(D_DPTO)),
    LTRIM(RTRIM(D_PROV)),
    LTRIM(RTRIM(D_DIST)),
    RIGHT('000000' + LTRIM(RTRIM(CODGEO)), 6)
FROM dbo.stg_servicios_educativos
WHERE NULLIF(LTRIM(RTRIM(D_DPTO)), '') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM(D_PROV)), '') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM(D_DIST)), '') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM(CODGEO)), '') IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.dim_ubicacion d
      WHERE d.ubigeo = RIGHT('000000' + LTRIM(RTRIM(CODGEO)), 6)
  );
GO

SELECT COUNT(*) AS total_ubicaciones
FROM dbo.dim_ubicacion;

SELECT TOP 20 *
FROM dbo.dim_ubicacion
ORDER BY departamento, provincia, distrito;



USE edudata_insight;
GO

SELECT
    column_id AS orden,
    name AS columna
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_servicios_educativos')
AND name IN (
    'COD_MOD',
    'NIV_MOD',
    'D_NIV_MOD',
    'GESTION',
    'D_GESTION',
    'D_FORMA'
)
ORDER BY column_id;


USE edudata_insight;
GO

INSERT INTO dbo.dim_servicio
    (codigo_modular, nivel, gestion, modalidad)
SELECT DISTINCT
    LTRIM(RTRIM(COD_MOD)),
    LTRIM(RTRIM(D_NIV_MOD)),
    LTRIM(RTRIM(D_GESTION)),
    LTRIM(RTRIM(D_FORMA))
FROM dbo.stg_servicios_educativos
WHERE NULLIF(LTRIM(RTRIM(COD_MOD)), '') IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.dim_servicio d
      WHERE d.codigo_modular = LTRIM(RTRIM(COD_MOD))
        AND ISNULL(d.nivel, '') = ISNULL(LTRIM(RTRIM(D_NIV_MOD)), '')
        AND ISNULL(d.gestion, '') = ISNULL(LTRIM(RTRIM(D_GESTION)), '')
        AND ISNULL(d.modalidad, '') = ISNULL(LTRIM(RTRIM(D_FORMA)), '')
  );
GO

SELECT COUNT(*) AS total_servicios
FROM dbo.dim_servicio;

SELECT TOP 20 *
FROM dbo.dim_servicio;


USE edudata_insight;
GO

SELECT
    column_id AS orden,
    name AS columna
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_dre_ugel')
ORDER BY column_id;

USE edudata_insight;
GO

SELECT TOP 15
    COD_DRE,
    [DENOMINACIÓN],
    COD_UGEL,
    [DENOMINACIÓN2]
FROM dbo.stg_dre_ugel;


USE edudata_insight;
GO

INSERT INTO dbo.dim_gestion
    (cod_dre, cod_ugel, nombre_ugel)
SELECT DISTINCT
    LTRIM(RTRIM(COD_DRE)),
    LTRIM(RTRIM(COD_UGEL)),
    LTRIM(RTRIM([DENOMINACIÓN2]))
FROM dbo.stg_dre_ugel
WHERE NULLIF(LTRIM(RTRIM(COD_DRE)), '') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM(COD_UGEL)), '') IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.dim_gestion d
      WHERE d.cod_ugel = LTRIM(RTRIM(COD_UGEL))
  );
GO

SELECT COUNT(*) AS total_gestiones
FROM dbo.dim_gestion;

SELECT *
FROM dbo.dim_gestion
ORDER BY cod_dre, cod_ugel;


USE edudata_insight;
GO

SELECT TOP 10
    COD_MOD,
    D_NIV_MOD,
    D_GESTION,
    D_FORMA,
    CODGEO,
    D_DPTO,
    D_PROV,
    D_DIST
FROM dbo.stg_servicios_educativos;


USE edudata_insight;
GO

SELECT TOP 15
    COD_MOD,
    CODDII,
    D_DREUGEL,
    COD_TUR,
    D_COD_TUR
FROM dbo.stg_servicios_educativos;


USE edudata_insight;
GO

SELECT
    column_id AS orden,
    name AS columna
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_servicios_educativos')
AND (
    name LIKE '%COD%'
    OR name LIKE '%DRE%'
    OR name LIKE '%UGEL%'
)
ORDER BY column_id;

USE edudata_insight;
GO

SELECT TOP 20
    COD_MOD,
    CODOIII,
    D_DREUGEL
FROM dbo.stg_servicios_educativos;


USE edudata_insight;
GO

SELECT
    column_id,
    QUOTENAME(name) AS nombre_exacto
FROM sys.columns
WHERE object_id = OBJECT_ID('dbo.stg_servicios_educativos')
AND column_id BETWEEN 20 AND 25;

USE edudata_insight;
GO

SELECT TOP 15
    COD_MOD,
    [CODOOII],
    D_DREUGEL
FROM dbo.stg_servicios_educativos;


USE edudata_insight;
GO

WITH servicios AS (
    SELECT DISTINCT LTRIM(RTRIM(COD_MOD)) AS cod_mod
    FROM dbo.stg_servicios_educativos
),
trayectoria AS (
    SELECT '2021' AS anio, cod_mod
    FROM dbo.stg_trayectoria_2021
    UNION ALL
    SELECT '2022', cod_mod
    FROM dbo.stg_trayectoria_2022
    UNION ALL
    SELECT '2023', cod_mod
    FROM dbo.stg_trayectoria_2023
    UNION ALL
    SELECT '2024', cod_mod
    FROM dbo.stg_trayectoria_2024
)
SELECT
    t.anio,
    COUNT(*) AS total_registros,
    SUM(CASE WHEN s.cod_mod IS NOT NULL THEN 1 ELSE 0 END)
        AS registros_con_servicio
FROM trayectoria t
LEFT JOIN servicios s
    ON LTRIM(RTRIM(t.cod_mod)) = s.cod_mod
GROUP BY t.anio
ORDER BY t.anio;

USE edudata_insight;
GO

SELECT TOP 20
    t.cod_mod AS codigo_trayectoria,
    s.COD_MOD AS codigo_servicio
FROM dbo.stg_trayectoria_2021 t
LEFT JOIN dbo.stg_servicios_educativos s
    ON LTRIM(RTRIM(t.cod_mod)) =
       LTRIM(RTRIM(s.COD_MOD))
WHERE s.COD_MOD IS NULL;

USE edudata_insight;
GO




SELECT TOP 20
    cod_mod,
    anexo,
    Nombre,
    gestion,
    id_nivel,
    dsc_nivel
FROM dbo.stg_trayectoria_2021;


USE edudata_insight;
GO

SELECT TOP 20
    t.cod_mod AS codigo_trayectoria,
    t.anexo,
    t.Nombre AS nombre_trayectoria,
    s.COD_MOD AS codigo_servicio,
    s.D_NIV_MOD AS nivel_servicio,
    s.D_DREUGEL AS ugel
FROM dbo.stg_trayectoria_2021 t
LEFT JOIN dbo.stg_servicios_educativos s
    ON UPPER(LTRIM(RTRIM(t.Nombre))) =
       UPPER(LTRIM(RTRIM(s.CEN_EDU)))
WHERE t.Nombre LIKE '%LUCEROS%';



USE edudata_insight;
GO

SELECT TOP 30
    t.cod_mod AS codigo_original,
    RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
        AS codigo_completado,
    s.COD_MOD AS codigo_catalogo
FROM dbo.stg_trayectoria_2021 t
LEFT JOIN dbo.stg_servicios_educativos s
    ON LTRIM(RTRIM(s.COD_MOD)) =
       RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
WHERE t.cod_mod IS NOT NULL;


USE edudata_insight;
GO

SELECT
    t.name AS tabla,
    c.column_id AS orden,
    c.name AS columna
FROM sys.tables t
INNER JOIN sys.columns c
    ON t.object_id = c.object_id
WHERE t.name IN (
    'stg_desercion_primaria',
    'stg_desercion_secundaria'
)
ORDER BY t.name, c.column_id;


USE edudata_insight;
GO

SELECT TOP 10 *
FROM dbo.stg_desercion_primaria;

SELECT TOP 10 *
FROM dbo.stg_desercion_secundaria;



USE edudata_insight;
GO

-- Mostrar las tablas de preparación y sus registros
CREATE TABLE #ResumenStaging (
    NombreTabla VARCHAR(200),
    TotalRegistros BIGINT
);

DECLARE @Tabla NVARCHAR(200);
DECLARE @SQL NVARCHAR(MAX);

DECLARE cursor_staging CURSOR FAST_FORWARD FOR
SELECT TABLE_SCHEMA + '.' + TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
  AND TABLE_NAME LIKE 'stg[_]%'
ORDER BY TABLE_NAME;

OPEN cursor_staging;

FETCH NEXT FROM cursor_staging INTO @Tabla;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @SQL = N'
        INSERT INTO #ResumenStaging
        SELECT @Nombre, COUNT_BIG(*)
        FROM ' + QUOTENAME(PARSENAME(@Tabla, 2)) + N'.'
              + QUOTENAME(PARSENAME(@Tabla, 1)) + N';';

    EXEC sp_executesql
        @SQL,
        N'@Nombre VARCHAR(200)',
        @Nombre = @Tabla;

    FETCH NEXT FROM cursor_staging INTO @Tabla;
END;

CLOSE cursor_staging;
DEALLOCATE cursor_staging;

SELECT NombreTabla, TotalRegistros
FROM #ResumenStaging
ORDER BY NombreTabla;

DROP TABLE #ResumenStaging;


USE edudata_insight;
GO

SELECT 'dim_tiempo' AS Tabla, COUNT(*) AS TotalRegistros
FROM dbo.dim_tiempo

UNION ALL

SELECT 'dim_ubicacion', COUNT(*)
FROM dbo.dim_ubicacion

UNION ALL

SELECT 'dim_servicio', COUNT(*)
FROM dbo.dim_servicio

UNION ALL

SELECT 'dim_gestion', COUNT(*)
FROM dbo.dim_gestion;


USE edudata_insight;
GO

SELECT 'hecho_trayectoria' AS Tabla,
       COUNT(*) AS TotalRegistros
FROM dbo.hecho_trayectoria

UNION ALL

SELECT 'hecho_desercion',
       COUNT(*)
FROM dbo.hecho_desercion;




USE edudata_insight;
GO

-- Revisar columnas de matrícula y trayectoria
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'stg_trayectoria_2021'
ORDER BY ORDINAL_POSITION;

-- Revisar columnas de deserción primaria
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'stg_desercion_primaria'
ORDER BY ORDINAL_POSITION;

-- Revisar columnas de deserción secundaria
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'stg_desercion_secundaria'
ORDER BY ORDINAL_POSITION;



USE edudata_insight;
GO

-- Muestra de matrícula y trayectoria
SELECT TOP 10 *
FROM dbo.stg_trayectoria_2021;

-- Muestra de deserción primaria
SELECT TOP 10 *
FROM dbo.stg_desercion_primaria;

-- Muestra de deserción secundaria
SELECT TOP 10 *
FROM dbo.stg_desercion_secundaria;



USE edudata_insight;
GO

SELECT
    TABLE_NAME,
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'stg_trayectoria_2021',
    'stg_trayectoria_2022',
    'stg_trayectoria_2023',
    'stg_trayectoria_2024'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;



USE edudata_insight;
GO

SELECT
    ORDINAL_POSITION,
    TABLE_NAME,
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'stg_trayectoria_2021',
    'stg_trayectoria_2022',
    'stg_trayectoria_2023',
    'stg_trayectoria_2024'
)
AND ORDINAL_POSITION IN (
    SELECT ORDINAL_POSITION
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME IN (
        'stg_trayectoria_2021',
        'stg_trayectoria_2022',
        'stg_trayectoria_2023',
        'stg_trayectoria_2024'
    )
    GROUP BY ORDINAL_POSITION
    HAVING COUNT(DISTINCT COLUMN_NAME) > 1
)
ORDER BY ORDINAL_POSITION, TABLE_NAME;


USE edudata_insight;
GO

SELECT
    '2021' AS Anio,
    COUNT(*) AS Registros,
    SUM(TRY_CONVERT(BIGINT, PromocionGuiada))
        AS TotalPromocionGuiada
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT
    '2022',
    COUNT(*),
    SUM(TRY_CONVERT(BIGINT, PromocionGuiada))
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT
    '2023',
    COUNT(*),
    SUM(TRY_CONVERT(BIGINT, Desaprobado))
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT
    '2024',
    COUNT(*),
    SUM(TRY_CONVERT(BIGINT, Desaprobado))
FROM dbo.stg_trayectoria_2024;



USE edudata_insight;
GO

-- 1. Revisar los datos de servicios educativos
SELECT TOP 10 *
FROM dbo.stg_servicios_educativos;

-- 2. Revisar las dimensiones
SELECT TOP 5 * FROM dbo.dim_tiempo;
SELECT TOP 5 * FROM dbo.dim_ubicacion;
SELECT TOP 5 * FROM dbo.dim_servicio;
SELECT TOP 5 * FROM dbo.dim_gestion;

-- 3. Revisar los datos de DRE y UGEL
SELECT TOP 10 *
FROM dbo.stg_dre_ugel;



USE edudata_insight;
GO

-- Columnas de servicios educativos
SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'stg_servicios_educativos'
ORDER BY ORDINAL_POSITION;

-- Columnas de DRE y UGEL
SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'stg_dre_ugel'
ORDER BY ORDINAL_POSITION;



USE edudata_insight;
GO

SELECT
    TABLE_NAME,
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'stg_servicios_educativos',
    'stg_dre_ugel'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;


USE edudata_insight;
GO

SELECT
    COUNT(*) AS TotalTrayectoria,
    COUNT(s.codigo_modular) AS Coincidencias,
    COUNT(*) - COUNT(s.codigo_modular) AS SinCoincidencia
FROM dbo.stg_trayectoria_2021 t
LEFT JOIN dbo.dim_servicio s
    ON LTRIM(RTRIM(t.cod_mod)) =
       LTRIM(RTRIM(s.codigo_modular));

	   
USE edudata_insight;
GO

-- Revisar códigos de trayectoria que no coinciden
SELECT TOP 20
    t.cod_mod,
    LEN(LTRIM(RTRIM(t.cod_mod))) AS Longitud,
    s.codigo_modular
FROM dbo.stg_trayectoria_2021 t
LEFT JOIN dbo.dim_servicio s
    ON LTRIM(RTRIM(t.cod_mod)) =
       LTRIM(RTRIM(s.codigo_modular))
WHERE s.codigo_modular IS NULL;

-- Revisar códigos de servicios educativos
SELECT TOP 20
    codigo_modular,
    LEN(codigo_modular) AS Longitud
FROM dbo.dim_servicio
ORDER BY codigo_modular;


USE edudata_insight;
GO

SELECT
    COUNT(*) AS TotalTrayectoria,
    SUM(CASE
        WHEN s.codigo_modular IS NOT NULL THEN 1
        ELSE 0
    END) AS CoincidenciasNormalizadas
FROM dbo.stg_trayectoria_2021 t
LEFT JOIN dbo.dim_servicio s
    ON RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
       = LTRIM(RTRIM(s.codigo_modular));

	   

USE edudata_insight;
GO

-- Verificar códigos duplicados en dim_servicio
SELECT
    codigo_modular,
    COUNT(*) AS Cantidad
FROM dbo.dim_servicio
GROUP BY codigo_modular
HAVING COUNT(*) > 1;
GO

-- Verificar coincidencias sin errores de agregación
WITH Validacion AS (
    SELECT
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM dbo.dim_servicio s
                WHERE s.codigo_modular =
                    RIGHT(
                        '0000000' + LTRIM(RTRIM(t.cod_mod)),
                        7
                    )
            )
            THEN 1
            ELSE 0
        END AS Coincide
    FROM dbo.stg_trayectoria_2021 t
)
SELECT
    COUNT(*) AS TotalTrayectoria,
    SUM(Coincide) AS Coincidencias,
    COUNT(*) - SUM(Coincide) AS SinCoincidencia
FROM Validacion;

USE edudata_insight;
GO

SELECT *
FROM dbo.dim_servicio
WHERE codigo_modular = '1347194';


USE edudata_insight;
GO

SELECT *
FROM dbo.dim_servicio
WHERE codigo_modular = '1347194';




USE edudata_insight;
GO

SELECT TOP 20
    t.cod_mod,
    t.gestion,
    RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
        AS CodigoNormalizado
FROM dbo.stg_trayectoria_2021 t
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.dim_servicio s
    WHERE s.codigo_modular =
        RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
)
ORDER BY t.cod_mod;


USE edudata_insight;
GO

-- Buscar códigos en el archivo original
SELECT
    COD_MOD,
    CEN_EDU,
    D_GESTION,
    D_NIV_MOD
FROM dbo.stg_servicios_educativos
WHERE LTRIM(RTRIM(COD_MOD)) IN (
    '1000009',
    '1000199',
    '1000470',
    '1000561',
    '1000926'
);

-- Buscar los mismos códigos en la dimensión
SELECT *
FROM dbo.dim_servicio
WHERE codigo_modular IN (
    '1000009',
    '1000199',
    '1000470',
    '1000561',
    '1000926'
);




USE edudata_insight;
GO

WITH CodigosTrayectoria AS (
    SELECT DISTINCT
        RIGHT('0000000' + LTRIM(RTRIM(cod_mod)), 7)
        AS codigo
    FROM dbo.stg_trayectoria_2021
    WHERE cod_mod IS NOT NULL
),
CodigosServicios AS (
    SELECT DISTINCT
        LTRIM(RTRIM(codigo_modular)) AS codigo
    FROM dbo.dim_servicio
)
SELECT
    COUNT(*) AS TotalCodigosTrayectoria,
    SUM(CASE WHEN s.codigo IS NOT NULL
        THEN 1 ELSE 0 END) AS CodigosEncontrados,
    SUM(CASE WHEN s.codigo IS NULL
        THEN 1 ELSE 0 END) AS CodigosNoEncontrados
FROM CodigosTrayectoria t
LEFT JOIN CodigosServicios s
    ON t.codigo = s.codigo;

	
USE edudata_insight;
GO

SELECT TOP 20
    t.cod_mod,
    COUNT(*) AS CantidadRegistros
FROM dbo.stg_trayectoria_2021 t
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.dim_servicio s
    WHERE s.codigo_modular =
        RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
)
GROUP BY t.cod_mod
ORDER BY CantidadRegistros DESC;




USE edudata_insight;
GO

-- 1. Columnas de hecho_trayectoria
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'hecho_trayectoria'
ORDER BY ORDINAL_POSITION;
GO

-- 2. Relaciones de hecho_trayectoria
SELECT
    fk.name AS NombreRestriccion,
    COL_NAME(fkc.parent_object_id,
             fkc.parent_column_id) AS ColumnaOrigen,
    OBJECT_NAME(fkc.referenced_object_id) AS TablaDestino,
    COL_NAME(fkc.referenced_object_id,
             fkc.referenced_column_id) AS ColumnaDestino
FROM sys.foreign_key_columns fkc
INNER JOIN sys.foreign_keys fk
    ON fkc.constraint_object_id = fk.object_id
WHERE fkc.parent_object_id =
    OBJECT_ID('dbo.hecho_trayectoria');
GO




USE edudata_insight;
GO

SELECT TOP 5 *
FROM dbo.stg_servicios_educativos;

SELECT TOP 10 *
FROM dbo.dim_gestion;

SELECT TOP 10 *
FROM dbo.dim_ubicacion;



USE edudata_insight;
GO

SELECT TOP 15
    COD_MOD,
    CEN_EDU,
    D_DPTO,
    D_PROV,
    D_DIST,
    D_REGION,
    D_DREUGEL,
    GESTION,
    D_GESTION
FROM dbo.stg_servicios_educativos;


USE edudata_insight;
GO

SELECT
    COUNT(*) AS TotalServicios,
    SUM(CASE WHEN u.id_ubicacion IS NOT NULL
        THEN 1 ELSE 0 END) AS UbicacionesEncontradas,
    SUM(CASE WHEN g.id_gestion IS NOT NULL
        THEN 1 ELSE 0 END) AS GestionesEncontradas
FROM dbo.stg_servicios_educativos e

LEFT JOIN dbo.dim_ubicacion u
    ON UPPER(LTRIM(RTRIM(e.D_DPTO))) =
       UPPER(LTRIM(RTRIM(u.departamento)))
   AND UPPER(LTRIM(RTRIM(e.D_PROV))) =
       UPPER(LTRIM(RTRIM(u.provincia)))
   AND UPPER(LTRIM(RTRIM(e.D_DIST))) =
       UPPER(LTRIM(RTRIM(u.distrito)))

LEFT JOIN dbo.dim_gestion g
    ON UPPER(LTRIM(RTRIM(e.D_DREUGEL))) =
       UPPER(LTRIM(RTRIM(g.nombre_ugel)));




USE edudata_insight;
GO

WITH Validacion AS (
    SELECT
        CASE WHEN EXISTS (
            SELECT 1
            FROM dbo.dim_ubicacion u
            WHERE UPPER(LTRIM(RTRIM(u.departamento))) =
                  UPPER(LTRIM(RTRIM(e.D_DPTO)))
              AND UPPER(LTRIM(RTRIM(u.provincia))) =
                  UPPER(LTRIM(RTRIM(e.D_PROV)))
              AND UPPER(LTRIM(RTRIM(u.distrito))) =
                  UPPER(LTRIM(RTRIM(e.D_DIST)))
        ) THEN 1 ELSE 0 END AS UbicacionOK,

        CASE WHEN EXISTS (
            SELECT 1
            FROM dbo.dim_gestion g
            WHERE UPPER(LTRIM(RTRIM(g.nombre_ugel))) =
                  UPPER(LTRIM(RTRIM(e.D_DREUGEL)))
        ) THEN 1 ELSE 0 END AS GestionOK

    FROM dbo.stg_servicios_educativos e
)
SELECT
    COUNT(*) AS TotalServicios,
    SUM(UbicacionOK) AS UbicacionesEncontradas,
    SUM(GestionOK) AS GestionesEncontradas,
    SUM(CASE WHEN UbicacionOK = 0 THEN 1 ELSE 0 END)
        AS UbicacionesSinCoincidencia,
    SUM(CASE WHEN GestionOK = 0 THEN 1 ELSE 0 END)
        AS GestionesSinCoincidencia
FROM Validacion;

USE edudata_insight;
GO

SELECT
    fk.name AS Restriccion,
    fk.is_disabled AS Deshabilitada,
    fk.is_not_trusted AS NoVerificada
FROM sys.foreign_keys fk
WHERE fk.parent_object_id =
    OBJECT_ID('dbo.hecho_trayectoria');



USE edudata_insight;
GO

SELECT
    codigo_modular,
    nivel,
    gestion,
    modalidad,
    COUNT(*) AS Cantidad
FROM dbo.dim_servicio
GROUP BY
    codigo_modular,
    nivel,
    gestion,
    modalidad
HAVING COUNT(*) > 1;



USE edudata_insight;
GO

SELECT TOP 20
    t.cod_mod,
    t.gestion,
    s.id_servicio,
    u.id_ubicacion,
    g.id_gestion,
    ti.id_tiempo
FROM dbo.stg_trayectoria_2021 t

INNER JOIN dbo.dim_servicio s
    ON s.codigo_modular =
       RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
   AND UPPER(LTRIM(RTRIM(s.gestion))) =
       UPPER(LTRIM(RTRIM(t.gestion)))

INNER JOIN dbo.stg_servicios_educativos e
    ON LTRIM(RTRIM(e.COD_MOD)) =
       LTRIM(RTRIM(s.codigo_modular))
   AND UPPER(LTRIM(RTRIM(e.D_GESTION))) =
       UPPER(LTRIM(RTRIM(s.gestion)))

INNER JOIN dbo.dim_ubicacion u
    ON UPPER(LTRIM(RTRIM(u.departamento))) =
       UPPER(LTRIM(RTRIM(e.D_DPTO)))
   AND UPPER(LTRIM(RTRIM(u.provincia))) =
       UPPER(LTRIM(RTRIM(e.D_PROV)))
   AND UPPER(LTRIM(RTRIM(u.distrito))) =
       UPPER(LTRIM(RTRIM(e.D_DIST)))

INNER JOIN dbo.dim_gestion g
    ON UPPER(LTRIM(RTRIM(g.nombre_ugel))) =
       UPPER(LTRIM(RTRIM(e.D_DREUGEL)))

INNER JOIN dbo.dim_tiempo ti
    ON ti.anio = 2021;


	
USE edudata_insight;
GO

SELECT
    COD_MOD,
    D_GESTION,
    COUNT(*) AS Cantidad
FROM dbo.stg_servicios_educativos
GROUP BY
    COD_MOD,
    D_GESTION
HAVING COUNT(*) > 1
ORDER BY Cantidad DESC;



USE edudata_insight;
GO

-- Revisar el código en servicios educativos
SELECT *
FROM dbo.stg_servicios_educativos
WHERE COD_MOD = '1066018';

-- Revisar el código en la dimensión
SELECT *
FROM dbo.dim_servicio
WHERE codigo_modular = '1066018';

-- Revisar el código en trayectoria
SELECT *
FROM dbo.stg_trayectoria_2021
WHERE cod_mod = '1066018';



USE edudata_insight;
GO

SELECT
    COD_MOD,
    COUNT(*) AS TotalRegistros,
    COUNT(DISTINCT
        CONCAT(
            D_DPTO, '|',
            D_PROV, '|',
            D_DIST, '|',
            DIR_CEN
        )
    ) AS UbicacionesDistintas
FROM dbo.stg_servicios_educativos
GROUP BY COD_MOD
HAVING COUNT(DISTINCT
        CONCAT(
            D_DPTO, '|',
            D_PROV, '|',
            D_DIST, '|',
            DIR_CEN
        )
    ) > 1
ORDER BY TotalRegistros DESC;



USE edudata_insight;
GO

SELECT *
FROM dbo.dim_tiempo
ORDER BY anio;


USE edudata_insight;
GO

-- Cargar trayectoria educativa
INSERT INTO dbo.hecho_trayectoria
(
    fk_tiempo,
    fk_ubicacion,
    fk_servicio,
    fk_gestion,
    matricula_total,
    hombres,
    mujeres,
    atraso,
    aprobados
)
SELECT
    dt.id_tiempo,
    du.id_ubicacion,
    ds.id_servicio,
    dg.id_gestion,
    TRY_CONVERT(INT, t.TotalEstudiantes),
    TRY_CONVERT(INT, t.Hombre),
    TRY_CONVERT(INT, t.Mujer),
    TRY_CONVERT(INT, t.tot_atraso),
    TRY_CONVERT(INT, t.Aprobado)
FROM
(
    SELECT 2021 AS anio, * FROM dbo.stg_trayectoria_2021
    UNION ALL
    SELECT 2022 AS anio, * FROM dbo.stg_trayectoria_2022
    UNION ALL
    SELECT 2023 AS anio, * FROM dbo.stg_trayectoria_2023
    UNION ALL
    SELECT 2024 AS anio, * FROM dbo.stg_trayectoria_2024
) t
INNER JOIN dbo.dim_tiempo dt
    ON dt.anio = t.anio
INNER JOIN dbo.dim_servicio ds
    ON ds.codigo_modular =
       RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
INNER JOIN dbo.dim_gestion dg
    ON 1 = 1
INNER JOIN dbo.dim_ubicacion du
    ON 1 = 1
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.hecho_trayectoria h
    WHERE h.fk_tiempo = dt.id_tiempo
      AND h.fk_servicio = ds.id_servicio
);
GO

SELECT TOP 1 * FROM dbo.stg_trayectoria_2021;


SELECT TOP 5
    COD_MOD,
    NIV_MOD,
    D_NIV_MOD,
    GESTION,
    D_GESTION,
    D_DPTO,
    D_PROV,
    D_DIST,
    D_DREUGEL
FROM dbo.stg_servicios_educativos;

USE edudata_insight;
GO

SELECT
    COUNT(*) AS total_registros,
    SUM(CASE WHEN s.COD_MOD IS NOT NULL THEN 1 ELSE 0 END) AS coincidencias,
    SUM(CASE WHEN s.COD_MOD IS NULL THEN 1 ELSE 0 END) AS sin_coincidencia
FROM dbo.stg_trayectoria_2021 t
LEFT JOIN dbo.stg_servicios_educativos s
    ON RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
     = RIGHT('0000000' + LTRIM(RTRIM(s.COD_MOD)), 7);

	 
USE edudata_insight;
GO

;WITH Trayectoria AS
(
    SELECT 2021 AS anio, cod_mod, gestion, dsc_nivel,
           TotalEstudiantes, Hombre, Mujer, Aprobado, tot_atraso
    FROM dbo.stg_trayectoria_2021

    UNION ALL

    SELECT 2022, cod_mod, gestion, dsc_nivel,
           TotalEstudiantes, Hombre, Mujer, Aprobado, tot_atraso
    FROM dbo.stg_trayectoria_2022

    UNION ALL

    SELECT 2023, cod_mod, gestion, dsc_nivel,
           TotalEstudiantes, Hombre, Mujer, Aprobado, tot_atraso
    FROM dbo.stg_trayectoria_2023

    UNION ALL

    SELECT 2024, cod_mod, gestion, dsc_nivel,
           TotalEstudiantes, Hombre, Mujer, Aprobado, tot_atraso
    FROM dbo.stg_trayectoria_2024
),
Servicios AS
(
    SELECT DISTINCT
        RIGHT('0000000' + LTRIM(RTRIM(COD_MOD)), 7) AS cod_mod,
        LTRIM(RTRIM(D_NIV_MOD)) AS nivel,
        LTRIM(RTRIM(D_GESTION)) AS gestion,
        UPPER(LTRIM(RTRIM(D_DPTO))) AS departamento,
        UPPER(LTRIM(RTRIM(D_PROV))) AS provincia,
        UPPER(LTRIM(RTRIM(D_DIST))) AS distrito,
        LTRIM(RTRIM(D_DREUGEL)) AS ugel
    FROM dbo.stg_servicios_educativos
),
ServiciosUnicos AS
(
    SELECT *
    FROM
    (
        SELECT *,
            COUNT(*) OVER (
                PARTITION BY cod_mod, nivel, gestion
            ) AS cantidad
        FROM Servicios
    ) X
    WHERE cantidad = 1
),
DatosRelacionados AS
(
    SELECT
        dt.id_tiempo,
        du.id_ubicacion,
        ds.id_servicio,
        dg.id_gestion,
        TRY_CONVERT(INT, t.TotalEstudiantes) AS matricula,
        TRY_CONVERT(INT, t.Hombre) AS hombres,
        TRY_CONVERT(INT, t.Mujer) AS mujeres,
        TRY_CONVERT(INT, t.tot_atraso) AS atraso,
        TRY_CONVERT(INT, t.Aprobado) AS aprobados
    FROM Trayectoria t
    INNER JOIN dbo.dim_tiempo dt
        ON dt.anio = t.anio
    INNER JOIN ServiciosUnicos s
        ON s.cod_mod =
           RIGHT('0000000' + LTRIM(RTRIM(t.cod_mod)), 7)
       AND UPPER(LTRIM(RTRIM(s.nivel))) =
           UPPER(LTRIM(RTRIM(t.dsc_nivel)))
       AND UPPER(LTRIM(RTRIM(s.gestion))) =
           UPPER(LTRIM(RTRIM(t.gestion)))
    INNER JOIN dbo.dim_servicio ds
        ON RIGHT('0000000' + LTRIM(RTRIM(ds.codigo_modular)), 7)
           = s.cod_mod
       AND UPPER(LTRIM(RTRIM(ds.nivel))) = UPPER(s.nivel)
       AND UPPER(LTRIM(RTRIM(ds.gestion))) = UPPER(s.gestion)
    INNER JOIN dbo.dim_ubicacion du
        ON UPPER(LTRIM(RTRIM(du.departamento))) = s.departamento
       AND UPPER(LTRIM(RTRIM(du.provincia))) = s.provincia
       AND UPPER(LTRIM(RTRIM(du.distrito))) = s.distrito
    INNER JOIN dbo.dim_gestion dg
        ON UPPER(LTRIM(RTRIM(dg.nombre_ugel))) =
           UPPER(LTRIM(RTRIM(s.ugel))
)
)
INSERT INTO dbo.hecho_trayectoria
(
    fk_tiempo,
    fk_ubicacion,
    fk_servicio,
    fk_gestion,
    matricula_total,
    hombres,
    mujeres,
    atraso,
    aprobados
)
SELECT
    d.id_tiempo,
    d.id_ubicacion,
    d.id_servicio,
    d.id_gestion,
    d.matricula,
    d.hombres,
    d.mujeres,
    d.atraso,
    d.aprobados
FROM DatosRelacionados d
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.hecho_trayectoria h
    WHERE h.fk_tiempo = d.id_tiempo
      AND h.fk_ubicacion = d.id_ubicacion
      AND h.fk_servicio = d.id_servicio
      AND h.fk_gestion = d.id_gestion
      AND ISNULL(h.matricula_total, -1) = ISNULL(d.matricula, -1)
      AND ISNULL(h.hombres, -1) = ISNULL(d.hombres, -1)
      AND ISNULL(h.mujeres, -1) = ISNULL(d.mujeres, -1)
      AND ISNULL(h.atraso, -1) = ISNULL(d.atraso, -1)
      AND ISNULL(h.aprobados, -1) = ISNULL(d.aprobados, -1)
);
GO

SELECT
    dt.anio,
    COUNT(*) AS registros_cargados
FROM dbo.hecho_trayectoria h
INNER JOIN dbo.dim_tiempo dt
    ON h.fk_tiempo = dt.id_tiempo
GROUP BY dt.anio
ORDER BY dt.anio;
GO


USE edudata_insight;
GO

-- 1. Adaptar la tabla al nivel de detalle de la fuente
IF COL_LENGTH('dbo.hecho_desercion', 'nivel_educativo') IS NULL
BEGIN
    ALTER TABLE dbo.hecho_desercion
    ADD nivel_educativo VARCHAR(30) NULL;
END;
GO

-- El archivo no identifica el año ni el servicio o UGEL.
-- Por eso esas relaciones quedan como NULL, sin inventar información.
ALTER TABLE dbo.hecho_desercion
ALTER COLUMN fk_tiempo INT NULL;
GO

ALTER TABLE dbo.hecho_desercion
ALTER COLUMN fk_servicio INT NULL;
GO

ALTER TABLE dbo.hecho_desercion
ALTER COLUMN fk_gestion INT NULL;
GO

-- 2. Unificar los registros de primaria y secundaria
;WITH Desercion AS
(
    SELECT
        'Primaria' AS nivel,
        RIGHT('000000' + LTRIM(RTRIM(ubigeo)), 6) AS ubigeo,
        TRY_CONVERT(INT, desertor) AS total_desertores,
        TRY_CONVERT(INT, denominador) AS denominador,
        TRY_CONVERT(DECIMAL(5,2),
            REPLACE(LTRIM(RTRIM(Tasa)), ',', '.')) AS tasa
    FROM dbo.stg_desercion_primaria

    UNION ALL

    SELECT
        'Secundaria',
        RIGHT('000000' + LTRIM(RTRIM(ubigeo)), 6),
        TRY_CONVERT(INT, desertor),
        TRY_CONVERT(INT, denominador),
        TRY_CONVERT(DECIMAL(5,2),
            REPLACE(LTRIM(RTRIM(Tasa)), ',', '.'))
    FROM dbo.stg_desercion_secundaria
)
INSERT INTO dbo.hecho_desercion
(
    fk_tiempo,
    fk_ubicacion,
    fk_servicio,
    fk_gestion,
    total_desertores,
    tasa_desercion,
    nivel_educativo
)
SELECT
    NULL,
    du.id_ubicacion,
    NULL,
    NULL,
    d.total_desertores,
    d.tasa,
    d.nivel
FROM Desercion d
INNER JOIN dbo.dim_ubicacion du
    ON RIGHT('000000' + LTRIM(RTRIM(du.ubigeo)), 6) = d.ubigeo
WHERE d.total_desertores IS NOT NULL
  AND d.tasa IS NOT NULL
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.hecho_desercion h
      WHERE h.fk_ubicacion = du.id_ubicacion
        AND h.nivel_educativo = d.nivel
        AND h.total_desertores = d.total_desertores
        AND h.tasa_desercion = d.tasa
  );
GO

-- 3. Verificar la carga final
SELECT
    nivel_educativo,
    COUNT(*) AS registros_cargados,
    SUM(total_desertores) AS total_desertores,
    AVG(tasa_desercion) AS tasa_promedio
FROM dbo.hecho_desercion
GROUP BY nivel_educativo;
GO


USE edudata_insight;
GO

SELECT
    'hecho_trayectoria' AS tabla,
    COUNT(*) AS total_registros
FROM dbo.hecho_trayectoria

UNION ALL

SELECT
    'hecho_desercion',
    COUNT(*)
FROM dbo.hecho_desercion;
GO

-- Verificar registros de trayectoria por año
SELECT
    dt.anio,
    COUNT(*) AS registros
FROM dbo.hecho_trayectoria h
INNER JOIN dbo.dim_tiempo dt
    ON h.fk_tiempo = dt.id_tiempo
GROUP BY dt.anio
ORDER BY dt.anio;
GO


USE edudata_insight;
GO

SELECT
    'hecho_trayectoria' AS tabla,
    COUNT(*) AS total_registros
FROM dbo.hecho_trayectoria

UNION ALL

SELECT
    'hecho_desercion' AS tabla,
    COUNT(*) AS total_registros
FROM dbo.hecho_desercion;
GO


USE edudata_insight;
GO

SELECT
    dt.anio,
    COUNT(*) AS registros
FROM dbo.hecho_trayectoria h
INNER JOIN dbo.dim_tiempo dt
    ON h.fk_tiempo = dt.id_tiempo
GROUP BY dt.anio
ORDER BY dt.anio;
GO

USE edudata_insight;
GO

IF COL_LENGTH('dbo.hecho_desercion', 'nivel_educativo') IS NULL
BEGIN
    ALTER TABLE dbo.hecho_desercion
    ADD nivel_educativo VARCHAR(30) NULL;
END;
GO

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'hecho_desercion'
ORDER BY ORDINAL_POSITION;
GO

SELECT COL_LENGTH(
    'dbo.hecho_desercion',
    'nivel_educativo'
) AS columna_nivel_educativo;


EXEC sp_help 'dbo.hecho_desercion';

USE edudata_insight;
GO

SELECT
    COUNT(*) AS total_registros,
    COUNT(nivel_educativo) AS registros_con_nivel
FROM dbo.hecho_desercion;
GO


USE edudata_insight;
GO

SELECT 'stg_trayectoria_2021' AS tabla,
       COUNT(*) AS total_registros
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT 'stg_trayectoria_2022', COUNT(*)
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT 'stg_trayectoria_2023', COUNT(*)
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT 'stg_trayectoria_2024', COUNT(*)
FROM dbo.stg_trayectoria_2024

UNION ALL

SELECT 'stg_servicios_educativos', COUNT(*)
FROM dbo.stg_servicios_educativos

UNION ALL

SELECT 'stg_dre_ugel', COUNT(*)
FROM dbo.stg_dre_ugel

UNION ALL

SELECT 'stg_desercion_primaria', COUNT(*)
FROM dbo.stg_desercion_primaria

UNION ALL

SELECT 'stg_desercion_secundaria', COUNT(*)
FROM dbo.stg_desercion_secundaria;
GO


USE edudata_insight;
GO

-- Cantidad de registros en las tablas de hechos
SELECT
    'hecho_trayectoria' AS tabla,
    COUNT(*) AS total_registros
FROM dbo.hecho_trayectoria

UNION ALL

SELECT
    'hecho_desercion',
    COUNT(*)
FROM dbo.hecho_desercion;
GO

-- Registros de trayectoria por año
SELECT
    dt.anio,
    COUNT(*) AS registros
FROM dbo.hecho_trayectoria ht
INNER JOIN dbo.dim_tiempo dt
    ON ht.fk_tiempo = dt.id_tiempo
GROUP BY dt.anio
ORDER BY dt.anio;
GO

-- Registros de deserción por nivel educativo
SELECT
    nivel_educativo,
    COUNT(*) AS registros_cargados,
    SUM(total_desertores) AS total_desertores,
    AVG(tasa_desercion) AS tasa_promedio
FROM dbo.hecho_desercion
GROUP BY nivel_educativo;
GO



-- VERIFICAR LAS TABLAS DE EDUDATA INSIGHT

USE edudata_insight;

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


-- CONSULTAR COLUMNAS Y TIPOS DE DATOS

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;



USE edudata_insight;

-- 1. Contar los registros de origen
SELECT
    COUNT(*) AS total_registros_origen
FROM dbo.dim_tiempo;

-- 2. Visualizar los registros que vamos a migrar
SELECT
    id_tiempo,
    anio,
    periodo
FROM dbo.dim_tiempo
ORDER BY id_tiempo;


USE edudata_insight;

SELECT
    id_tiempo,
    anio,
    periodo
FROM dbo.dim_tiempo
ORDER BY id_tiempo;




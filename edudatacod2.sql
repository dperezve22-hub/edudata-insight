
USE edudata_insight;
GO

CREATE TABLE dim_tiempo (
    id_tiempo INT IDENTITY(1,1) PRIMARY KEY,
    anio INT NOT NULL,
    periodo VARCHAR(20)
);
GO

USE edudata_insight;
GO

CREATE TABLE dim_ubicacion (
    id_ubicacion INT IDENTITY(1,1) PRIMARY KEY,
    departamento VARCHAR(100),
    provincia VARCHAR(100),
    distrito VARCHAR(100),
    ubigeo VARCHAR(6)
);
GO


USE edudata_insight;
GO

CREATE TABLE dim_servicio (
    id_servicio INT IDENTITY(1,1) PRIMARY KEY,
    codigo_modular VARCHAR(20),
    nivel VARCHAR(50),
    gestion VARCHAR(50),
    modalidad VARCHAR(50)
);
GO

USE edudata_insight;
GO

CREATE TABLE dim_gestion (
    id_gestion INT IDENTITY(1,1) PRIMARY KEY,
    cod_dre VARCHAR(20),
    cod_ugel VARCHAR(20),
    nombre_ugel VARCHAR(150)
);
GO

USE edudata_insight;
GO

EXEC sp_help 'dim_gestion';
GO

USE edudata_insight;
GO

CREATE TABLE hecho_trayectoria (
    id_hecho INT IDENTITY(1,1) PRIMARY KEY,
    fk_tiempo INT NOT NULL,
    fk_ubicacion INT NOT NULL,
    fk_servicio INT NOT NULL,
    fk_gestion INT NOT NULL,
    matricula_total INT,
    hombres INT,
    mujeres INT,
    atraso INT,
    aprobados INT,

    FOREIGN KEY (fk_tiempo) REFERENCES dim_tiempo(id_tiempo),
    FOREIGN KEY (fk_ubicacion) REFERENCES dim_ubicacion(id_ubicacion),
    FOREIGN KEY (fk_servicio) REFERENCES dim_servicio(id_servicio),
    FOREIGN KEY (fk_gestion) REFERENCES dim_gestion(id_gestion)
);
GO


USE edudata_insight;
GO

CREATE TABLE hecho_desercion (
    id_desercion INT IDENTITY(1,1) PRIMARY KEY,
    fk_tiempo INT NOT NULL,
    fk_ubicacion INT NOT NULL,
    fk_servicio INT NOT NULL,
    fk_gestion INT NOT NULL,
    total_desertores INT,
    tasa_desercion DECIMAL(5,2),

    FOREIGN KEY (fk_tiempo) REFERENCES dim_tiempo(id_tiempo),
    FOREIGN KEY (fk_ubicacion) REFERENCES dim_ubicacion(id_ubicacion),
    FOREIGN KEY (fk_servicio) REFERENCES dim_servicio(id_servicio),
    FOREIGN KEY (fk_gestion) REFERENCES dim_gestion(id_gestion)
);
GO


USE edudata_insight;
GO

SELECT 
    name AS Nombre_Tabla
FROM sys.tables
ORDER BY name;
GO


USE edudata_insight;
GO

SELECT
    OBJECT_NAME(fk.parent_object_id) AS Tabla,
    fk.name AS Nombre_Relacion,
    OBJECT_NAME(fk.referenced_object_id) AS Tabla_Relacionada
FROM sys.foreign_keys fk
ORDER BY Tabla;
GO


USE edudata_insight;
GO

SELECT
    t.name AS Tabla,
    c.name AS Campo,
    ty.name AS Tipo_Dato,
    CASE
        WHEN ty.name IN ('varchar', 'char', 'nvarchar', 'nchar')
        THEN c.max_length
        WHEN ty.name = 'decimal'
        THEN c.precision
        ELSE NULL
    END AS Longitud
FROM sys.tables t
INNER JOIN sys.columns c
    ON t.object_id = c.object_id
INNER JOIN sys.types ty
    ON c.user_type_id = ty.user_type_id
WHERE t.name IN (
    'dim_tiempo',
    'dim_ubicacion',
    'dim_servicio',
    'dim_gestion',
    'hecho_trayectoria',
    'hecho_desercion'
)
ORDER BY t.name, c.column_id;
GO


USE edudata_insight;
GO

SELECT
    t.name AS Tabla,
    c.name AS Campo,
    ty.name AS Tipo_Dato,
    c.max_length AS Longitud,
    c.is_nullable AS Permite_Nulos,
    CASE
        WHEN pk.column_id IS NOT NULL THEN 'PK'
        WHEN fk.parent_column_id IS NOT NULL THEN 'FK'
        ELSE 'No'
    END AS Tipo_Clave
FROM sys.tables t
INNER JOIN sys.columns c
    ON t.object_id = c.object_id
INNER JOIN sys.types ty
    ON c.user_type_id = ty.user_type_id
LEFT JOIN (
    SELECT ic.object_id, ic.column_id
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic
        ON i.object_id = ic.object_id
        AND i.index_id = ic.index_id
    WHERE i.is_primary_key = 1
) pk ON c.object_id = pk.object_id
    AND c.column_id = pk.column_id
LEFT JOIN (
    SELECT parent_object_id, parent_column_id
    FROM sys.foreign_key_columns
) fk ON c.object_id = fk.parent_object_id
    AND c.column_id = fk.parent_column_id
WHERE t.name IN (
    'dim_tiempo', 'dim_ubicacion',
    'dim_servicio', 'dim_gestion',
    'hecho_trayectoria', 'hecho_desercion'
)
ORDER BY t.name, c.column_id;
GO


USE edudata_insight;
GO

CREATE TABLE staging_trayectoria (
    id_staging INT IDENTITY(1,1) PRIMARY KEY,
    anio INT NOT NULL,
    cod_mod VARCHAR(20),
    anexo VARCHAR(10),
    Nombre NVARCHAR(200),
    gestion NVARCHAR(100),
    id_nivel NVARCHAR(20),
    dsc_nivel NVARCHAR(150),
    Edad DECIMAL(5,2) NULL,
    TipoDiscaIntegrada DECIMAL(10,2) NULL,
    TotalEstudiantes INT,
    Discapacidad INT,
    Mujer INT,
    Hombre INT,
    Venezolanos INT,
    Peruanos INT,
    Extranjeros INT,
    DNI_validado INT,
    DNI_SinValidar INT,
    No_DNI INT,
    Aprobado INT,
    PromocionGuiada INT NULL,
    Desaprobado INT NULL,
    Retirado INT,
    Fallecido INT,
    RequiereRecuperacion INT,
    Matriculado INT,
    PostergaEvaluacion INT,
    tot_atraso INT
);
GO

SELECT * 
FROM staging_trayectoria;

USE edudata_insight;
GO

DROP TABLE IF EXISTS dbo.stg_trayectoria_2021;
GO

USE edudata_insight;
GO

SELECT COUNT(*) AS Total_Registros
FROM dbo.stg_trayectoria_2021;
GO

SELECT TOP 10 *
FROM dbo.stg_trayectoria_2021;
GO


USE edudata_insight;
GO

SELECT COUNT(*) AS Total_Registros
FROM dbo.stg_trayectoria_2022;
GO

SELECT TOP 10 *
FROM dbo.stg_trayectoria_2022;
GO

USE edudata_insight;
GO

SELECT '2021' AS Anio, COUNT(*) AS Total_Registros
FROM dbo.stg_trayectoria_2021

UNION ALL

SELECT '2022', COUNT(*)
FROM dbo.stg_trayectoria_2022

UNION ALL

SELECT '2023', COUNT(*)
FROM dbo.stg_trayectoria_2023

UNION ALL

SELECT '2024', COUNT(*)
FROM dbo.stg_trayectoria_2024;
GO

USE edudata_insight;
GO

SELECT COUNT(*) AS Total_Registros
FROM dbo.stg_desercion_primaria;

SELECT TOP 10 *
FROM dbo.stg_desercion_primaria;

USE edudata_insight;
GO

SELECT COUNT(*) AS Total_Registros
FROM dbo.stg_servicios_educativos;

SELECT TOP 10 *
FROM dbo.stg_servicios_educativos;

CREATE DATABASE edudata_insight;
GO

USE edudata_insight;
GO


USE edudata_insight;
GO

-- Consulta multitabla: matrícula por año, ubicación y servicio educativo
SELECT TOP (100)
    dt.anio,
    u.departamento,
    u.provincia,
    u.distrito,
    s.nivel,
    g.nombre_ugel,
    SUM(h.matricula_total) AS total_matricula
FROM dbo.hecho_trayectoria h
INNER JOIN dbo.dim_tiempo dt
    ON h.fk_tiempo = dt.id_tiempo
INNER JOIN dbo.dim_ubicacion u
    ON h.fk_ubicacion = u.id_ubicacion
INNER JOIN dbo.dim_servicio s
    ON h.fk_servicio = s.id_servicio
INNER JOIN dbo.dim_gestion g
    ON h.fk_gestion = g.id_gestion
GROUP BY
    dt.anio, u.departamento, u.provincia,
    u.distrito, s.nivel, g.nombre_ugel
ORDER BY total_matricula DESC;
GO

-- Subconsulta: departamentos con matrícula superior al promedio
SELECT
    u.departamento,
    SUM(h.matricula_total) AS total_matricula
FROM dbo.hecho_trayectoria h
INNER JOIN dbo.dim_ubicacion u
    ON h.fk_ubicacion = u.id_ubicacion
GROUP BY u.departamento
HAVING SUM(h.matricula_total) >
(
    SELECT AVG(t.total_departamento)
    FROM
    (
        SELECT SUM(h2.matricula_total) AS total_departamento
        FROM dbo.hecho_trayectoria h2
        INNER JOIN dbo.dim_ubicacion u2
            ON h2.fk_ubicacion = u2.id_ubicacion
        GROUP BY u2.departamento
    ) AS t
)
ORDER BY total_matricula DESC;
GO

USE edudata_insight;
GO

-- Función escalar: calcula el porcentaje de mujeres matriculadas
CREATE OR ALTER FUNCTION dbo.fn_PorcentajeMujeres
(
    @mujeres DECIMAL(18,2),
    @total DECIMAL(18,2)
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @porcentaje DECIMAL(10,2);

    SET @porcentaje =
        CASE
            WHEN @total > 0 THEN (@mujeres / @total) * 100
            ELSE 0
        END;

    RETURN @porcentaje;
END;
GO

-- Invocación de la función escalar
SELECT TOP (20)
    mujeres,
    matricula_total,
    dbo.fn_PorcentajeMujeres(mujeres, matricula_total)
        AS porcentaje_mujeres
FROM dbo.hecho_trayectoria
ORDER BY matricula_total DESC;
GO

-- Función con valor de tabla: departamentos con matrícula mínima
CREATE OR ALTER FUNCTION dbo.fn_DepartamentosPorMatricula
(
    @matricula_minima BIGINT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        u.departamento,
        SUM(h.matricula_total) AS total_matricula
    FROM dbo.hecho_trayectoria h
    INNER JOIN dbo.dim_ubicacion u
        ON h.fk_ubicacion = u.id_ubicacion
    GROUP BY u.departamento
    HAVING SUM(h.matricula_total) >= @matricula_minima
);
GO

-- Invocación de la función de tabla
SELECT *
FROM dbo.fn_DepartamentosPorMatricula(100000)
ORDER BY total_matricula DESC;
GO

USE edudata_insight;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- Versión 1: consulta con subconsulta
SELECT
    h.fk_tiempo,
    SUM(h.matricula_total) AS total_matricula
FROM dbo.hecho_trayectoria h
WHERE h.fk_tiempo IN
(
    SELECT id_tiempo
    FROM dbo.dim_tiempo
    WHERE anio BETWEEN 2021 AND 2024
)
GROUP BY h.fk_tiempo;
GO

-- Versión 2: consulta con INNER JOIN
SELECT
    h.fk_tiempo,
    SUM(h.matricula_total) AS total_matricula
FROM dbo.hecho_trayectoria h
INNER JOIN dbo.dim_tiempo dt
    ON h.fk_tiempo = dt.id_tiempo
WHERE dt.anio BETWEEN 2021 AND 2024
GROUP BY h.fk_tiempo;
GO

-- Índice no agrupado para optimizar consultas por periodo
IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_hecho_trayectoria_tiempo'
      AND object_id = OBJECT_ID('dbo.hecho_trayectoria')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_hecho_trayectoria_tiempo
    ON dbo.hecho_trayectoria (fk_tiempo)
    INCLUDE (matricula_total);
END;
GO

USE edudata_insight;
GO

-- Tabla de origen (Staging)
IF OBJECT_ID('dbo.JL_STAGING_EDUCATIVO', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JL_STAGING_EDUCATIVO (
        JL_id_registro INT PRIMARY KEY,
        JL_departamento VARCHAR(100),
        JL_matricula INT,
        JL_estado VARCHAR(20)
    );
END;
GO

-- Tabla destino (Histórico)
IF OBJECT_ID('dbo.JL_HISTORICO_EDUCATIVO', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JL_HISTORICO_EDUCATIVO (
        JL_id_registro INT PRIMARY KEY,
        JL_departamento VARCHAR(100),
        JL_matricula INT,
        JL_estado VARCHAR(20),
        JL_fecha_migracion DATETIME
    );
END;
GO

-- Tabla de validación del cursor
IF OBJECT_ID('dbo.JL_LOG_MIGRACION', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JL_LOG_MIGRACION (
        JL_id_log INT IDENTITY(1,1) PRIMARY KEY,
        JL_id_registro INT,
        JL_mensaje VARCHAR(150),
        JL_fecha DATETIME DEFAULT GETDATE()
    );
END;
GO

USE edudata_insight;
GO

SELECT
    name AS nombre_tabla
FROM sys.tables
WHERE name IN (
    'JL_STAGING_EDUCATIVO',
    'JL_HISTORICO_EDUCATIVO',
    'JL_LOG_MIGRACION'
);
GO

USE edudata_insight;
GO

-- Insertar datos en la tabla de origen
INSERT INTO dbo.JL_STAGING_EDUCATIVO
    (JL_id_registro, JL_departamento, JL_matricula, JL_estado)
VALUES
    (900001, 'Lima', 1500, 'COMPLETADO'),
    (900002, 'Ancash', 850, 'COMPLETADO'),
    (900003, 'Puno', 1200, 'PENDIENTE');

-- Insertar un registro previo para probar MERGE
INSERT INTO dbo.JL_HISTORICO_EDUCATIVO
    (JL_id_registro, JL_departamento, JL_matricula,
     JL_estado, JL_fecha_migracion)
VALUES
    (900001, 'Lima', 1000, 'PENDIENTE', GETDATE());
GO

-- Verificar la carga
SELECT * FROM dbo.JL_STAGING_EDUCATIVO;

SELECT * FROM dbo.JL_HISTORICO_EDUCATIVO;
GO

USE edudata_insight;
GO

MERGE dbo.JL_HISTORICO_EDUCATIVO AS Destino
USING dbo.JL_STAGING_EDUCATIVO AS Origen
ON Destino.JL_id_registro = Origen.JL_id_registro

WHEN MATCHED THEN
    UPDATE SET
        Destino.JL_departamento = Origen.JL_departamento,
        Destino.JL_matricula = Origen.JL_matricula,
        Destino.JL_estado = Origen.JL_estado,
        Destino.JL_fecha_migracion = GETDATE()

WHEN NOT MATCHED BY TARGET THEN
    INSERT (
        JL_id_registro,
        JL_departamento,
        JL_matricula,
        JL_estado,
        JL_fecha_migracion
    )
    VALUES (
        Origen.JL_id_registro,
        Origen.JL_departamento,
        Origen.JL_matricula,
        Origen.JL_estado,
        GETDATE()
    );
GO

-- Verificar la sincronización
SELECT *
FROM dbo.JL_HISTORICO_EDUCATIVO
ORDER BY JL_id_registro;
GO

USE edudata_insight;
GO

DECLARE @id INT;
DECLARE @departamento VARCHAR(100);
DECLARE @matricula INT;
DECLARE @contador INT = 0;

-- Declaración del cursor
DECLARE JL_cursor_migracion CURSOR FAST_FORWARD FOR
SELECT
    JL_id_registro,
    JL_departamento,
    JL_matricula
FROM dbo.JL_HISTORICO_EDUCATIVO
WHERE JL_estado = 'COMPLETADO';

-- Apertura
OPEN JL_cursor_migracion;

-- Primera lectura
FETCH NEXT FROM JL_cursor_migracion
INTO @id, @departamento, @matricula;

-- Recorrido de registros
WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO dbo.JL_LOG_MIGRACION
        (JL_id_registro, JL_mensaje)
    VALUES
        (@id, CONCAT(
            'Registro validado: ', @departamento,
            ' - Matrícula: ', @matricula
        ));

    SET @contador = @contador + 1;

    FETCH NEXT FROM JL_cursor_migracion
    INTO @id, @departamento, @matricula;
END;

-- Cierre y liberación
CLOSE JL_cursor_migracion;
DEALLOCATE JL_cursor_migracion;

PRINT CONCAT(
    'Migración finalizada. Registros validados: ',
    @contador
);
GO

SELECT *
FROM dbo.JL_LOG_MIGRACION
ORDER BY JL_id_log;
GO

USE edudata_insight;
GO

SELECT * FROM dbo.JL_HISTORICO_EDUCATIVO;
GO

SELECT * FROM dbo.JL_LOG_MIGRACION;
GO

USE edudata_insight;
GO

-- Tabla de origen
IF OBJECT_ID('dbo.JL_STAGING_EDUCATIVO', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JL_STAGING_EDUCATIVO (
        JL_id_registro INT PRIMARY KEY,
        JL_departamento VARCHAR(100),
        JL_matricula INT,
        JL_estado VARCHAR(20)
    );
END;
GO

-- Tabla histórica
IF OBJECT_ID('dbo.JL_HISTORICO_EDUCATIVO', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JL_HISTORICO_EDUCATIVO (
        JL_id_registro INT PRIMARY KEY,
        JL_departamento VARCHAR(100),
        JL_matricula INT,
        JL_estado VARCHAR(20),
        JL_fecha_migracion DATETIME
    );
END;
GO

-- Tabla de validación
IF OBJECT_ID('dbo.JL_LOG_MIGRACION', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.JL_LOG_MIGRACION (
        JL_id_log INT IDENTITY(1,1) PRIMARY KEY,
        JL_id_registro INT,
        JL_mensaje VARCHAR(150),
        JL_fecha DATETIME DEFAULT GETDATE()
    );
END;
GO

-- Comprobar las tres tablas
SELECT name AS nombre_tabla
FROM sys.tables
WHERE name IN (
    'JL_STAGING_EDUCATIVO',
    'JL_HISTORICO_EDUCATIVO',
    'JL_LOG_MIGRACION'
);
GO


USE edudata_insight;
GO

-- Verificar los datos de la tabla de origen
SELECT
    JL_id_registro,
    JL_departamento,
    JL_matricula,
    JL_estado
FROM dbo.JL_STAGING_EDUCATIVO
ORDER BY JL_id_registro;
GO

-- Verificar el registro inicial de la tabla histórica
SELECT
    JL_id_registro,
    JL_departamento,
    JL_matricula,
    JL_estado
FROM dbo.JL_HISTORICO_EDUCATIVO
ORDER BY JL_id_registro;
GO

USE edudata_insight;
GO

SELECT
    JL_id_log,
    JL_id_registro,
    JL_mensaje,
    JL_fecha
FROM dbo.JL_LOG_MIGRACION
ORDER BY JL_id_log;
GO

USE edudata_insight;
GO

-- Revisar los índices de la tabla de trayectoria
SELECT
    i.name AS nombre_indice,
    i.type_desc AS tipo_indice,
    i.is_primary_key AS es_clave_primaria
FROM sys.indexes AS i
WHERE i.object_id = OBJECT_ID('dbo.hecho_trayectoria');
GO



-- Consultar el nivel de fragmentación
SELECT
    OBJECT_NAME(ips.object_id) AS tabla,
    i.name AS nombre_indice,
    ips.avg_fragmentation_in_percent AS porcentaje_fragmentacion,
    ips.page_count AS cantidad_paginas
FROM sys.dm_db_index_physical_stats(
    DB_ID(),
    OBJECT_ID('dbo.hecho_trayectoria'),
    NULL,
    NULL,
    'LIMITED'
) AS ips
INNER JOIN sys.indexes AS i
    ON ips.object_id = i.object_id
    AND ips.index_id = i.index_id
WHERE ips.index_id > 0;
GO

USE edudata_insight;
GO

-- Actualizar estadísticas de la tabla de trayectoria
UPDATE STATISTICS dbo.hecho_trayectoria
WITH FULLSCAN;
GO

-- Actualizar estadísticas de la tabla de deserción
UPDATE STATISTICS dbo.hecho_desercion
WITH FULLSCAN;
GO

PRINT 'Estadísticas actualizadas correctamente en EduData Insight.';
GO

USE master;
GO

BACKUP DATABASE edudata_insight
TO DISK = 'C:\temp\JL_BK_EduData_Completo.bak'
WITH
    INIT,
    NAME = 'JL_Backup_Completo_EduData_Insight',
    STATS = 10;
GO

USE edudata_insight;
GO

-- 1. Diagnóstico de sesiones activas
SELECT
    session_id AS JL_ID_Sesion,
    login_name AS JL_Usuario,
    status AS JL_Estado,
    cpu_time AS JL_Tiempo_CPU_ms,
    total_elapsed_time AS JL_Tiempo_Total_ms,
    reads AS JL_Lecturas
FROM sys.dm_exec_sessions
WHERE is_user_process = 1;
GO

-- 2. Consultas con mayor consumo de CPU
SELECT TOP 5
    qs.total_worker_time AS JL_Total_CPU,
    qs.execution_count AS JL_Numero_Ejecuciones,
    SUBSTRING(
        st.text,
        (qs.statement_start_offset / 2) + 1,
        (
            (CASE qs.statement_end_offset
                WHEN -1 THEN DATALENGTH(st.text)
                ELSE qs.statement_end_offset
            END - qs.statement_start_offset) / 2
        ) + 1
    ) AS JL_Consulta_SQL
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) st
ORDER BY qs.total_worker_time DESC;
GO

USE edudata_insight;
GO

SELECT
    dt.anio,
    u.departamento,
    s.nivel,
    SUM(h.matricula_total) AS total_matricula
FROM dbo.hecho_trayectoria h
INNER JOIN dbo.dim_tiempo dt
    ON h.fk_tiempo = dt.id_tiempo
INNER JOIN dbo.dim_ubicacion u
    ON h.fk_ubicacion = u.id_ubicacion
INNER JOIN dbo.dim_servicio s
    ON h.fk_servicio = s.id_servicio
GROUP BY
    dt.anio,
    u.departamento,
    s.nivel
ORDER BY total_matricula DESC;
GO

-- Tabla de auditoría de migración
CREATE TABLE IF NOT EXISTS JL_LOG_AUDITORIA_MIGRACION (
    id_log INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    proceso_nombre VARCHAR(100) NOT NULL,
    filas_procesadas INT NOT NULL,
    estado_transaccion VARCHAR(20) NOT NULL,
    mensaje_detalle VARCHAR(255),
    fecha_evento TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla maestra educativa en la nube
CREATE TABLE IF NOT EXISTS JL_MATRICULA_MAESTRO_CLOUD (
    id_registro INT PRIMARY KEY,
    departamento VARCHAR(100) NOT NULL,
    nivel_educativo VARCHAR(50) NOT NULL,
    anio INT NOT NULL,
    matricula_total INT NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Verificar las tablas creadas
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_name IN (
    'jl_log_auditoria_migracion',
    'jl_matricula_maestro_cloud'
)
ORDER BY table_name;



SELECT
    t.anio,
    SUM(CAST(h.matricula_total AS BIGINT)) AS total_matricula,
    SUM(CAST(h.hombres AS BIGINT)) AS total_hombres,
    SUM(CAST(h.mujeres AS BIGINT)) AS total_mujeres,
    SUM(CAST(h.aprobados AS BIGINT)) AS total_aprobados
FROM hecho_trayectoria h
INNER JOIN dim_tiempo t
    ON h.fk_tiempo = t.id_tiempo
GROUP BY t.anio
ORDER BY t.anio;




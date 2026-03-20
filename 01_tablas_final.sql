-- ============================================================
--  AGROTECH - SCRIPT 01: TABLAS (VERSIÓN FINAL)
--  Oracle Database 21c Enterprise Edition
--  Ejecutar completo con F5 en SQL Developer
-- ============================================================


-- ============================================================
-- LIMPIAR (descomentar solo si es reinstalación)
-- ============================================================
/*
DROP TABLE AGRO_AUDITORIA             CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_ANALISIS_LABORATORIO  CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_TRATAMIENTOS          CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_ALERTA_SALUD          CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_HISTORIAL             CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_ARBOL                 CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_SURCO                 CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_CLIMA                 CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_SECCION               CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_FINCA                 CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_TIPO_ARBOL            CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_CATALOGO_PATOGENO     CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_PRODUCTO              CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_USUARIO               CASCADE CONSTRAINTS PURGE;
DROP TABLE AGRO_ROL                   CASCADE CONSTRAINTS PURGE;

DROP SEQUENCE SEQ_FINCA;
DROP SEQUENCE SEQ_SECCION;
DROP SEQUENCE SEQ_SURCO;
DROP SEQUENCE SEQ_TIPO_ARBOL;
DROP SEQUENCE SEQ_ARBOL;
DROP SEQUENCE SEQ_CLIMA;
DROP SEQUENCE SEQ_HISTORIAL;
DROP SEQUENCE SEQ_ROL;
DROP SEQUENCE SEQ_USUARIO;
DROP SEQUENCE SEQ_CATALOGO_PATOGENO;
DROP SEQUENCE SEQ_ALERTA_SALUD;
DROP SEQUENCE SEQ_ANALISIS_LABORATORIO;
DROP SEQUENCE SEQ_PRODUCTO;
DROP SEQUENCE SEQ_TRATAMIENTOS;
DROP SEQUENCE SEQ_AUDITORIA;
*/


-- ============================================================
-- SECUENCIAS
-- ============================================================

CREATE SEQUENCE SEQ_ROL                    START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_USUARIO                START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_FINCA                  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_SECCION                START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_SURCO                  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_TIPO_ARBOL             START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_ARBOL                  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_CLIMA                  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_HISTORIAL              START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_CATALOGO_PATOGENO      START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_ALERTA_SALUD           START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_ANALISIS_LABORATORIO   START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_PRODUCTO               START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_TRATAMIENTOS           START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_AUDITORIA              START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;


-- ============================================================
-- NIVEL 1: SIN DEPENDENCIAS
-- ============================================================

-- ------------------------------------------------------------
-- 1. AGRO_ROL
-- ------------------------------------------------------------
CREATE TABLE AGRO_ROL (
    ROL_ROL             NUMBER          NOT NULL,
    ROL_NOMBRE          VARCHAR2(100)   NOT NULL,
    ROL_DESCRIPCION     VARCHAR2(300),
    ROL_PERMISO         NUMBER(1)       NOT NULL,
    ROL_ACTIVO          NUMBER(1)       DEFAULT 1   NOT NULL,
    CONSTRAINT PK_ROL           PRIMARY KEY (ROL_ROL),
    CONSTRAINT CHK_ROL_PERMISO  CHECK (ROL_PERMISO IN (1, 2, 3, 4)),
    CONSTRAINT CHK_ROL_ACTIVO   CHECK (ROL_ACTIVO  IN (0, 1))
    -- ROL_PERMISO: 1=Operario | 2=Supervisor | 3=Agronomo | 4=Admin
);

-- ------------------------------------------------------------
-- 2. AGRO_TIPO_ARBOL
-- ------------------------------------------------------------
CREATE TABLE AGRO_TIPO_ARBOL (
    TIPAR_TIPO_ARBOL        NUMBER          NOT NULL,
    TIPAR_NOMBRE_COMUN      VARCHAR2(100)   NOT NULL,
    TIPAR_NOMBRE_CIENTIFICO VARCHAR2(150),
    TIPAR_ANIOS_PRODUCCION  NUMBER(3)       DEFAULT 8   NOT NULL,
    TIPAR_DESCRIPCION       VARCHAR2(500),
    CONSTRAINT PK_TIPO_ARBOL PRIMARY KEY (TIPAR_TIPO_ARBOL)
);

-- ------------------------------------------------------------
-- 3. AGRO_CATALOGO_PATOGENO
-- ------------------------------------------------------------
CREATE TABLE AGRO_CATALOGO_PATOGENO (
    CATPATO_CATALOGO_PATOGENO   NUMBER          NOT NULL,
    CATPATO_NOMBRE_COMUN        VARCHAR2(100)   NOT NULL,
    CATPATO_NOMBRE_CIENTIFICO   VARCHAR2(150),
    CATPATO_TIPO                VARCHAR2(50)    NOT NULL,
    CATPATO_GRAVEDAD            NUMBER(1)       NOT NULL,
    CATPATO_ACTIVO              NUMBER(1)       DEFAULT 1   NOT NULL,
    CONSTRAINT PK_CATALOGO_PATOGENO     PRIMARY KEY (CATPATO_CATALOGO_PATOGENO),
    CONSTRAINT CHK_CATPATO_TIPO         CHECK (CATPATO_TIPO     IN ('Hongo', 'Bacteria', 'Plaga')),
    CONSTRAINT CHK_CATPATO_GRAVEDAD     CHECK (CATPATO_GRAVEDAD IN (1, 2, 3)),
    CONSTRAINT CHK_CATPATO_ACTIVO       CHECK (CATPATO_ACTIVO   IN (0, 1))
    -- CATPATO_GRAVEDAD: 1=Leve | 2=Moderado | 3=Grave
);

-- ------------------------------------------------------------
-- 4. AGRO_PRODUCTO
-- ------------------------------------------------------------
CREATE TABLE AGRO_PRODUCTO (
    PRODU_PRODUCTO      NUMBER          NOT NULL,
    PRODU_NOMBRE        VARCHAR2(150)   NOT NULL,
    PRODU_TIPO          VARCHAR2(80),
    PRODU_CONCENTRACION VARCHAR2(80),
    PRODU_UNIDAD        VARCHAR2(30),
    PRODU_ACTIVO        NUMBER(1)       DEFAULT 1   NOT NULL,
    CONSTRAINT PK_PRODUCTO      PRIMARY KEY (PRODU_PRODUCTO),
    CONSTRAINT CHK_PRODU_ACTIVO CHECK (PRODU_ACTIVO IN (0, 1))
);


-- ============================================================
-- NIVEL 2: DEPENDEN DE NIVEL 1
-- ============================================================

-- ------------------------------------------------------------
-- 5. AGRO_USUARIO (depende de AGRO_ROL)
-- ------------------------------------------------------------
CREATE TABLE AGRO_USUARIO (
    USU_USUARIO         NUMBER          NOT NULL,
    USU_NOMBRE          VARCHAR2(150)   NOT NULL,
    ROL_ROL             NUMBER          NOT NULL,
    USU_ESPECIALIDAD    VARCHAR2(150),
    USU_ACTIVO          NUMBER(1)       DEFAULT 1   NOT NULL,
    CONSTRAINT PK_USUARIO       PRIMARY KEY (USU_USUARIO),
    CONSTRAINT FK_USUARIO_ROL   FOREIGN KEY (ROL_ROL)
        REFERENCES AGRO_ROL (ROL_ROL),
    CONSTRAINT CHK_USU_ACTIVO   CHECK (USU_ACTIVO IN (0, 1))
);


-- ============================================================
-- NIVEL 3: DEPENDEN DE AGRO_USUARIO
-- ============================================================

-- ------------------------------------------------------------
-- 6. AGRO_FINCA (depende de AGRO_USUARIO — propietario)
-- ------------------------------------------------------------
CREATE TABLE AGRO_FINCA (
    FIN_FINCA           NUMBER          NOT NULL,
    FIN_NOMBRE          VARCHAR2(150)   NOT NULL,
    FIN_UBICACION       VARCHAR2(255),
    FIN_HECTAREA        NUMBER(10,2),
    USU_USUARIO         NUMBER          NOT NULL,
    FIN_ACTIVO          NUMBER(1)       DEFAULT 1   NOT NULL,
    CONSTRAINT PK_FINCA             PRIMARY KEY (FIN_FINCA),
    CONSTRAINT FK_FINCA_PROPIETARIO FOREIGN KEY (USU_USUARIO)
        REFERENCES AGRO_USUARIO (USU_USUARIO),
    CONSTRAINT CHK_FIN_ACTIVO       CHECK (FIN_ACTIVO IN (0, 1))
);


-- ============================================================
-- NIVEL 4: DEPENDEN DE AGRO_FINCA
-- ============================================================

-- ------------------------------------------------------------
-- 7. AGRO_SECCION (depende de AGRO_FINCA)
-- ------------------------------------------------------------
CREATE TABLE AGRO_SECCION (
    SECC_SECCION        NUMBER          NOT NULL,
    SECC_NOMBRE         VARCHAR2(150)   NOT NULL,
    FIN_FINCA           NUMBER          NOT NULL,
    SECC_TIPO_SUELO     VARCHAR2(80),
    SECC_ACTIVO         NUMBER(1)       DEFAULT 1   NOT NULL,
    CONSTRAINT PK_SECCION       PRIMARY KEY (SECC_SECCION),
    CONSTRAINT FK_SECCION_FINCA FOREIGN KEY (FIN_FINCA)
        REFERENCES AGRO_FINCA (FIN_FINCA),
    CONSTRAINT CHK_SECC_ACTIVO  CHECK (SECC_ACTIVO IN (0, 1))
);


-- ============================================================
-- NIVEL 5: DEPENDEN DE AGRO_SECCION
-- ============================================================

-- ------------------------------------------------------------
-- 8. AGRO_CLIMA (depende de AGRO_SECCION)
-- ------------------------------------------------------------
CREATE TABLE AGRO_CLIMA (
    CLIM_CLIMA              NUMBER          NOT NULL,
    CLIM_FECHA              TIMESTAMP       DEFAULT SYSTIMESTAMP NOT NULL,
    CLIM_TEMPERATURA        NUMBER(5,2),
    CLIM_HUMEDAD_RELATIVA   NUMBER(5,2),
    CLIM_PRECIPITACION      NUMBER(8,2),
    SECC_SECCION            NUMBER          NOT NULL,
    CONSTRAINT PK_CLIMA         PRIMARY KEY (CLIM_CLIMA),
    CONSTRAINT FK_CLIMA_SECCION FOREIGN KEY (SECC_SECCION)
        REFERENCES AGRO_SECCION (SECC_SECCION)
);

-- ------------------------------------------------------------
-- 9. AGRO_SURCO (depende de AGRO_SECCION)
-- ------------------------------------------------------------
CREATE TABLE AGRO_SURCO (
    SUR_SURCO           NUMBER          NOT NULL,
    SUR_NUMERO_SURCO    NUMBER(6)       NOT NULL,
    SUR_ORIENTACION     VARCHAR2(50),
    SUR_ESPACIAMIENTO   NUMBER(5,2)     DEFAULT 2   NOT NULL,
    SECC_SECCIONES      NUMBER          NOT NULL,
    SUR_ACTIVO          NUMBER(1)       DEFAULT 1   NOT NULL,
    CONSTRAINT PK_SURCO         PRIMARY KEY (SUR_SURCO),
    CONSTRAINT FK_SURCO_SECCION FOREIGN KEY (SECC_SECCIONES)
        REFERENCES AGRO_SECCION (SECC_SECCION),
    CONSTRAINT CHK_SUR_ACTIVO   CHECK (SUR_ACTIVO IN (0, 1))
);


-- ============================================================
-- NIVEL 6: DEPENDEN DE AGRO_SURCO y AGRO_TIPO_ARBOL
-- ============================================================

-- ------------------------------------------------------------
-- 10. AGRO_ARBOL
-- ------------------------------------------------------------
CREATE TABLE AGRO_ARBOL (
    ARB_ARBOL           NUMBER          NOT NULL,
    ARB_POSICION_SURCO  NUMBER(6)       NOT NULL,
    ARB_FECHA_SIEMBRA   DATE            NOT NULL,
    TIPAR_TIPO_ARBOL    NUMBER          NOT NULL,
    ARB_ESTADO          VARCHAR2(20)    DEFAULT 'Crecimiento' NOT NULL,
    SUR_SURCOS          NUMBER          NOT NULL,
    ARB_ACTIVO          NUMBER(1)       DEFAULT 1   NOT NULL,
    CONSTRAINT PK_ARBOL             PRIMARY KEY (ARB_ARBOL),
    CONSTRAINT FK_ARBOL_SURCO       FOREIGN KEY (SUR_SURCOS)
        REFERENCES AGRO_SURCO (SUR_SURCO),
    CONSTRAINT FK_ARBOL_TIPO        FOREIGN KEY (TIPAR_TIPO_ARBOL)
        REFERENCES AGRO_TIPO_ARBOL (TIPAR_TIPO_ARBOL),
    CONSTRAINT CHK_ARBOL_ESTADO     CHECK (ARB_ESTADO IN ('Crecimiento', 'Produccion', 'Enfermo', 'Muerto')),
    CONSTRAINT CHK_ARB_ACTIVO       CHECK (ARB_ACTIVO IN (0, 1)),
    CONSTRAINT UQ_ARBOL_POSICION    UNIQUE (SUR_SURCOS, ARB_POSICION_SURCO)
    -- UQ_ARBOL_POSICION: evita dos árboles en la misma posición del mismo surco
);


-- ============================================================
-- NIVEL 7: DEPENDEN DE AGRO_ARBOL y AGRO_USUARIO
-- ============================================================

-- ------------------------------------------------------------
-- 11. AGRO_HISTORIAL
-- ------------------------------------------------------------
CREATE TABLE AGRO_HISTORIAL (
    HISTO_HISTORIAL         NUMBER          NOT NULL,
    HISTO_ESTADO_ANTERIOR   VARCHAR2(20),
    HISTO_ESTADO_NUEVO      VARCHAR2(20)    NOT NULL,
    HISTO_FECHA_CAMBIO      TIMESTAMP       DEFAULT SYSTIMESTAMP NOT NULL,
    ARB_ARBOL               NUMBER          NOT NULL,
    HISTO_MOTIVO            VARCHAR2(300),
    USU_USUARIO             NUMBER          NOT NULL,
    CONSTRAINT PK_HISTORIAL             PRIMARY KEY (HISTO_HISTORIAL),
    CONSTRAINT FK_HISTORIAL_ARBOL       FOREIGN KEY (ARB_ARBOL)
        REFERENCES AGRO_ARBOL (ARB_ARBOL),
    CONSTRAINT FK_HISTORIAL_USUARIO     FOREIGN KEY (USU_USUARIO)
        REFERENCES AGRO_USUARIO (USU_USUARIO),
    CONSTRAINT CHK_HISTO_ESTADO_NUEVO   CHECK (HISTO_ESTADO_NUEVO    IN ('Crecimiento', 'Produccion', 'Enfermo', 'Muerto')),
    CONSTRAINT CHK_HISTO_ESTADO_ANT     CHECK (HISTO_ESTADO_ANTERIOR IN ('Crecimiento', 'Produccion', 'Enfermo', 'Muerto')
                                            OR  HISTO_ESTADO_ANTERIOR IS NULL)
);

-- ------------------------------------------------------------
-- 12. AGRO_ALERTA_SALUD
-- ------------------------------------------------------------
CREATE TABLE AGRO_ALERTA_SALUD (
    ALERTSALU_ALERTA_SALUD          NUMBER          NOT NULL,
    ALERTSALU_FECHA_DETECCION       DATE            DEFAULT SYSDATE NOT NULL,
    ALERTSALU_DESCRIPCION_SINTOMA   VARCHAR2(500),
    ALERTSALU_FOTO                  VARCHAR2(500),
    ARB_ARBOL                       NUMBER          NOT NULL,
    USU_USUARIO                     NUMBER          NOT NULL,
    CONSTRAINT PK_ALERTA_SALUD      PRIMARY KEY (ALERTSALU_ALERTA_SALUD),
    CONSTRAINT FK_ALERTA_ARBOL      FOREIGN KEY (ARB_ARBOL)
        REFERENCES AGRO_ARBOL (ARB_ARBOL),
    CONSTRAINT FK_ALERTA_USUARIO    FOREIGN KEY (USU_USUARIO)
        REFERENCES AGRO_USUARIO (USU_USUARIO)
);


-- ============================================================
-- NIVEL 8: DEPENDEN DE AGRO_ALERTA_SALUD
-- ============================================================

-- ------------------------------------------------------------
-- 13. AGRO_ANALISIS_LABORATORIO
-- ------------------------------------------------------------
CREATE TABLE AGRO_ANALISIS_LABORATORIO (
    ANALAB_ANALISIS_LABORATORIO NUMBER          NOT NULL,
    ANALAB_LABORATORIO_NOMBRE   VARCHAR2(200)   NOT NULL,
    ANALAB_FECHA_ENVIO          DATE            NOT NULL,
    ANALAB_FECHA_RESULTADO      DATE,
    ANALAB_RESULTADO_TIPO       VARCHAR2(100),
    ALERT_ALERTA_SALUD          NUMBER          NOT NULL,
    CATPATO_CATALOGO_PATOGENO   NUMBER,
    USU_USUARIO                 NUMBER,
    CONSTRAINT PK_ANALISIS_LAB      PRIMARY KEY (ANALAB_ANALISIS_LABORATORIO),
    CONSTRAINT FK_ANALAB_ALERTA     FOREIGN KEY (ALERT_ALERTA_SALUD)
        REFERENCES AGRO_ALERTA_SALUD (ALERTSALU_ALERTA_SALUD),
    CONSTRAINT FK_ANALAB_PATOGENO   FOREIGN KEY (CATPATO_CATALOGO_PATOGENO)
        REFERENCES AGRO_CATALOGO_PATOGENO (CATPATO_CATALOGO_PATOGENO),
    CONSTRAINT FK_ANALAB_USUARIO    FOREIGN KEY (USU_USUARIO)
        REFERENCES AGRO_USUARIO (USU_USUARIO)
);

-- ------------------------------------------------------------
-- 14. AGRO_TRATAMIENTOS
-- ------------------------------------------------------------
CREATE TABLE AGRO_TRATAMIENTOS (
    TRATA_TRATAMIENTOS      NUMBER          NOT NULL,
    TRATA_FECHA_INICIO      DATE            NOT NULL,
    TRATA_FECHA_FIN         DATE,
    TRATA_ESTADO            VARCHAR2(30)    DEFAULT 'En curso'  NOT NULL,
    TRATA_DOSIS             VARCHAR2(100),
    TRATA_OBSERVACIONES     VARCHAR2(500),
    ALERTSALU_ALERTA_SALUD  NUMBER          NOT NULL,
    PRODU_PRODUCTO          NUMBER          NOT NULL,
    CONSTRAINT PK_TRATAMIENTOS      PRIMARY KEY (TRATA_TRATAMIENTOS),
    CONSTRAINT FK_TRATA_ALERTA      FOREIGN KEY (ALERTSALU_ALERTA_SALUD)
        REFERENCES AGRO_ALERTA_SALUD (ALERTSALU_ALERTA_SALUD),
    CONSTRAINT FK_TRATA_PRODUCTO    FOREIGN KEY (PRODU_PRODUCTO)
        REFERENCES AGRO_PRODUCTO (PRODU_PRODUCTO),
    CONSTRAINT CHK_TRATA_ESTADO     CHECK (TRATA_ESTADO IN ('En curso', 'Finalizado', 'Cancelado'))
);


-- ============================================================
-- NIVEL 9: AGRO_AUDITORIA (independiente, sin FK formales)
-- ============================================================

-- ------------------------------------------------------------
-- 15. AGRO_AUDITORIA
-- ------------------------------------------------------------
CREATE TABLE AGRO_AUDITORIA (
    AUDI_AUDITORIA          NUMBER          NOT NULL,
    AUDI_TABLA              VARCHAR2(50)    NOT NULL,
    AUDI_ACCION             VARCHAR2(10)    NOT NULL,
    AUDI_CAMPO              VARCHAR2(80),
    AUDI_VALOR_ANTES        VARCHAR2(500),
    AUDI_VALOR_DESPUES      VARCHAR2(500),
    AUDI_FECHA              TIMESTAMP       DEFAULT SYSTIMESTAMP NOT NULL,
    USU_USUARIO             NUMBER,
    AUDI_USUARIO_NOMBRE     VARCHAR2(150),
    CONSTRAINT PK_AUDITORIA     PRIMARY KEY (AUDI_AUDITORIA),
    CONSTRAINT CHK_AUDI_ACCION  CHECK (AUDI_ACCION IN ('INSERT', 'UPDATE', 'DELETE'))
    -- USU_USUARIO sin FK intencional: puede ser null (sistema) o usuario eliminado
);

COMMIT;

-- ============================================================
-- FIN SCRIPT 01 — TABLAS
-- 15 tablas | 15 secuencias
-- Orden de creación:
--   1. AGRO_ROL
--   2. AGRO_TIPO_ARBOL
--   3. AGRO_CATALOGO_PATOGENO
--   4. AGRO_PRODUCTO
--   5. AGRO_USUARIO
--   6. AGRO_FINCA
--   7. AGRO_SECCION
--   8. AGRO_CLIMA
--   9. AGRO_SURCO
--  10. AGRO_ARBOL
--  11. AGRO_HISTORIAL
--  12. AGRO_ALERTA_SALUD
--  13. AGRO_ANALISIS_LABORATORIO
--  14. AGRO_TRATAMIENTOS
--  15. AGRO_AUDITORIA
-- Siguiente paso: ejecutar 02_triggers.sql
-- ============================================================

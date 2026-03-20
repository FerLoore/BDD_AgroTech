-- ============================================================
--  AGROTECH - SCRIPT 02: TRIGGERS (VERSIÓN FINAL)
--  Oracle Database 21c Enterprise Edition
--  Ejecutar DESPUÉS de 01_tablas_final.sql
--  Ejecutar completo con F5 en SQL Developer
-- ============================================================


-- ============================================================
-- BLOQUE 1: TRIGGERS DE PK (autoincremento)
-- ============================================================

CREATE OR REPLACE TRIGGER TRG_ROL_PK
    BEFORE INSERT ON AGRO_ROL
    FOR EACH ROW
BEGIN
    IF :NEW.ROL_ROL IS NULL THEN
        :NEW.ROL_ROL := SEQ_ROL.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_TIPO_ARBOL_PK
    BEFORE INSERT ON AGRO_TIPO_ARBOL
    FOR EACH ROW
BEGIN
    IF :NEW.TIPAR_TIPO_ARBOL IS NULL THEN
        :NEW.TIPAR_TIPO_ARBOL := SEQ_TIPO_ARBOL.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_CATALOGO_PATOGENO_PK
    BEFORE INSERT ON AGRO_CATALOGO_PATOGENO
    FOR EACH ROW
BEGIN
    IF :NEW.CATPATO_CATALOGO_PATOGENO IS NULL THEN
        :NEW.CATPATO_CATALOGO_PATOGENO := SEQ_CATALOGO_PATOGENO.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_PRODUCTO_PK
    BEFORE INSERT ON AGRO_PRODUCTO
    FOR EACH ROW
BEGIN
    IF :NEW.PRODU_PRODUCTO IS NULL THEN
        :NEW.PRODU_PRODUCTO := SEQ_PRODUCTO.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_USUARIO_PK
    BEFORE INSERT ON AGRO_USUARIO
    FOR EACH ROW
BEGIN
    IF :NEW.USU_USUARIO IS NULL THEN
        :NEW.USU_USUARIO := SEQ_USUARIO.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_FINCA_PK
    BEFORE INSERT ON AGRO_FINCA
    FOR EACH ROW
BEGIN
    IF :NEW.FIN_FINCA IS NULL THEN
        :NEW.FIN_FINCA := SEQ_FINCA.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_SECCION_PK
    BEFORE INSERT ON AGRO_SECCION
    FOR EACH ROW
BEGIN
    IF :NEW.SECC_SECCION IS NULL THEN
        :NEW.SECC_SECCION := SEQ_SECCION.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_CLIMA_PK
    BEFORE INSERT ON AGRO_CLIMA
    FOR EACH ROW
BEGIN
    IF :NEW.CLIM_CLIMA IS NULL THEN
        :NEW.CLIM_CLIMA := SEQ_CLIMA.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_SURCO_PK
    BEFORE INSERT ON AGRO_SURCO
    FOR EACH ROW
BEGIN
    IF :NEW.SUR_SURCO IS NULL THEN
        :NEW.SUR_SURCO := SEQ_SURCO.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_ARBOL_PK
    BEFORE INSERT ON AGRO_ARBOL
    FOR EACH ROW
BEGIN
    IF :NEW.ARB_ARBOL IS NULL THEN
        :NEW.ARB_ARBOL := SEQ_ARBOL.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_HISTORIAL_PK
    BEFORE INSERT ON AGRO_HISTORIAL
    FOR EACH ROW
BEGIN
    IF :NEW.HISTO_HISTORIAL IS NULL THEN
        :NEW.HISTO_HISTORIAL := SEQ_HISTORIAL.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_ALERTA_SALUD_PK
    BEFORE INSERT ON AGRO_ALERTA_SALUD
    FOR EACH ROW
BEGIN
    IF :NEW.ALERTSALU_ALERTA_SALUD IS NULL THEN
        :NEW.ALERTSALU_ALERTA_SALUD := SEQ_ALERTA_SALUD.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_ANALISIS_LAB_PK
    BEFORE INSERT ON AGRO_ANALISIS_LABORATORIO
    FOR EACH ROW
BEGIN
    IF :NEW.ANALAB_ANALISIS_LABORATORIO IS NULL THEN
        :NEW.ANALAB_ANALISIS_LABORATORIO := SEQ_ANALISIS_LABORATORIO.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_TRATAMIENTOS_PK
    BEFORE INSERT ON AGRO_TRATAMIENTOS
    FOR EACH ROW
BEGIN
    IF :NEW.TRATA_TRATAMIENTOS IS NULL THEN
        :NEW.TRATA_TRATAMIENTOS := SEQ_TRATAMIENTOS.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_AUDITORIA_PK
    BEFORE INSERT ON AGRO_AUDITORIA
    FOR EACH ROW
BEGIN
    IF :NEW.AUDI_AUDITORIA IS NULL THEN
        :NEW.AUDI_AUDITORIA := SEQ_AUDITORIA.NEXTVAL;
    END IF;
END;
/


-- ============================================================
-- BLOQUE 2: TRIGGER DE NEGOCIO
-- Cuando se inserta en AGRO_HISTORIAL, actualiza ARB_ESTADO
-- en AGRO_ARBOL automáticamente — garantiza consistencia
-- ============================================================

CREATE OR REPLACE TRIGGER TRG_HISTORIAL_ACTUALIZA_ARBOL
    AFTER INSERT ON AGRO_HISTORIAL
    FOR EACH ROW
BEGIN
    UPDATE AGRO_ARBOL
       SET ARB_ESTADO = :NEW.HISTO_ESTADO_NUEVO
     WHERE ARB_ARBOL  = :NEW.ARB_ARBOL;
END;
/


-- ============================================================
-- BLOQUE 3: TRIGGERS DE AUDITORÍA
-- ============================================================

-- ------------------------------------------------------------
-- Auditoría AGRO_ARBOL — cambios de estado y borrado lógico
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_AUDIT_ARBOL
    AFTER INSERT OR UPDATE OR DELETE ON AGRO_ARBOL
    FOR EACH ROW
DECLARE
    v_accion    VARCHAR2(10);
    v_campo     VARCHAR2(80);
    v_antes     VARCHAR2(500);
    v_despues   VARCHAR2(500);
BEGIN
    IF INSERTING THEN
        v_accion  := 'INSERT';
        v_campo   := 'ARB_ESTADO';
        v_antes   := NULL;
        v_despues := :NEW.ARB_ESTADO;

    ELSIF UPDATING THEN
        v_accion  := 'UPDATE';
        -- Detecta si cambió el estado o el borrado lógico
        IF :OLD.ARB_ESTADO != :NEW.ARB_ESTADO THEN
            v_campo   := 'ARB_ESTADO';
            v_antes   := :OLD.ARB_ESTADO;
            v_despues := :NEW.ARB_ESTADO;
        ELSIF :OLD.ARB_ACTIVO != :NEW.ARB_ACTIVO THEN
            v_campo   := 'ARB_ACTIVO';
            v_antes   := TO_CHAR(:OLD.ARB_ACTIVO);
            v_despues := TO_CHAR(:NEW.ARB_ACTIVO);
        END IF;

    ELSIF DELETING THEN
        v_accion  := 'DELETE';
        v_campo   := 'ARB_ESTADO';
        v_antes   := :OLD.ARB_ESTADO;
        v_despues := NULL;
    END IF;

    INSERT INTO AGRO_AUDITORIA (
        AUDI_TABLA, AUDI_ACCION, AUDI_CAMPO,
        AUDI_VALOR_ANTES, AUDI_VALOR_DESPUES
    ) VALUES (
        'AGRO_ARBOL', v_accion, v_campo,
        v_antes, v_despues
    );
END;
/

-- ------------------------------------------------------------
-- Auditoría AGRO_USUARIO — cambios de rol y borrado lógico
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_AUDIT_USUARIO
    AFTER INSERT OR UPDATE OR DELETE ON AGRO_USUARIO
    FOR EACH ROW
DECLARE
    v_accion        VARCHAR2(10);
    v_campo         VARCHAR2(80);
    v_antes         VARCHAR2(500);
    v_despues       VARCHAR2(500);
    v_nombre_usu    VARCHAR2(150);
BEGIN
    IF INSERTING THEN
        v_accion     := 'INSERT';
        v_campo      := 'ROL_ROL';
        v_antes      := NULL;
        v_despues    := TO_CHAR(:NEW.ROL_ROL);
        v_nombre_usu := :NEW.USU_NOMBRE;

    ELSIF UPDATING THEN
        v_accion     := 'UPDATE';
        v_nombre_usu := :NEW.USU_NOMBRE;
        IF :OLD.ROL_ROL != :NEW.ROL_ROL THEN
            v_campo   := 'ROL_ROL';
            v_antes   := TO_CHAR(:OLD.ROL_ROL);
            v_despues := TO_CHAR(:NEW.ROL_ROL);
        ELSIF :OLD.USU_ACTIVO != :NEW.USU_ACTIVO THEN
            v_campo   := 'USU_ACTIVO';
            v_antes   := TO_CHAR(:OLD.USU_ACTIVO);
            v_despues := TO_CHAR(:NEW.USU_ACTIVO);
        END IF;

    ELSIF DELETING THEN
        v_accion     := 'DELETE';
        v_campo      := 'USU_NOMBRE';
        v_antes      := :OLD.USU_NOMBRE;
        v_despues    := NULL;
        v_nombre_usu := :OLD.USU_NOMBRE;
    END IF;

    INSERT INTO AGRO_AUDITORIA (
        AUDI_TABLA, AUDI_ACCION, AUDI_CAMPO,
        AUDI_VALOR_ANTES, AUDI_VALOR_DESPUES,
        AUDI_USUARIO_NOMBRE
    ) VALUES (
        'AGRO_USUARIO', v_accion, v_campo,
        v_antes, v_despues, v_nombre_usu
    );
END;
/

-- ------------------------------------------------------------
-- Auditoría AGRO_ALERTA_SALUD — creación y eliminación
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_AUDIT_ALERTA
    AFTER INSERT OR DELETE ON AGRO_ALERTA_SALUD
    FOR EACH ROW
DECLARE
    v_accion    VARCHAR2(10);
    v_antes     VARCHAR2(500);
    v_despues   VARCHAR2(500);
BEGIN
    IF INSERTING THEN
        v_accion  := 'INSERT';
        v_antes   := NULL;
        v_despues := 'Arbol ID: ' || TO_CHAR(:NEW.ARB_ARBOL);

    ELSIF DELETING THEN
        v_accion  := 'DELETE';
        v_antes   := 'Arbol ID: ' || TO_CHAR(:OLD.ARB_ARBOL);
        v_despues := NULL;
    END IF;

    INSERT INTO AGRO_AUDITORIA (
        AUDI_TABLA, AUDI_ACCION, AUDI_CAMPO,
        AUDI_VALOR_ANTES, AUDI_VALOR_DESPUES
    ) VALUES (
        'AGRO_ALERTA_SALUD', v_accion, 'ALERTSALU_ALERTA_SALUD',
        v_antes, v_despues
    );
END;
/

-- ------------------------------------------------------------
-- Auditoría AGRO_HISTORIAL — cada cambio de estado registrado
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_AUDIT_HISTORIAL
    AFTER INSERT ON AGRO_HISTORIAL
    FOR EACH ROW
BEGIN
    INSERT INTO AGRO_AUDITORIA (
        AUDI_TABLA, AUDI_ACCION, AUDI_CAMPO,
        AUDI_VALOR_ANTES, AUDI_VALOR_DESPUES
    ) VALUES (
        'AGRO_HISTORIAL', 'INSERT', 'HISTO_ESTADO_NUEVO',
        :NEW.HISTO_ESTADO_ANTERIOR,
        :NEW.HISTO_ESTADO_NUEVO
    );
END;
/

COMMIT;

-- ============================================================
-- FIN SCRIPT 02 — TRIGGERS
-- 15 triggers de PK
--  1 trigger de negocio  (TRG_HISTORIAL_ACTUALIZA_ARBOL)
--  4 triggers de auditoría
-- Siguiente paso: ejecutar 03_seed.sql
-- ============================================================

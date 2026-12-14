-- ============================================================================
-- Ejercicio 4.1 - grupos.inscritos al dia con disparadores (PostgreSQL 16)
-- Se ejecuta conectado a la COPIA (universidad_copia), nunca a universidad_avanzada.
-- Paso 1: punto de partida coherente (recalcular con el conteo real).
-- Paso 2: disparador para alta, baja y cambio de grupo.
-- ============================================================================

\echo '=== Antes de recalcular: grupos cuyo inscritos NO coincide con las filas de inscripciones ==='
SELECT COUNT(*) AS grupos_descuadrados_antes
FROM (SELECT g.id_grupo
      FROM grupos g
      LEFT JOIN inscripciones i ON i.id_grupo = g.id_grupo
      GROUP BY g.id_grupo, g.inscritos
      HAVING g.inscritos <> COUNT(i.id_inscripcion)) t;

-- Paso 1: recalcular (en la copia la cifra "oficial" se sustituye por el conteo real)
UPDATE grupos g
SET inscritos = (SELECT COUNT(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo);

-- Vista de control: vacia significa que ningun grupo esta descuadrado
CREATE OR REPLACE VIEW v_grupos_descuadrados AS
SELECT g.id_grupo, g.codigo_asignatura, g.inscritos AS guardado, COUNT(i.id_inscripcion) AS real
FROM grupos g
LEFT JOIN inscripciones i ON i.id_grupo = g.id_grupo
GROUP BY g.id_grupo, g.codigo_asignatura, g.inscritos
HAVING g.inscritos <> COUNT(i.id_inscripcion);

\echo '=== Despues de recalcular: debe ser 0 ==='
SELECT COUNT(*) AS grupos_descuadrados_despues FROM v_grupos_descuadrados;

-- Paso 2: el disparador
-- Por que un disparador: grupos.inscritos depende de OTRA tabla. Un CHECK solo ve la fila que
-- se escribe, UNIQUE y la clave foranea no calculan conteos, asi que ninguna restriccion
-- declarativa puede mantener este valor.
-- Por fila: cada alta, baja o cambio suma o resta 1 solo en los grupos afectados.
CREATE OR REPLACE FUNCTION fn_inscritos_sync() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE grupos SET inscritos = inscritos + 1 WHERE id_grupo = NEW.id_grupo;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE grupos SET inscritos = inscritos - 1 WHERE id_grupo = OLD.id_grupo;
    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.id_grupo IS DISTINCT FROM OLD.id_grupo THEN
            UPDATE grupos SET inscritos = inscritos - 1 WHERE id_grupo = OLD.id_grupo;
            UPDATE grupos SET inscritos = inscritos + 1 WHERE id_grupo = NEW.id_grupo;
        END IF;
    END IF;
    RETURN NULL;   -- AFTER ... FOR EACH ROW: el valor devuelto se ignora
END;
$$;

DROP TRIGGER IF EXISTS trg_inscritos ON inscripciones;
CREATE TRIGGER trg_inscritos
AFTER INSERT OR DELETE OR UPDATE OF id_grupo ON inscripciones
FOR EACH ROW EXECUTE FUNCTION fn_inscritos_sync();

\echo '=== Disparador creado ==='
SELECT tgname, tgenabled FROM pg_trigger WHERE tgrelid = 'inscripciones'::regclass AND NOT tgisinternal;

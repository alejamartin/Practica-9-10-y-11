-- ============================================================================
-- Ejercicio 4.1 - pruebas. Se ejecuta en universidad_copia, despues de 03.
-- Cada prueba corre dentro de un bloque que termina con una excepcion para deshacer
-- todo, asi que la base queda igual. Si algo falla, el mensaje empieza con FALLO
-- y psql termina con error (-v ON_ERROR_STOP=1).
-- ============================================================================

\echo '=== Punto de partida: ningun grupo descuadrado ==='
SELECT COUNT(*) AS grupos_descuadrados FROM v_grupos_descuadrados;

-- 1. ALTA: el grupo 3 (CS102-A) tiene 2 inscritos; con la alta de 2024-002 debe tener 3
DO $$
DECLARE n int; v int;
BEGIN
  BEGIN
    INSERT INTO inscripciones (matricula_estudiante, id_grupo, fecha_inscripcion, estado)
    VALUES ('2024-002', 3, DATE '2024-08-20', 'Inscrito');
    SELECT inscritos INTO v FROM grupos WHERE id_grupo = 3;
    IF v <> 3 THEN RAISE EXCEPTION 'FALLO 4.1-alta: grupo 3 quedo en % (esperado 3)', v; END IF;
    SELECT COUNT(*) INTO n FROM v_grupos_descuadrados;
    IF n <> 0 THEN RAISE EXCEPTION 'FALLO 4.1-alta: % grupos descuadrados', n; END IF;
    RAISE NOTICE 'OK 4.1-alta: grupo 3 paso de 2 a 3 y no hay grupos descuadrados';
    RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'PRUEBA_OK_DESHACER' THEN RAISE; END IF;
  END;
END $$;

-- 2. BAJA: el grupo 4 (CS102-B) tiene 1 inscrito (2023-003); al borrarlo debe quedar en 0
DO $$
DECLARE n int; v int;
BEGIN
  BEGIN
    DELETE FROM inscripciones WHERE matricula_estudiante = '2023-003' AND id_grupo = 4;
    SELECT inscritos INTO v FROM grupos WHERE id_grupo = 4;
    IF v <> 0 THEN RAISE EXCEPTION 'FALLO 4.1-baja: grupo 4 quedo en % (esperado 0)', v; END IF;
    SELECT COUNT(*) INTO n FROM v_grupos_descuadrados;
    IF n <> 0 THEN RAISE EXCEPTION 'FALLO 4.1-baja: % grupos descuadrados', n; END IF;
    RAISE NOTICE 'OK 4.1-baja: grupo 4 paso de 1 a 0 y no hay grupos descuadrados';
    RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'PRUEBA_OK_DESHACER' THEN RAISE; END IF;
  END;
END $$;

-- 3. CAMBIO DE GRUPO: 2024-001 pasa del grupo 1 (2 inscritos) al grupo 2 (0 inscritos)
DO $$
DECLARE n int; v1 int; v2 int;
BEGIN
  BEGIN
    UPDATE inscripciones SET id_grupo = 2 WHERE matricula_estudiante = '2024-001' AND id_grupo = 1;
    SELECT inscritos INTO v1 FROM grupos WHERE id_grupo = 1;
    SELECT inscritos INTO v2 FROM grupos WHERE id_grupo = 2;
    IF v1 <> 1 OR v2 <> 1 THEN
      RAISE EXCEPTION 'FALLO 4.1-cambio: grupo 1=% (esperado 1), grupo 2=% (esperado 1)', v1, v2;
    END IF;
    SELECT COUNT(*) INTO n FROM v_grupos_descuadrados;
    IF n <> 0 THEN RAISE EXCEPTION 'FALLO 4.1-cambio: % grupos descuadrados', n; END IF;
    RAISE NOTICE 'OK 4.1-cambio: grupo 1 paso de 2 a 1, grupo 2 de 0 a 1, sin grupos descuadrados';
    RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'PRUEBA_OK_DESHACER' THEN RAISE; END IF;
  END;
END $$;

-- 4. DONDE NO DEBE ACTUAR: cambiar una calificacion, o poner el mismo id_grupo, no toca inscritos
DO $$
DECLARE n int; v int;
BEGIN
  BEGIN
    UPDATE inscripciones SET calificacion_parcial3 = 9.0
    WHERE matricula_estudiante = '2024-001' AND id_grupo = 1;
    UPDATE inscripciones SET id_grupo = 1
    WHERE matricula_estudiante = '2024-001' AND id_grupo = 1;
    SELECT inscritos INTO v FROM grupos WHERE id_grupo = 1;
    IF v <> 2 THEN RAISE EXCEPTION 'FALLO 4.1-no-actua: grupo 1 quedo en % (esperado 2)', v; END IF;
    SELECT COUNT(*) INTO n FROM v_grupos_descuadrados;
    IF n <> 0 THEN RAISE EXCEPTION 'FALLO 4.1-no-actua: % grupos descuadrados', n; END IF;
    RAISE NOTICE 'OK 4.1-no-actua: calificacion y mismo grupo no cambian inscritos (sigue en 2)';
    RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'PRUEBA_OK_DESHACER' THEN RAISE; END IF;
  END;
END $$;

-- 5. EXPERIMENTO d (borrar un estudiante): 2022-001 tiene inscripciones en los grupos 7, 8 y 17.
-- Su tutoria tiene ON DELETE RESTRICT, asi que primero se borra; el estudiante arrastra sus
-- inscripciones por ON DELETE CASCADE y el disparador debe descontarlas.
DO $$
DECLARE n int; v7 int; v8 int; v17 int;
BEGIN
  BEGIN
    DELETE FROM tutorias WHERE matricula_estudiante = '2022-001';
    DELETE FROM estudiantes WHERE matricula = '2022-001';
    SELECT inscritos INTO v7  FROM grupos WHERE id_grupo = 7;
    SELECT inscritos INTO v8  FROM grupos WHERE id_grupo = 8;
    SELECT inscritos INTO v17 FROM grupos WHERE id_grupo = 17;
    IF v7 <> 1 OR v8 <> 1 OR v17 <> 0 THEN
      RAISE EXCEPTION 'FALLO 4.1-experimento-d: grupo 7=% (esp 1), grupo 8=% (esp 1), grupo 17=% (esp 0)', v7, v8, v17;
    END IF;
    SELECT COUNT(*) INTO n FROM v_grupos_descuadrados;
    IF n <> 0 THEN RAISE EXCEPTION 'FALLO 4.1-experimento-d: % grupos descuadrados', n; END IF;
    RAISE NOTICE 'OK 4.1-experimento-d: borrar al estudiante 2022-001 dejo los grupos 7, 8 y 17 en 1, 1 y 0, sin descuadres';
    RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'PRUEBA_OK_DESHACER' THEN RAISE; END IF;
  END;
END $$;

-- 6. EL MISMO EXPERIMENTO SIN EL DISPARADOR (se desactiva dentro de la prueba y se deshace):
-- muestra que sin el disparador los 3 grupos quedan descuadrados.
DO $$
DECLARE n int;
BEGIN
  BEGIN
    ALTER TABLE inscripciones DISABLE TRIGGER trg_inscritos;
    DELETE FROM tutorias WHERE matricula_estudiante = '2022-001';
    DELETE FROM estudiantes WHERE matricula = '2022-001';
    SELECT COUNT(*) INTO n FROM v_grupos_descuadrados;
    IF n <> 3 THEN RAISE EXCEPTION 'FALLO 4.1-sin-disparador: % grupos descuadrados (esperado 3)', n; END IF;
    RAISE NOTICE 'OK 4.1-sin-disparador: sin el disparador quedan 3 grupos descuadrados (7, 8 y 17)';
    RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'PRUEBA_OK_DESHACER' THEN RAISE; END IF;
  END;
END $$;

\echo '=== Despues de todas las pruebas la base quedo igual: grupos descuadrados ==='
SELECT COUNT(*) AS grupos_descuadrados FROM v_grupos_descuadrados;
SELECT tgname, tgenabled FROM pg_trigger WHERE tgrelid = 'inscripciones'::regclass AND NOT tgisinternal;
\echo '=============== TODO CORRECTO 4.1 ==============='

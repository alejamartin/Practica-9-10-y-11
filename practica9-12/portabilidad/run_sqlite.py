"""Ejercicio 2.3 - ejecuta el esquema de VitalMed y cinco consultas en SQLite.
Uso:  python run_sqlite.py      (usa solo la biblioteca estandar de Python)
"""
import sqlite3, sys, pathlib

AQUI = pathlib.Path(__file__).parent


def secciones(archivo):
    """Parte un .sql en secciones que empiezan con '-- @'."""
    titulo, buf, out = None, [], []
    for linea in (AQUI / archivo).read_text(encoding="utf-8").splitlines():
        if linea.startswith("-- @"):
            if titulo:
                out.append((titulo, "\n".join(buf).strip()))
            titulo, buf = linea[4:].strip(), []
        elif titulo:
            buf.append(linea)
    if titulo:
        out.append((titulo, "\n".join(buf).strip()))
    return out


def mostrar(con, titulo, sql):
    print(f"\n=== {titulo} ===")
    try:
        cur = con.execute(sql)
        filas = cur.fetchall()
        cols = [d[0] for d in cur.description]
        print(" | ".join(cols))
        for f in filas:
            print(" | ".join(str(x) for x in f))
        print(f"({len(filas)} filas)")
    except sqlite3.Error as e:
        print(f"ERROR: {e}")


print("SQLite", sqlite3.sqlite_version)
con = sqlite3.connect(":memory:")
con.executescript((AQUI / "sqlite_01_esquema.sql").read_text(encoding="utf-8"))
con.executescript((AQUI / "sqlite_02_datos.sql").read_text(encoding="utf-8"))
print("Esquema y datos cargados.")

print("\n##### A. Las cinco consultas adaptadas #####")
for t, q in secciones("sqlite_03_consultas.sql"):
    mostrar(con, t, q)

print("\n##### B. Sin adaptar (lo que no da error tambien cuenta) #####")
for t, q in secciones("sqlite_04_sin_adaptar.sql"):
    mostrar(con, t, q)

print("\n##### C. Claves foraneas: con y sin PRAGMA #####")
ins = "INSERT INTO venta (id_venta, fecha, id_empleado) VALUES (999, '2026-12-01 10:00:00', 99)"
try:
    con.execute(ins)
    print("PRAGMA foreign_keys = ON: insertar una venta de un empleado que no existe NO dio error (inesperado)")
except sqlite3.Error as e:
    print(f"PRAGMA foreign_keys = ON: ERROR: {e}")
sin = sqlite3.connect(":memory:")          # conexion nueva: el PRAGMA vale por defecto 0
sin.executescript((AQUI / "sqlite_01_esquema.sql").read_text(encoding="utf-8").replace("PRAGMA foreign_keys = ON;", ""))
sin.executescript((AQUI / "sqlite_02_datos.sql").read_text(encoding="utf-8"))
try:
    sin.execute(ins)
    print("Sin PRAGMA (valor por defecto): la misma insercion SE ACEPTA sin avisar: la base queda con una venta huerfana")
except sqlite3.Error as e:
    print(f"Sin PRAGMA: ERROR: {e}")
print("\n=============== FIN portabilidad ===============")

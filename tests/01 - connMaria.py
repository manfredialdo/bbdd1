import re, sqlite3

db = sqlite3.connect(":memory:")
db.execute("PRAGMA foreign_keys = ON;")

_REGLAS = [
    (r"(?ims)^\s*(CREATE DATABASE|USE|SET NAMES|SET time_zone)\b.*?;", ""),
    (r"(?im)^\s*CONSTRAINT\s+pk_\w+\s+PRIMARY\s+KEY\s*\([^)]+\)\s*,?\s*$", ""),
    (r"(?i)\bCHAR_LENGTH\s*\(", "LENGTH("),
    (r"(?i)\bBIGINT\s+UNSIGNED\s+NOT\s+NULL\s+AUTO_INCREMENT\b", "INTEGER PRIMARY KEY AUTOINCREMENT"),
    (r"(?i)\b(SMALLINT\s+UNSIGNED|TINYINT\(1\))\b", "INTEGER"),
    (r"(?i)\bDECIMAL\(\d+\s*,\s*\d+\)", "NUMERIC"),
    (r"(?i)\s+ON\s+UPDATE\s+CURRENT_TIMESTAMP", ""),
    (r"(?i)\)\s*ENGINE=InnoDB[^;]*;", ");"),
]

def sql(ruta: str):
    """ 
    ejemplo para usar en colab sobre un repo clonado ejecuta sentencia sql
    modo de uso: sql("/content/bbdd1/sql/schema.sql") 
    """
    q = open(ruta, encoding="utf-8").read()
    for p, r in _REGLAS:
        q = re.sub(p, r, q)
    db.executescript(q)
    tablas = [r[0] for r in db.execute("SELECT name FROM sqlite_master WHERE type='table'")]
    print("OK ->", tablas)
    return db

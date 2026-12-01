# Proyecto bbdd1: Laboratorio de conceptos base de datos 1

Repositorio de prácticas, pruebas de concepto y ejercicios integradores basados en los fundamentos de **Base de Datos I** (TUPAD — UTN) y el material de estudio (`apuntes/`). El objetivo es trabajar el modelo relacional, el diseño normalizado, las operaciones CRUD, las consultas avanzadas y la gestión transaccional conectando distintos lenguajes a un motor relacional (esquema principal orientado a **MySQL 8+ / MariaDB 10.6+**, con adaptaciones necesarias si se prueba en **SQLite**).

## 📚 Temario y Conceptos a Evaluar

El desarrollo sigue una progresión desde el diseño estructural hasta la explotación y protección de datos:

1. **Fundamentos y Entorno (SGBD):** Diferencia entre dato e información, arquitectura cliente-servidor y gestión local (XAMPP / MySQL Workbench).
2. **Modelado Conceptual (DER):** Identificación de entidades, atributos, cardinalidad y relaciones en Diagramas Entidad-Relación.
3. **Modelo Relacional e Integridad:** Estructura tabular, Claves Primarias (`PK`), Foráneas (`FK`), Candidatas e integridad referencial y de dominio.
4. **Diseño y Normalización:** Aplicación de Formas Normales (**1FN, 2FN, 3FN**) para eliminar redundancias y criterios de desnormalización controlada.
5. **Lenguaje SQL (DDL, DML y Consultas Avanzadas):**
   * **CRUD de datos (DML):** `INSERT` (Create), `SELECT` (Read), `UPDATE` y `DELETE` con filtros y operadores lógicos.
   * **Agregación y Agrupamiento:** `COUNT`, `SUM`, `AVG`, `MAX`, `MIN`, `GROUP BY` y `HAVING`.
   * **Consultas Multitabla y Reutilización:** `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, Subconsultas (`WHERE` / `FROM` / correlacionadas) y Vistas (`CREATE VIEW`).
6. **Administración, Transacciones y Seguridad:** Gestión de usuarios y permisos, control de concurrencia, propiedades **ACID** (`COMMIT`, `ROLLBACK`) y prevención de inyección SQL mediante consultas parametrizadas.

## 🛠️ Stack Multi-Lenguaje (Pruebas de Conexión y CRUD)

Todas las carpetas trabajan sobre el mismo esquema relacional en **3FN** (`sql/01_schema.sql`) y los mismos datos iniciales (`sql/02_seed.sql`), ejecutando pruebas de CRUD y consultas/reportes equivalentes (ya sea mediante scripts/CLI o endpoints de prueba según cada lenguaje):

| Lenguaje | Librería / Driver / ORM | Enfoque de la Prueba |
| :--- | :--- | :--- |
| **SQL Puro** | MySQL / MariaDB | Scripts base (`01_schema.sql`, `02_seed.sql`, `03_crud_basico.sql`, `04_avanzado.sql`). |
| **Python** | `mysql-connector` / `SQLAlchemy` | Automatización de cargas, manejo de transacciones y consultas parametrizadas. |
| **Java** | `JDBC` / `JPA (Hibernate)` | Mapeo objeto-relacional, repositorios y consultas multitabla. |
| **C#** | `ADO.NET` / `Entity Framework` | Acceso a datos, consultas LINQ/SQL y transacciones ACID. |
| **PHP** | `PDO` / `MySQLi` | Consultas preparadas (`Prepared Statements`) y operaciones CRUD. |
| **JavaScript** | `mysql2` (Node.js) | Consultas asíncronas (`async/await`), pools de conexión y CRUD básico. |
| **TypeScript** | `mysql2` / `Prisma` | Tipado estricto, operaciones CRUD y validación de integridad referencial. |

## 📂 Estructura del Repositorio

```text
├── apuntes/                   # Material teórico, guías y PDFs de la cursada
├── docs/                      # Diagramas DER (Workbench) y esquemas de normalización
├── sql/
│   ├── 01_schema.sql          # DDL: Tablas normalizadas (3FN), PK, FK y restricciones
│   ├── 02_seed.sql            # DML: Datos de prueba (INSERT múltiples)
│   ├── 03_crud_basico.sql     # DML: Operaciones SELECT, UPDATE, DELETE con filtros
│   └── 04_avanzado.sql        # JOINs, Subconsultas, Agregaciones y Vistas (VIEW)
├── python/                    # Implementación con Python (SQLAlchemy / mysql-connector)
├── java/                      # Implementación con Java (JDBC / JPA)
├── csharp/                    # Implementación con C# (ADO.NET / Entity Framework)
├── php/                       # Implementación con PHP (PDO / MySQLi)
├── js/                        # Implementación con JavaScript (Node.js + mysql2)
├── typescript/                # Implementación con TypeScript (mysql2 / Prisma)
└── README.md
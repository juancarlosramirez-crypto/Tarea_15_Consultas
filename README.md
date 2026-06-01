# Sistema de Gestión de Alojamientos - Consultas SQL Optimizadas

Este repositorio contiene el catálogo de consultas SQL diseñadas para el sistema de gestión de alojamientos, alquileres y reservas. El proyecto incluye desde operaciones CRUD básicas hasta análisis avanzados de métricas, agregaciones y optimizaciones de rendimiento a nivel de producción.

## 🛠️ Motor de Base de Datos Utilizado

* **Motor:** PostgreSQL
* **Versión recomendada:** 15 o superior
* **Herramienta de Administración:** pgAdmin 4 (Query Tool) / psql

---

## 📊 Esquema de la Base de Datos

El diseño relacional del sistema está compuesto por las siguientes tablas principales y sus respectivas relaciones:

1.  **`propietarios`**: Almacena la información de los dueños de los inmuebles.
    * `id_propietario` (SERIAL, PK)
    * `nombre` (VARCHAR)
    * `apellido` (VARCHAR)
    * `email` (VARCHAR, UNIQUE)
    * `telefono` (VARCHAR)
    * `fecha_registro` (TIMESTAMP)

2.  **`alojamientos`**: Registra las propiedades disponibles para alquiler.
    * `id_alojamiento` (SERIAL, PK)
    * `id_propietario` (INT, FK -> propietarios)
    * `nombre` (VARCHAR)
    * `tipo` (VARCHAR) — *Apartamento, casa, habitación, etc.*
    * `direccion` (TEXT)
    * `ciudad` (VARCHAR)
    * `pais` (VARCHAR)
    * `precio_noche` (NUMERIC)
    * `capacidad_personas` (INT)
    * `num_habitaciones` (INT)
    * `num_banos` (INT)
    * `activo` (BOOLEAN)

3.  **`huespedes`**: Información de los clientes que realizan reservas.
    * `id_huesped` (SERIAL, PK)
    * `nombre` (VARCHAR)
    * `apellido` (VARCHAR)
    * `email` (VARCHAR, UNIQUE)
    * `nacionalidad` (VARCHAR)

4.  **`reservas`**: Control de las estadías contratadas.
    * `id_reserva` (SERIAL, PK)
    * `id_alojamiento` (INT, FK -> alojamientos)
    * `id_huesped` (INT, FK -> huespedes)
    * `fecha_entrada` (DATE)
    * `fecha_salida` (DATE)
    * `num_personas` (INT)
    * `precio_total` (NUMERIC)
    * `estado` (VARCHAR) — *Pendiente, completada, cancelada*

5.  **`pagos`**: Registro transaccional de los ingresos económicos.
    * `id_pago` (SERIAL, PK)
    * `id_reserva` (INT, FK -> reservas)
    * `monto` (NUMERIC)
    * `fecha_pago` (TIMESTAMP)
    * `metodo_pago` (VARCHAR) — *Tarjeta, efectivo, transferencia*
    * `estado_pago` (VARCHAR)

6.  **`resenas`**: Evaluaciones y feedback de los huéspedes sobre las propiedades.
    * `id_resena` (SERIAL, PK)
    * `id_alojamiento` (INT, FK -> alojamientos)
    * `id_huesped` (INT, FK -> huespedes)
    * `calificacion` (INT) — *Rango de 1 a 5*
    * `comentario` (TEXT)
    * `fecha_resena` (DATE)

---

## 🚀 Características del Script SQL

El script `.sql` adjunto en este repositorio ha sido refactorizado bajo estándares profesionales para garantizar la eficiencia del servidor:

* **Consultas Atómicas:** Implementación de Expresiones de Tabla Comunes (`WITH` CTE) para inserciones múltiples en una sola transacción.
* **Arquitectura Anti-Write Amplification:** Filtros avanzados en sentencias `UPDATE` para mitigar la generación de *Dead Tuples* innecesarios en PostgreSQL.
* **Estrategia Anti-Join:** Reemplazo de cláusulas costosas como `GROUP BY + HAVING COUNT(*) = 0` por la combinación altamente eficiente de `LEFT JOIN + WHERE IS NULL`.
* **Integridad de Agregación:** Agrupamientos estrictos basados en Llaves Primarias (`PRIMARY KEY`) para evitar colisiones semánticas por nombres duplicados.
* **Análisis Avanzado:** Inclusión de funciones de ventana analíticas como `DENSE_RANK()`.

---
-- 01. INSERT - Insertar propietario
INSERT INTO propietarios (
  nombre, 
    apellido, 
    email, 
    telefono
) VALUES (
    'Roberto', 
    'Hernández', 
    'roberto.h@email.com', 
    '+503-7890-1234'
)
RETURNING id_propietario, fecha_registro;

-- 02. INSERT - Insertar alojamiento vinculado

INSERT INTO alojamientos (
    id_propietario, 
    nombre, 
    tipo, 
    direccion, 
    ciudad, 
    pais, 
    precio_noche, 
    capacidad_personas, 
    num_habitaciones, 
    num_banos
) 
SELECT 
    p.id_propietario, 
    'Apartamento Vista Hermosa', 
    'apartamento', 
    'Av. Magnolias #456', 
    'San Salvador', 
    'El Salvador', 
    85.00, 
    4, 
    2, 
    2
FROM propietarios AS p
WHERE p.email = 'roberto.h@email.com'
LIMIT 1
RETURNING id_alojamiento;

-- 03. INSERT - Huésped y reserva
WITH nuevo_huesped AS (
    INSERT INTO huespedes (
        nombre, 
        apellido, 
        email, 
        nacionalidad
    ) VALUES (
        'Carlos', 
        'Gutiérrez', 
        'carlos.g@email.com', 
        'Costa Rica'
    )
    RETURNING id_huesped
)
INSERT INTO reservas (
    id_alojamiento, 
    id_huesped, 
    fecha_entrada, 
    fecha_salida, 
    num_personas, 
    precio_total
)
SELECT 
    11, -- ID del alojamiento asignado
    nh.id_huesped, 
    '2026-06-10', 
    '2026-06-15', 
    3, 
    425.00
FROM nuevo_huesped AS nh
RETURNING id_reserva;

-- 04. INSERT - Insertar pago
INSERT INTO pagos (
    id_reserva, 
    monto, 
    metodo_pago,
    estado_pago
) VALUES (
    15, 
    425.00, 
    'tarjeta',
    'completado'
)
RETURNING id_pago, fecha_pago;

-- 05. SELECT - Alojamientos activos
SELECT 
    al.nombre, 
    al.tipo, 
    al.ciudad, 
    al.precio_noche
FROM alojamientos AS al
WHERE al.activo = TRUE
ORDER BY al.precio_noche DESC, al.ciudad ASC;

-- 06. SELECT - Huéspedes por país
SELECT 
    hue.nombre, 
    hue.apellido, 
    hue.email, 
    hue.nacionalidad
FROM huespedes AS hue
WHERE hue.nacionalidad = 'Estados Unidos'
ORDER BY hue.apellido ASC, hue.nombre ASC;y

-- 07. SELECT - Reservas por fechas (BETWEEN)
SELECT 
    res.id_reserva, 
    res.fecha_entrada, 
    res.fecha_salida, 
    (res.fecha_salida - res.fecha_entrada) AS noches_estadia,
    res.precio_total
FROM reservas AS res
WHERE res.fecha_entrada BETWEEN '2025-07-01' AND '2025-08-31'
ORDER BY res.fecha_entrada ASC;

-- 08. UPDATE - Actualizar precio
UPDATE alojamientos AS al
SET precio_noche = 50.00
WHERE al.id_alojamiento = 1
RETURNING al.id_alojamiento, al.nombre, al.precio_noche AS precio_actualizado;

-- 09. UPDATE - Estado reserva
UPDATE reservas AS res
SET estado = 'completada'
WHERE res.id_reserva = 5
  AND res.estado IS DISTINCT FROM 'completada'
RETURNING res.id_reserva, res.estado;

-- 10. DELETE - Eliminar reseña
DELETE FROM resenas AS re
WHERE re.id_resena = 3
RETURNING re.id_resena, re.id_alojamiento, re.calificacion, re.comentario;

-- 11. JOIN - Reservas + huésped (INNER JOIN)
SELECT 
    res.id_reserva,
    res.fecha_entrada,
    res.precio_total,
    CONCAT(hue.nombre, ' ', hue.apellido) AS nombre_completo_huesped,
    hue.nacionalidad
FROM reservas AS res
INNER JOIN huespedes AS hue 
    ON res.id_huesped = hue.id_huesped
ORDER BY res.fecha_entrada DESC;

-- 12. JOIN - Alojamiento completo (INNER JOIN múltiple)
SELECT 
    al.nombre AS nombre_alojamiento,
    al.ciudad,
    CONCAT(prop.nombre, ' ', prop.apellido) AS nombre_completo_propietario,
    res.fecha_entrada
FROM alojamientos AS al
INNER JOIN propietarios AS prop 
    ON al.id_propietario = prop.id_propietario
INNER JOIN reservas AS res 
    ON al.id_alojamiento = res.id_alojamiento
ORDER BY al.ciudad ASC, res.fecha_entrada ASC;

-- 13. JOIN - Pagos + reservas (JOIN combinado)
SELECT 
    pag.id_pago,
    pag.monto,
    pag.metodo_pago,
    res.fecha_entrada,
    CONCAT(hue.nombre, ' ', hue.apellido) AS nombre_completo_huesped
FROM pagos AS pag
INNER JOIN reservas AS res 
    ON pag.id_reserva = res.id_reserva
INNER JOIN huespedes AS hue 
    ON res.id_huesped = hue.id_huesped
ORDER BY pag.id_pago DESC;

-- 14. LEFT JOIN - Sin reseñas (incluye nulls)
SELECT 
    al.nombre AS nombre_alojamiento,
    al.ciudad,
    0 AS total_resenas
FROM alojamientos AS al
LEFT JOIN resenas AS re 
    ON al.id_alojamiento = re.id_alojamiento
WHERE re.id_resena IS NULL
ORDER BY al.nombre ASC;

-- 15. LEFT JOIN - Sin reservas (filtrar null)
SELECT 
    al.nombre AS nombre_alojamiento,
    al.ciudad,
    al.tipo AS tipo_alojamiento
FROM alojamientos AS al
LEFT JOIN reservas AS res 
    ON al.id_alojamiento = res.id_alojamiento
WHERE res.id_reserva IS NULL
ORDER BY al.ciudad ASC;

-- 16. AGG - Total ingresos (SUM)
SELECT 
    al.id_alojamiento,
    al.nombre AS nombre_alojamiento,
    SUM(res.precio_total) AS ingresos_totales
FROM alojamientos AS al
INNER JOIN reservas AS res 
    ON al.id_alojamiento = res.id_alojamiento
GROUP BY al.id_alojamiento, al.nombre
ORDER BY ingresos_totales DESC;

-- 17. AGG - Promedio rating (AVG)
SELECT 
    al.id_alojamiento,
    al.nombre AS nombre_alojamiento,
    ROUND(AVG(re.calificacion), 2) AS promedio_calificacion,
    COUNT(re.id_resena) AS cantidad_resenas
FROM alojamientos AS al
INNER JOIN resenas AS re 
    ON al.id_alojamiento = re.id_alojamiento
GROUP BY al.id_alojamiento, al.nombre
ORDER BY promedio_calificacion DESC, cantidad_resenas DESC;

-- 18. AGG - Top alojamientos (COUNT + LIMIT)
SELECT 
    al.id_alojamiento,
    al.nombre AS nombre_alojamiento,
    al.ciudad,
    COUNT(res.id_reserva) AS total_reservas
FROM alojamientos AS al
INNER JOIN reservas AS res 
    ON al.id_alojamiento = res.id_alojamiento
GROUP BY al.id_alojamiento, al.nombre, al.ciudad
ORDER BY total_reservas DESC, al.nombre ASC
LIMIT 5;


-- 19. HAVING - Más de 3 reservas (GROUP BY + HAVING)
SELECT 
    al.id_alojamiento,
    al.nombre AS nombre_alojamiento,
    COUNT(res.id_reserva) AS total_reservas
FROM alojamientos AS al
INNER JOIN reservas AS res 
    ON al.id_alojamiento = res.id_alojamiento
GROUP BY al.id_alojamiento, al.nombre
HAVING COUNT(res.id_reserva) > 1
ORDER BY total_reservas DESC;

-- 20. Subconsulta - Alojamiento más caro (Subquery)
WITH alojamientos_metricas AS (
    SELECT 
        al.nombre AS nombre_alojamiento,
        al.ciudad,
        al.precio_noche,
        DENSE_RANK() OVER (ORDER BY al.precio_noche DESC) AS ranking_precio
    FROM alojamientos AS al
)
SELECT 
    nombre_alojamiento,
    ciudad,
    precio_noche
FROM alojamientos_metricas
WHERE ranking_precio = 1;WITH alojamientos_metricas AS (
    SELECT 
        al.nombre AS nombre_alojamiento,
        al.ciudad,
        al.precio_noche,
        DENSE_RANK() OVER (ORDER BY al.precio_noche DESC) AS ranking_precio
    FROM alojamientos AS al
)
SELECT 
    nombre_alojamiento,
    ciudad,
    precio_noche
FROM alojamientos_metricas
WHERE ranking_precio = 1;

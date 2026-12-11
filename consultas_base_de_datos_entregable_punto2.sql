USE db_agendamiento_citas; 

-- ====================================================================================================
-- CATEGORÍA 1: CONSULTAS BÁSICAS (SELECT Y DISTINCT)
-- ====================================================================================================

-- Consulta 1.1: Obtiene el nombre completo y teléfono de todos los clientes registrados.
-- Resultado: Listado de contacto de los clientes sin mostrar cédulas ni datos de usuario.
SELECT nombres, apellidos, telefono
FROM Cliente;

-- Consulta 1.2: Muestra los sectores comerciales disponibles sin repetir valores.
-- Resultado: Lista única de categorías de negocio ('Restaurante', 'Barberia', 'Consultorio').
SELECT DISTINCT sector
FROM Empresa;

-- Consulta 1.3: Consulta el correo electrónico y rol de cada cuenta registrada.
-- Resultado: Lista de usuarios del sistema indicando si son Administrador, Empresario o Cliente.
SELECT email, rol
FROM Usuario;

-- Consulta 1.4: Lista el nombre y la capacidad máxima de cada recurso físico.
-- Resultado: Tabla con el identificador de cada mesa, puesto o consultorio y cuántas personas admite.
SELECT identificador, capacidad
FROM Recurso;

-- Consulta 1.5: Consulta la fecha y el estado actual de todas las citas agendadas.
-- Resultado: Listado general con las fechas de reserva y si están Pendientes, Confirmadas, etc.
SELECT fecha_reserva, estado
FROM Reserva;

-- Consulta 1.6: Muestra los distintos estados que tienen los pagos registrados.
-- Resultado: Valores únicos del estado de pago ('Aprobado', 'Pendiente', 'Rechazado').
SELECT DISTINCT estado
FROM Pago;

-- Consulta 1.7: Lista las especialidades registradas entre los empleados sin duplicados.
-- Resultado: Catálogo único de especialidades de atención que ofrecen los empleados.
SELECT DISTINCT especialidad
FROM Empleado;

-- Consulta 1.8: Muestra las zonas o ubicaciones configuradas para las mesas.
-- Resultado: Listado de ubicaciones disponibles (terraza, salón principal, zona VIP, etc.).
SELECT ubicacion
FROM mesaDetalle;

-- Consulta 1.9: Consulta el equipamiento disponible en cada consultorio.
-- Resultado: Lista con la descripción de equipos médicos u odontológicos por consultorio.
SELECT equipamiento
FROM consultorioDetalle;

-- Consulta 1.10: Lista los motivos por los cuales se han registrado sanciones.
-- Resultado: Listado de razones de sanción aplicadas a establecimientos.
SELECT motivo
FROM Sancion;


-- ====================================================================================================
-- CATEGORÍA 2: FILTROS, ORDENAMIENTO Y PAGINACIÓN (WHERE, ORDER BY, LIMIT, OFFSET)
-- ====================================================================================================

-- Consulta 2.1: Busca las reservas confirmadas de un cliente específico (idCliente = 1).
-- Resultado: Citas activas y confirmadas pertenecientes al cliente con ID 1.
SELECT *
FROM Reserva
WHERE estado = 'Confirmada' AND idCliente = 1;

-- Consulta 2.2: Filtra los pagos realizados durante todo el mes de junio de 2026.
-- Resultado: Registros de pagos cuya fecha está dentro del rango del 1 al 30 de junio.
SELECT *
FROM Pago
WHERE fecha_pago BETWEEN '2026-06-01 00:00:00' AND '2026-06-30 23:59:59';

-- Consulta 2.3: Filtra las empresas que pertenecen al sector Restaurante o Barbería.
-- Resultado: Listado de negocios que coinciden con cualquiera de esos dos sectores.
SELECT *
FROM Empresa
WHERE sector IN ('Restaurante', 'Barberia');

-- Consulta 2.4: Busca cuentas de usuario cuyo correo termine en 'mail.com'.
-- Resultado: Usuarios registrados con correos que coinciden con ese patrón de dominio.
SELECT *
FROM Usuario
WHERE email LIKE '%mail.com';

-- Consulta 2.5: Ordena los pagos desde el monto más alto al más bajo, y luego por fecha.
-- Resultado: Listado de transacciones priorizando los valores más altos primero.
SELECT idPago, monto, fecha_pago
FROM Pago
ORDER BY monto DESC, fecha_pago ASC;

-- Consulta 2.6: Obtiene los primeros 10 clientes registrados (página 1).
-- Resultado: Primer bloque de 10 clientes para mostrar en tabla paginada.
SELECT idCliente, nombres, apellidos
FROM Cliente
LIMIT 10 OFFSET 0;

-- Consulta 2.7: Obtiene los siguientes 10 clientes registrados (página 2, registros 11 al 20).
-- Resultado: Segundo bloque de 10 clientes saltando los primeros 10 registros.
SELECT idCliente, nombres, apellidos
FROM Cliente
LIMIT 10 OFFSET 10;

-- Consulta 2.8: Lista las reservas activas descartando las que fueron canceladas.
-- Resultado: Citas en estado Pendiente, Confirmada o Completada.
SELECT idReserva, fecha_reserva, estado
FROM Reserva
WHERE estado <> 'Cancelada';

-- Consulta 2.9: Ordena los empleados alfabéticamente por su nombre de la A a la Z.
-- Resultado: Directorio ordenado de empleados junto con su especialidad.
SELECT nombres, especialidad
FROM Empleado
ORDER BY nombres ASC;

-- Consulta 2.10: Busca recursos físicos con capacidad para 4 o más personas.
-- Resultado: Mesas o espacios amplios aptos para grupos.
SELECT identificador, capacidad, tipo_recurso
FROM Recurso
WHERE capacidad >= 4;


-- ====================================================================================================
-- CATEGORÍA 3: UNIONES ENTRE TABLAS (INNER JOIN, LEFT JOIN, RIGHT JOIN)
-- ====================================================================================================

-- Consulta 3.1: Muestra cada reserva junto con el nombre del cliente y el recurso asignado.
-- Resultado: Detalle de citas con ID, fecha, nombre del cliente y nombre del recurso reservado.
SELECT
    Reserva.idReserva,
    Reserva.fecha_reserva,
    Cliente.nombres AS nombre_cliente,
    Recurso.identificador AS recurso_asignado
FROM Reserva
INNER JOIN Cliente ON Reserva.idCliente = Cliente.idCliente
INNER JOIN Recurso ON Reserva.idRecurso = Recurso.idRecurso;

-- Consulta 3.2: Relaciona cada empresa con los datos de contacto de su empresario dueño.
-- Resultado: Listado de negocios con su sector, nombre del propietario y teléfono.
SELECT
    Empresa.nombre_comercial,
    Empresa.sector,
    Empresario.nombres AS nombre_empresario,
    Empresario.telefono
FROM Empresa
INNER JOIN Empresario ON Empresa.idEmpresario = Empresario.idEmpresario;

-- Consulta 3.3: Lista todas las empresas y sus empleados asignados (incluye empresas sin empleados).
-- Resultado: Todas las empresas; si alguna no tiene empleados aún, muestra NULL en esas columnas.
SELECT
    Empresa.nombre_comercial,
    Empleado.nombres AS nombre_empleado,
    Empleado.especialidad
FROM Empresa
LEFT JOIN Empleado ON Empresa.idEmpresa = Empleado.idEmpresa;

-- Consulta 3.4: Lista todos los recursos y agrega su ubicación y comensales si son de tipo Mesa.
-- Resultado: Catálogo de recursos mostrando detalle de mesa cuando aplica, o NULL en otros tipos.
SELECT
    Recurso.idRecurso,
    Recurso.identificador,
    mesaDetalle.ubicacion,
    mesaDetalle.comensales
FROM Recurso
LEFT JOIN mesaDetalle ON Recurso.idRecurso = mesaDetalle.idRecurso;

-- Consulta 3.5: Muestra todos los recursos físicos junto con el nombre de la empresa dueña.
-- Resultado: Inventario completo de recursos con el establecimiento al que pertenecen.
SELECT
    Recurso.identificador AS recurso,
    Empresa.nombre_comercial AS empresa
FROM Empresa
RIGHT JOIN Recurso ON Empresa.idEmpresa = Recurso.idEmpresa;

-- Consulta 3.6: Muestra todas las sanciones registradas junto con el administrador que las aplicó.
-- Resultado: Historial de sanciones con motivo, fecha y usuario administrador responsable.
SELECT
    Sancion.motivo,
    Sancion.fecha_sancion,
    Administrador.nombre_usuario AS moderador
FROM Administrador
RIGHT JOIN Sancion ON Administrador.idAdministrador = Sancion.idAdministrador;

-- Consulta 3.7: Une reserva, cliente y pago para ver el estado financiero de cada cita.
-- Resultado: Comprobante con ID de reserva, nombre del cliente, monto y estado del pago.
SELECT
    Reserva.idReserva,
    Cliente.nombres AS cliente,
    Pago.monto,
    Pago.estado AS estado_pago
FROM Reserva
INNER JOIN Cliente ON Reserva.idCliente = Cliente.idCliente
INNER JOIN Pago ON Reserva.idReserva = Pago.idReserva;

-- Consulta 3.8: Identifica los recursos físicos que todavía no tienen ninguna reserva asociada.
-- Resultado: Lista de mesas, consultorios o puestos libres sin historial de citas.
SELECT
    Recurso.idRecurso,
    Recurso.identificador,
    Recurso.tipo_recurso,
    Empresa.nombre_comercial AS empresa
FROM Recurso
INNER JOIN Empresa ON Recurso.idEmpresa = Empresa.idEmpresa
LEFT JOIN Reserva ON Recurso.idRecurso = Reserva.idRecurso
WHERE Reserva.idReserva IS NULL;

-- Consulta 3.9: Lista los recursos y muestra su equipamiento clínico si corresponden a un consultorio.
-- Resultado: Recursos con equipamiento y permiso de mascotas cuando son consultorios, o NULL si no.
SELECT
    Recurso.identificador,
    consultorioDetalle.equipamiento,
    consultorioDetalle.mascotas_admitidas
FROM Recurso
LEFT JOIN consultorioDetalle ON Recurso.idRecurso = consultorioDetalle.idRecurso;

-- Consulta 3.10: Muestra las reservas que ya recibieron calificación por parte del cliente.
-- Resultado: ID de reserva, fecha, cantidad de estrellas y comentario escrito por el usuario.
SELECT
    Reserva.idReserva,
    Reserva.fecha_reserva,
    Calificacion.estrellas,
    Calificacion.comentarios
FROM Reserva
INNER JOIN Calificacion ON Reserva.idReserva = Calificacion.idReserva;


-- ====================================================================================================
-- CATEGORÍA 4: SUBCONSULTAS (IN, NOT IN, =, EXISTS Y TABLAS DERIVADAS EN FROM)
-- ====================================================================================================

-- Consulta 4.1: Busca los clientes que tienen al menos una reserva en estado 'Completada'.
-- Resultado: Nombre, apellido y teléfono de los clientes que ya asistieron a una cita.
SELECT nombres, apellidos, telefono
FROM Cliente
WHERE idCliente IN (
    SELECT idCliente
    FROM Reserva
    WHERE estado = 'Completada'
);

-- Consulta 4.2: Lista los clientes que están registrados pero nunca han hecho una reserva.
-- Resultado: Datos de contacto de clientes sin citas registradas en la tabla Reserva.
SELECT nombres, apellidos, telefono
FROM Cliente
WHERE idCliente NOT IN (
    SELECT DISTINCT idCliente
    FROM Reserva
);

-- Consulta 4.3: Obtiene el pago con el valor más alto registrado en toda la base de datos.
-- Resultado: Fila del pago cuyo monto coincide con el máximo encontrado en la tabla Pago.
SELECT idPago, monto, estado, fecha_pago
FROM Pago
WHERE monto = (
    SELECT MAX(monto)
    FROM Pago
);

-- Consulta 4.4: Filtra los pagos aprobados que superan los $50.000 usando una subconsulta en FROM.
-- Resultado: ID de reserva y monto de los pagos aprobados mayores a 50.000.
SELECT aprobados.idReserva, aprobados.monto
FROM (
    SELECT idReserva, monto, estado
    FROM Pago
    WHERE estado = 'Aprobado'
) AS aprobados
WHERE aprobados.monto > 50000.00;

-- Consulta 4.5: Muestra las empresas que ya tienen al menos un recurso físico creado.
-- Resultado: Nombre comercial y sector de los negocios listos para recibir reservas.
SELECT nombre_comercial, sector
FROM Empresa
WHERE EXISTS (
    SELECT 1
    FROM Recurso
    WHERE Recurso.idEmpresa = Empresa.idEmpresa
);

-- Consulta 4.6: Muestra los pagos cuyo valor es mayor al promedio general de todos los pagos.
-- Resultado: Transacciones que están por encima del ticket promedio de la plataforma.
SELECT idPago, monto, estado, fecha_pago
FROM Pago
WHERE monto > (
    SELECT AVG(monto)
    FROM Pago
);

-- Consulta 4.7: Lista los clientes que tienen pagos pendientes por aprobar o cancelar.
-- Resultado: Nombre, apellido y teléfono de clientes con cobros en estado 'Pendiente'.
SELECT nombres, apellidos, telefono
FROM Cliente
WHERE idCliente IN (
    SELECT Reserva.idCliente
    FROM Reserva
    INNER JOIN Pago ON Reserva.idReserva = Pago.idReserva
    WHERE Pago.estado = 'Pendiente'
);

-- Consulta 4.8: Lista las empresas que tienen al menos una calificación baja (1 o 2 estrellas).
-- Resultado: Negocios que recibieron reseñas negativas y requieren revisión.
SELECT idEmpresa, nombre_comercial, sector
FROM Empresa
WHERE idEmpresa IN (
    SELECT Recurso.idEmpresa
    FROM Recurso
    INNER JOIN Reserva ON Recurso.idRecurso = Reserva.idRecurso
    INNER JOIN Calificacion ON Reserva.idReserva = Calificacion.idReserva
    WHERE Calificacion.estrellas <= 2
);

-- Consulta 4.9: Cuenta cuántas citas tiene cada cliente y filtra los que tienen 2 o más reservas.
-- Resultado: ID de cliente y total de citas para usuarios frecuentes.
SELECT resumen.idCliente, resumen.total_citas
FROM (
    SELECT idCliente, COUNT(*) AS total_citas
    FROM Reserva
    GROUP BY idCliente
) AS resumen
WHERE resumen.total_citas >= 2;

-- Consulta 4.10: Lista los empleados que trabajan en empresas que se encuentran activas (estado = 1).
-- Resultado: Nombres y especialidad del personal habilitado en negocios activos.
SELECT Empleado.nombres, Empleado.especialidad
FROM Empleado
WHERE EXISTS (
    SELECT 1
    FROM Empresa
    WHERE Empresa.idEmpresa = Empleado.idEmpresa
      AND Empresa.estado = 1
);


-- ====================================================================================================
-- CATEGORÍA 5: AGRUPACIÓN Y FUNCIONES DE AGREGACIÓN (GROUP BY, HAVING, COUNT, SUM, AVG, MAX, MIN)
-- ====================================================================================================

-- Consulta 5.1: Cuenta cuántas reservas hay registradas según su estado.
-- Resultado: Cantidad de citas agrupadas por Pendiente, Confirmada, Completada y Cancelada.
SELECT estado, COUNT(*) AS total_reservas
FROM Reserva
GROUP BY estado;

-- Consulta 5.2: Calcula el total de pagos aprobados, suma recaudada, promedio, valor máximo y mínimo.
-- Resultado: Resumen financiero general de todos los pagos aprobados.
SELECT
    COUNT(*) AS total_pagos_aprobados,
    SUM(monto) AS ingreso_total,
    AVG(monto) AS pago_promedio,
    MAX(monto) AS pago_mas_alto,
    MIN(monto) AS pago_mas_bajo
FROM Pago
WHERE estado = 'Aprobado';

-- Consulta 5.3: Filtra los clientes que han realizado más de 2 reservas usando HAVING.
-- Resultado: ID del cliente y su total de reservas cuando supera las 2 citas.
SELECT idCliente, COUNT(*) AS cantidad_reservas
FROM Reserva
GROUP BY idCliente
HAVING COUNT(*) > 2;

-- Consulta 5.4: Calcula el promedio de comensales por ubicación en las mesas registradas.
-- Resultado: Capacidad promedio de personas según cada zona del restaurante.
SELECT ubicacion, AVG(comensales) AS promedio_comensales
FROM mesaDetalle
GROUP BY ubicacion;

-- Consulta 5.5: Cuenta cuántos recursos físicos hay registrados por cada tipo.
-- Resultado: Total de Mesas, Consultorios y Barberos creados en el sistema.
SELECT tipo_recurso, COUNT(*) AS total_recursos
FROM Recurso
GROUP BY tipo_recurso;

-- Consulta 5.6: Suma el dinero total de las transacciones según el estado del pago.
-- Resultado: Monto acumulado separado por Aprobado, Pendiente y Rechazado.
SELECT estado, SUM(monto) AS suma_total_monto
FROM Pago
GROUP BY estado;

-- Consulta 5.7: Muestra los estados de pago cuya suma total supera los $100.000.
-- Resultado: Estados de transacción cuyo monto acumulado es mayor a 100.000.
SELECT estado, SUM(monto) AS acumulado_monto
FROM Pago
GROUP BY estado
HAVING SUM(monto) > 100000.00;

-- Consulta 5.8: Cuenta cuántos empleados tiene registrados cada empresa.
-- Resultado: ID de la empresa y cantidad de empleados vinculados.
SELECT idEmpresa, COUNT(*) AS total_empleados
FROM Empleado
GROUP BY idEmpresa;

-- Consulta 5.9: Calcula el promedio de estrellas obtenido por cada empresa en sus reseñas.
-- Resultado: Ranking de empresas ordenadas desde la mejor calificación promedio hasta la más baja.
SELECT
    Empresa.nombre_comercial,
    COUNT(Calificacion.idCalificacion) AS total_resenas,
    ROUND(AVG(Calificacion.estrellas), 2) AS promedio_estrellas
FROM Empresa
INNER JOIN Recurso ON Empresa.idEmpresa = Recurso.idEmpresa
INNER JOIN Reserva ON Recurso.idRecurso = Reserva.idRecurso
INNER JOIN Calificacion ON Reserva.idReserva = Calificacion.idReserva
GROUP BY Empresa.idEmpresa, Empresa.nombre_comercial
ORDER BY promedio_estrellas DESC;

-- Consulta 5.10: Cuenta cuántas sanciones ha registrado cada administrador.
-- Resultado: ID del administrador y número total de sanciones emitidas.
SELECT idAdministrador, COUNT(*) AS total_sanciones_emitidas
FROM Sancion
GROUP BY idAdministrador;


-- ====================================================================================================
-- CATEGORÍA 6: MANIPULACIÓN DE DATOS - DML (INSERT, UPDATE, DELETE)
-- ====================================================================================================

-- Consulta 6.1: Crea una cuenta de usuario y luego inserta el nuevo cliente asociado a ese ID.
-- Resultado: Registra el usuario y agrega su perfil en la tabla Cliente sin error de llave foránea.
INSERT INTO Usuario (email, contrasena, rol)
VALUES ('andres.sanchez.nuevo@mail.com', SHA2('Clave1234*', 256), 'Cliente');

INSERT INTO Cliente (cedula, nombres, apellidos, telefono, idUsuario)
VALUES ('1001999', 'Andrés', 'Sánchez', '3101112233', LAST_INSERT_ID());

-- Consulta 6.2: Registra una nueva empresa en el sector de Barbería.
-- Resultado: Crea una fila nueva en la tabla Empresa con estado activo (1).
INSERT INTO Empresa (nombre_comercial, sector, direccion, estado, idEmpresario)
VALUES ('Barbería Estilo Urbano', 'Barberia', 'Calle 100 # 15-20', 1, 1);

-- Consulta 6.3: Agrega un nuevo recurso de tipo Barbero para una empresa.
-- Resultado: Inserta un puesto de barbería en la tabla Recurso.
INSERT INTO Recurso (identificador, capacidad, tipo_recurso, estado, idEmpresa)
VALUES ('Puesto Barba 5', 1, 'Barbero', 1, 1);

-- Consulta 6.4: Registra un nuevo empleado en una empresa existente.
-- Resultado: Inserta un barbero con su cédula, especialidad y correo en la tabla Empleado.
INSERT INTO Empleado (nombres, cedula, especialidad, email, estado, idEmpresa)
VALUES ('Mateo Barbero', '901999', 'Fade & Barber', 'mateo@barberia.com', 1, 1);

-- Consulta 6.5: Agenda una nueva reserva en estado Pendiente.
-- Resultado: Crea una cita en la tabla Reserva conectando cliente, recurso y empleado.
INSERT INTO Reserva (fecha_reserva, hora_inicio, hora_fin, check_in, estado, idCliente, idRecurso, idEmpleado)
VALUES ('2026-08-15', '10:00:00', '11:00:00', 0, 'Pendiente', 1, 1, 1);

-- Consulta 6.6: Registra un pago pendiente asociado a la reserva recién creada.
-- Resultado: Inserta un registro de cobro en la tabla Pago con la fecha y hora actual.
INSERT INTO Pago (monto, estado, fecha_pago, idReserva)
VALUES (35000.00, 'Pendiente', CURRENT_TIMESTAMP(), LAST_INSERT_ID());

-- Consulta 6.7: Actualiza el teléfono de un cliente buscándolo por su número de cédula.
-- Resultado: Modifica únicamente la columna telefono del cliente con cédula '1001001'.
UPDATE Cliente
SET telefono = '3209998877'
WHERE cedula = '1001001';

-- Consulta 6.8: Cambia el estado de una empresa a inactivo (0).
-- Resultado: Desactiva temporalmente la empresa con ID 5 sin borrar su historial.
UPDATE Empresa
SET estado = 0
WHERE idEmpresa = 5;

-- Consulta 6.9: Confirma una reserva y marca la asistencia del cliente (check_in = 1).
-- Resultado: Actualiza el estado y el check_in de la reserva con ID 10.
UPDATE Reserva
SET estado = 'Confirmada', check_in = 1
WHERE idReserva = 10;

-- Consulta 6.10: Elimina pagos rechazados anteriores al 1 de junio de 2026.
-- Resultado: Borra físicamente los registros viejos que quedaron en estado 'Rechazado'.
DELETE FROM Pago
WHERE estado = 'Rechazado' AND fecha_pago < '2026-06-01 00:00:00' AND idPago > 0;

-- ====================================================================================================
-- CATEGORÍA 7: VISTAS Y ESTRUCTURA - DDL (CREATE VIEW, SELECT DE VISTAS, ALTER, DROP, TRUNCATE)
-- ====================================================================================================

-- Consulta 7.1: Crea una vista con el detalle completo de las reservas confirmadas.
-- Resultado: Guarda la vista vw_ReservasConfirmadas con fecha, horario, cliente, empresa y recurso.
CREATE OR REPLACE VIEW vw_ReservasConfirmadas AS
SELECT
    Reserva.idReserva,
    Reserva.fecha_reserva,
    Reserva.hora_inicio,
    Reserva.hora_fin,
    CONCAT(Cliente.nombres, ' ', Cliente.apellidos) AS cliente,
    Empresa.nombre_comercial AS empresa,
    Recurso.identificador AS recurso
FROM Reserva
INNER JOIN Cliente ON Reserva.idCliente = Cliente.idCliente
INNER JOIN Recurso ON Reserva.idRecurso = Recurso.idRecurso
INNER JOIN Empresa ON Recurso.idEmpresa = Empresa.idEmpresa
WHERE Reserva.estado = 'Confirmada';

-- Consulta 7.2: Consulta los datos almacenados en la vista de reservas confirmadas.
-- Resultado: Muestra las citas confirmadas directamente desde la vista sin repetir los JOIN.
SELECT *
FROM vw_ReservasConfirmadas
ORDER BY fecha_reserva ASC;

-- Consulta 7.3: Crea una vista que resume los ingresos aprobados y reservas pagadas por empresa.
-- Resultado: Guarda la vista vw_IngresosPorEmpresa con el total recaudado de cada negocio.
CREATE OR REPLACE VIEW vw_IngresosPorEmpresa AS
SELECT
    Empresa.idEmpresa,
    Empresa.nombre_comercial,
    Empresa.sector,
    COUNT(Pago.idPago) AS pagos_aprobados,
    SUM(Pago.monto) AS total_recaudado
FROM Empresa
INNER JOIN Recurso ON Empresa.idEmpresa = Recurso.idEmpresa
INNER JOIN Reserva ON Recurso.idRecurso = Reserva.idRecurso
INNER JOIN Pago ON Reserva.idReserva = Pago.idReserva
WHERE Pago.estado = 'Aprobado'
GROUP BY Empresa.idEmpresa, Empresa.nombre_comercial, Empresa.sector;

-- Consulta 7.4: Consulta la vista de ingresos filtrando empresas con recaudo mayor a $100.000.
-- Resultado: Reporte rápido de los negocios con mayores ingresos aprobados.
SELECT nombre_comercial, sector, total_recaudado
FROM vw_IngresosPorEmpresa
WHERE total_recaudado > 100000.00
ORDER BY total_recaudado DESC;

-- Consulta 7.5: Crea una vista con la calificación promedio y total de reseñas por empresa.
-- Resultado: Guarda la vista vw_CalificacionEmpresas para mostrar reputación en la web.
CREATE OR REPLACE VIEW vw_CalificacionEmpresas AS
SELECT
    Empresa.idEmpresa,
    Empresa.nombre_comercial,
    Empresa.sector,
    COUNT(Calificacion.idCalificacion) AS cantidad_resenas,
    ROUND(AVG(Calificacion.estrellas), 2) AS promedio_estrellas
FROM Empresa
INNER JOIN Recurso ON Empresa.idEmpresa = Recurso.idEmpresa
INNER JOIN Reserva ON Recurso.idRecurso = Reserva.idRecurso
INNER JOIN Calificacion ON Reserva.idReserva = Calificacion.idReserva
GROUP BY Empresa.idEmpresa, Empresa.nombre_comercial, Empresa.sector;

-- Consulta 7.6: Consulta la vista de calificaciones ordenada de mejor a peor puntaje.
-- Resultado: Lista de empresas con su promedio de estrellas lista para mostrar al cliente.
SELECT *
FROM vw_CalificacionEmpresas
ORDER BY promedio_estrellas DESC;

-- Consulta 7.7: Agrega una nueva columna opcional 'sitio_web' a la tabla Empresa.
-- Resultado: Modifica la estructura de Empresa añadiendo el campo VARCHAR(150).
ALTER TABLE Empresa
ADD COLUMN sitio_web VARCHAR(150) NULL;

-- Consulta 7.8: Amplía la longitud del campo 'direccion' en la tabla Empresa a 200 caracteres.
-- Resultado: Actualiza el tamaño de la columna direccion sin perder los datos guardados.
ALTER TABLE Empresa
MODIFY COLUMN direccion VARCHAR(200) NOT NULL;

-- Consulta 7.9: Ejemplo de vaciado completo de una tabla reiniciando su AUTO_INCREMENT (comentado por seguridad).
-- Resultado: Si se ejecuta, elimina todos los registros de Calificacion y reinicia el ID en 1.
-- TRUNCATE TABLE Calificacion;

-- Consulta 7.10: Elimina una vista si ya no se necesita en la base de datos.
-- Resultado: Borra la definición de la vista de prueba del esquema (se deja comentada para conservar las vistas).
-- DROP VIEW IF EXISTS vw_CalificacionEmpresas;

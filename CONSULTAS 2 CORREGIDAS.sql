-- ==================================================================================================== 
-- PROYECTO SOFTLINK - CONSULTAS SQL DOCUMENTADAS (PUNTO 2)
-- Base de datos: db_agendamiento_citas
-- ====================================================================================================

USE db_agendamiento_citas;


-- ====================================================================================================
-- CATEGORIA 1: CONSULTAS BASICAS (SELECT Y DISTINCT)
-- ====================================================================================================

-- Consulta 1.1: Lista el nombre, apellido y telefono de los clientes registrados.
-- Uso: Permite ver el directorio basico de contacto sin exponer cedulas ni datos de acceso.
SELECT nombres, apellidos, telefono
FROM Cliente;

-- Consulta 1.2: Muestra los sectores comerciales disponibles sin repetir valores.
-- Uso: Sirve para llenar el filtro de categorias de negocio en la pagina principal.
SELECT DISTINCT sector
FROM Empresa;

-- Consulta 1.3: Consulta el correo, rol y estado actual de cada cuenta de usuario.
-- Uso: Permite al administrador revisar que cuentas estan activas, bloqueadas o inactivas.
SELECT email, rol, estado
FROM Usuario;

-- Consulta 1.4: Muestra el nombre y la capacidad de cada recurso fisico.
-- Uso: Lista las mesas, puestos de barberia y consultorios con su cupo maximo.
SELECT identificador, capacidad, tipo_recurso
FROM Recurso;

-- Consulta 1.5: Consulta la fecha, horario y estado de todas las reservas.
-- Uso: Muestra el historial general de citas registradas en el sistema.
SELECT fecha_reserva, hora_inicio, hora_fin, estado
FROM Reserva;

-- Consulta 1.6: Muestra los distintos estados de pago que existen en la base de datos.
-- Uso: Permite verificar los estados registrados (Aprobado, Pendiente, Rechazado).
SELECT DISTINCT estado
FROM Pago;

-- Consulta 1.7: Lista las especialidades de los empleados sin duplicados.
-- Uso: Muestra los servicios especificos que ofrecen los trabajadores registrados.
SELECT DISTINCT especialidad
FROM Empleado;

-- Consulta 1.8: Consulta las ubicaciones configuradas para las mesas.
-- Uso: Muestra las zonas disponibles dentro de los restaurantes (terraza, salon, etc.).
SELECT ubicacion, comensales
FROM mesaDetalle;

-- Consulta 1.9: Muestra el equipamiento registrado en cada consultorio.
-- Uso: Permite revisar los equipos disponibles y si se admiten mascotas.
SELECT equipamiento, mascotas_admitidas
FROM consultorioDetalle;

-- Consulta 1.10: Lista los motivos y fechas de las sanciones registradas.
-- Uso: Sirve para llevar control de las faltas reportadas a los negocios.
SELECT motivo, fecha_sancion
FROM Sancion;


-- ====================================================================================================
-- CATEGORIA 2: FILTROS Y ORDENAMIENTO (WHERE, IN, LIKE, BETWEEN, ORDER BY)
-- ====================================================================================================

-- Consulta 2.1: Busca las reservas confirmadas de un cliente especifico (idCliente = 1).
-- Uso: Muestra al cliente sus proximas citas ya confirmadas.
SELECT idReserva, fecha_reserva, hora_inicio, hora_fin, estado
FROM Reserva
WHERE estado = 'Confirmada' AND idCliente = 1;

-- Consulta 2.2: Filtra los pagos realizados durante el mes de junio de 2026.
-- Uso: Sirve para sacar el reporte mensual de cobros entre dos fechas.
SELECT idPago, monto, estado, fecha_pago
FROM Pago
WHERE fecha_pago BETWEEN '2026-06-01 00:00:00' AND '2026-06-30 23:59:59';

-- Consulta 2.3: Filtra las empresas que pertenecen al sector Restaurante o Barberia.
-- Uso: Busca negocios que coincidan con cualquiera de los dos sectores indicados en IN.
SELECT idEmpresa, nombre_comercial, sector, direccion
FROM Empresa
WHERE sector IN ('Restaurante', 'Barberia');

-- Consulta 2.4: Busca usuarios cuyo correo termine en 'mail.com'.
-- Uso: Filtra cuentas por dominio usando el operador LIKE.
SELECT idUsuario, email, rol
FROM Usuario
WHERE email LIKE '%mail.com';

-- Consulta 2.5: Ordena los pagos desde el monto mas alto al mas bajo (DESC) y luego por fecha (ASC).
-- Uso: Prioriza las transacciones de mayor valor en el listado financiero.
SELECT idPago, monto, estado, fecha_pago
FROM Pago
ORDER BY monto DESC, fecha_pago ASC;

-- Consulta 2.6: Filtra las reservas de un dia especifico ordenadas por hora de inicio.
-- Uso: Muestra la agenda diaria de citas en orden cronologico de la manana a la noche.
SELECT idReserva, fecha_reserva, hora_inicio, hora_fin, estado
FROM Reserva
WHERE fecha_reserva = '2026-06-01'
ORDER BY hora_inicio ASC;

-- Consulta 2.7: Muestra los pagos aprobados cuyo monto esta entre $50.000 y $120.000.
-- Uso: Filtra transacciones dentro de un rango de precios puntual.
SELECT idPago, monto, fecha_pago, idReserva
FROM Pago
WHERE estado = 'Aprobado' AND monto BETWEEN 50000.00 AND 120000.00
ORDER BY monto DESC;

-- Consulta 2.8: Lista las reservas activas descartando las canceladas.
-- Uso: Muestra unicamente las citas Pendientes, Confirmadas o Completadas.
SELECT idReserva, fecha_reserva, estado
FROM Reserva
WHERE estado <> 'Cancelada'
ORDER BY fecha_reserva ASC;

-- Consulta 2.9: Ordena los empleados alfabeticamente por nombre de la A a la Z.
-- Uso: Genera el directorio ordenado del personal con su especialidad.
SELECT nombres, especialidad, email
FROM Empleado
ORDER BY nombres ASC;

-- Consulta 2.10: Busca recursos fisicos activos con capacidad para 4 o mas personas.
-- Uso: Permite encontrar mesas o espacios amplios para grupos.
SELECT identificador, capacidad, tipo_recurso
FROM Recurso
WHERE estado = 1 AND capacidad >= 4
ORDER BY capacidad DESC;


-- ====================================================================================================
-- CATEGORIA 3: UNIONES ENTRE TABLAS (INNER JOIN Y LEFT JOIN)
-- ====================================================================================================

-- Consulta 3.1: Muestra cada reserva con el nombre del cliente y el recurso asignado.
-- Uso: Une tres tablas para mostrar el detalle completo de la cita en pantalla.
SELECT
    Reserva.idReserva,
    Reserva.fecha_reserva,
    Reserva.hora_inicio,
    Cliente.nombres AS nombre_cliente,
    Recurso.identificador AS recurso_asignado
FROM Reserva
INNER JOIN Cliente ON Reserva.idCliente = Cliente.idCliente
INNER JOIN Recurso ON Reserva.idRecurso = Recurso.idRecurso;

-- Consulta 3.2: Relaciona cada empresa con el nombre y telefono de su empresario dueno.
-- Uso: Permite contactar al responsable de cada negocio registrado.
SELECT
    Empresa.nombre_comercial,
    Empresa.sector,
    Empresario.nombres AS nombre_empresario,
    Empresario.telefono
FROM Empresa
INNER JOIN Empresario ON Empresa.idEmpresario = Empresario.idEmpresario;

-- Consulta 3.3: Lista todas las empresas y sus empleados asignados (incluye empresas sin empleados).
-- Uso: LEFT JOIN mantiene todas las empresas asi todavia no tengan trabajadores vinculados.
SELECT
    Empresa.nombre_comercial,
    Empleado.nombres AS nombre_empleado,
    Empleado.especialidad
FROM Empresa
LEFT JOIN Empleado ON Empresa.idEmpresa = Empleado.idEmpresa;

-- Consulta 3.4: Lista todos los recursos y muestra su ubicacion si son de tipo Mesa.
-- Uso: Une Recurso con mesaDetalle; si el recurso no es mesa, muestra NULL en ubicacion.
SELECT
    Recurso.idRecurso,
    Recurso.identificador,
    Recurso.tipo_recurso,
    mesaDetalle.ubicacion,
    mesaDetalle.comensales
FROM Recurso
LEFT JOIN mesaDetalle ON Recurso.idRecurso = mesaDetalle.idRecurso;

-- Consulta 3.5: Muestra todos los recursos fisicos junto con el nombre de la empresa duena.
-- Uso: Relaciona cada mesa, puesto o consultorio con el establecimiento al que pertenece.
SELECT
    Recurso.identificador AS recurso,
    Recurso.tipo_recurso,
    Empresa.nombre_comercial AS empresa
FROM Recurso
INNER JOIN Empresa ON Recurso.idEmpresa = Empresa.idEmpresa;

-- Consulta 3.6: Muestra las sanciones registradas junto con la empresa sancionada y el administrador.
-- Uso: Permite auditar que administrador aplico cada sancion y a que negocio.
SELECT
    Empresa.nombre_comercial AS empresa,
    Sancion.motivo,
    Sancion.fecha_sancion,
    Administrador.nombre_usuario AS moderador
FROM Sancion
INNER JOIN Empresa ON Sancion.idEmpresa = Empresa.idEmpresa
INNER JOIN Administrador ON Sancion.idAdministrador = Administrador.idAdministrador;

-- Consulta 3.7: Une reserva, cliente y pago para ver el estado financiero de cada cita.
-- Uso: Muestra cuanto pago cada cliente y si su pago fue aprobado o sigue pendiente.
SELECT
    Reserva.idReserva,
    Cliente.nombres AS cliente,
    Pago.monto,
    Pago.estado AS estado_pago
FROM Reserva
INNER JOIN Cliente ON Reserva.idCliente = Cliente.idCliente
INNER JOIN Pago ON Reserva.idReserva = Pago.idReserva;

-- Consulta 3.8: Identifica los recursos fisicos que todavia no tienen ninguna reserva asociada.
-- Uso: Usa LEFT JOIN y IS NULL para detectar puestos o mesas sin uso.
SELECT
    Recurso.idRecurso,
    Recurso.identificador,
    Recurso.tipo_recurso,
    Empresa.nombre_comercial AS empresa
FROM Recurso
INNER JOIN Empresa ON Recurso.idEmpresa = Empresa.idEmpresa
LEFT JOIN Reserva ON Recurso.idRecurso = Reserva.idRecurso
WHERE Reserva.idReserva IS NULL;

-- Consulta 3.9: Lista los recursos y muestra su equipamiento si corresponden a un consultorio.
-- Uso: Relaciona Recurso con consultorioDetalle mediante LEFT JOIN.
SELECT
    Recurso.identificador,
    consultorioDetalle.equipamiento,
    consultorioDetalle.mascotas_admitidas
FROM Recurso
LEFT JOIN consultorioDetalle ON Recurso.idRecurso = consultorioDetalle.idRecurso;

-- Consulta 3.10: Muestra las reservas que ya recibieron calificacion por parte del cliente.
-- Uso: Une Reserva y Calificacion para ver las estrellas y comentarios dejados por los usuarios.
SELECT
    Reserva.idReserva,
    Reserva.fecha_reserva,
    Calificacion.estrellas,
    Calificacion.comentarios
FROM Reserva
INNER JOIN Calificacion ON Reserva.idReserva = Calificacion.idReserva;


-- ====================================================================================================
-- CATEGORIA 4: SUBCONSULTAS (IN, NOT IN Y COMPARACIONES CON AVG, MAX, MIN)
-- ====================================================================================================

-- Consulta 4.1: Busca los clientes que tienen al menos una reserva en estado 'Completada'.
-- Uso: Filtra los clientes usando IN sobre los IDs de reservas completadas.
SELECT nombres, apellidos, telefono
FROM Cliente
WHERE idCliente IN (
    SELECT idCliente
    FROM Reserva
    WHERE estado = 'Completada'
);

-- Consulta 4.2: Lista los clientes registrados que nunca han agendado una reserva.
-- Uso: Usa NOT IN para identificar usuarios inactivos y enviarles recordatorios.
SELECT nombres, apellidos, telefono
FROM Cliente
WHERE idCliente NOT IN (
    SELECT DISTINCT idCliente
    FROM Reserva
);

-- Consulta 4.3: Obtiene el pago con el valor mas alto registrado en la plataforma.
-- Uso: Compara el monto contra el valor maximo devuelto por MAX(monto).
SELECT idPago, monto, estado, fecha_pago
FROM Pago
WHERE monto = (
    SELECT MAX(monto)
    FROM Pago
);

-- Consulta 4.4: Obtiene los pagos aprobados con el valor mas bajo registrado.
-- Uso: Compara el monto contra el valor minimo devuelto por MIN(monto).
SELECT idPago, monto, estado, fecha_pago
FROM Pago
WHERE estado = 'Aprobado'
  AND monto = (
      SELECT MIN(monto)
      FROM Pago
      WHERE estado = 'Aprobado'
  );

-- Consulta 4.5: Muestra las empresas que ya tienen al menos un recurso fisico creado.
-- Uso: Filtra las empresas activas cuyos IDs aparecen en la tabla Recurso.
SELECT nombre_comercial, sector, direccion
FROM Empresa
WHERE idEmpresa IN (
    SELECT DISTINCT idEmpresa
    FROM Recurso
);

-- Consulta 4.6: Muestra los pagos cuyo valor es mayor al promedio general de todos los pagos.
-- Uso: Compara cada transaccion contra AVG(monto) para detectar compras por encima del promedio.
SELECT idPago, monto, estado, fecha_pago
FROM Pago
WHERE monto > (
    SELECT AVG(monto)
    FROM Pago
);

-- Consulta 4.7: Lista los clientes que tienen pagos en estado 'Pendiente'.
-- Uso: Cruza Cliente, Reserva y Pago mediante una subconsulta con IN.
SELECT nombres, apellidos, telefono
FROM Cliente
WHERE idCliente IN (
    SELECT Reserva.idCliente
    FROM Reserva
    INNER JOIN Pago ON Reserva.idReserva = Pago.idReserva
    WHERE Pago.estado = 'Pendiente'
);

-- Consulta 4.8: Lista las empresas que recibieron calificaciones de 5 estrellas.
-- Uso: Identifica los negocios mejor valorados usando IN sobre las resenas.
SELECT idEmpresa, nombre_comercial, sector
FROM Empresa
WHERE idEmpresa IN (
    SELECT Recurso.idEmpresa
    FROM Recurso
    INNER JOIN Reserva ON Recurso.idRecurso = Reserva.idRecurso
    INNER JOIN Calificacion ON Reserva.idReserva = Calificacion.idReserva
    WHERE Calificacion.estrellas = 5
);

-- Consulta 4.9: Muestra los empleados que trabajan en empresas del sector 'Barberia'.
-- Uso: Filtra el personal perteneciente a barberias usando IN.
SELECT nombres, especialidad, email
FROM Empleado
WHERE idEmpresa IN (
    SELECT idEmpresa
    FROM Empresa
    WHERE sector = 'Barberia'
);

-- Consulta 4.10: Lista los empleados que pertenecen a empresas que se encuentran activas (estado = 1).
-- Uso: Asegura que solo se muestren trabajadores de negocios habilitados.
SELECT nombres, especialidad
FROM Empleado
WHERE idEmpresa IN (
    SELECT idEmpresa
    FROM Empresa
    WHERE estado = 1
);


-- ====================================================================================================
-- CATEGORIA 5: AGRUPACION Y FUNCIONES DE AGREGACION (GROUP BY, COUNT, SUM, AVG, MAX, MIN)
-- ====================================================================================================

-- Consulta 5.1: Cuenta cuantas reservas hay registradas segun su estado.
-- Uso: Muestra el total de citas Pendientes, Confirmadas, Completadas y Canceladas.
SELECT estado, COUNT(*) AS total_reservas
FROM Reserva
GROUP BY estado;

-- Consulta 5.2: Calcula el total de pagos aprobados, suma recaudada, promedio, maximo y minimo.
-- Uso: Resume los indicadores financieros principales de los pagos aprobados.
SELECT
    COUNT(*) AS total_pagos_aprobados,
    SUM(monto) AS ingreso_total,
    AVG(monto) AS pago_promedio,
    MAX(monto) AS pago_mas_alto,
    MIN(monto) AS pago_mas_bajo
FROM Pago
WHERE estado = 'Aprobado';

-- Consulta 5.3: Cuenta cuantas reservas ha realizado cada cliente ordenadas de mayor a menor.
-- Uso: Permite identificar los clientes mas frecuentes de la plataforma.
SELECT idCliente, COUNT(*) AS cantidad_reservas
FROM Reserva
GROUP BY idCliente
ORDER BY cantidad_reservas DESC;

-- Consulta 5.4: Calcula el promedio de comensales por ubicacion en las mesas registradas.
-- Uso: Muestra la capacidad promedio de cada zona de los restaurantes.
SELECT ubicacion, AVG(comensales) AS promedio_comensales
FROM mesaDetalle
GROUP BY ubicacion;

-- Consulta 5.5: Cuenta cuantos recursos fisicos hay registrados por cada tipo.
-- Uso: Indica cuantas Mesas, Consultorios y Barberos existen en total.
SELECT tipo_recurso, COUNT(*) AS total_recursos
FROM Recurso
GROUP BY tipo_recurso;

-- Consulta 5.6: Suma el dinero total de las transacciones segun el estado del pago.
-- Uso: Separa el monto acumulado entre pagos Aprobados, Pendientes y Rechazados.
SELECT estado, SUM(monto) AS suma_total_monto
FROM Pago
GROUP BY estado;

-- Consulta 5.7: Calcula el monto minimo, maximo y promedio de pago por cada estado.
-- Uso: Permite comparar el comportamiento de los valores segun el estado de cobro.
SELECT
    estado,
    MIN(monto) AS monto_minimo,
    MAX(monto) AS monto_maximo,
    AVG(monto) AS monto_promedio
FROM Pago
GROUP BY estado;

-- Consulta 5.8: Cuenta cuantos empleados tiene registrados cada empresa.
-- Uso: Muestra el tamano del equipo de trabajo por negocio.
SELECT idEmpresa, COUNT(*) AS total_empleados
FROM Empleado
GROUP BY idEmpresa
ORDER BY total_empleados DESC;

-- Consulta 5.9: Calcula el promedio de estrellas obtenido por cada empresa en sus resenas.
-- Uso: Genera el ranking de empresas desde la mejor calificacion hasta la mas baja.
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

-- Consulta 5.10: Cuenta cuantas sanciones ha registrado cada administrador.
-- Uso: Muestra la actividad de moderacion de cada cuenta administrativa.
SELECT idAdministrador, COUNT(*) AS total_sanciones_emitidas
FROM Sancion
GROUP BY idAdministrador;


-- ====================================================================================================
-- CATEGORIA 6: MANIPULACION DE DATOS - DML (INSERT, UPDATE, DELETE)
-- ====================================================================================================

-- Consulta 6.1: Crea una cuenta de usuario con hash bcrypt y registra su perfil en Cliente.
-- Uso: Inserta el usuario con contrasena encriptada (sin texto plano ni SHA2) y enlaza su ID.
INSERT INTO Usuario (email, contrasena, rol, estado)
VALUES ('andres.sanchez.nuevo@mail.com', '$2b$12$zjvOtZvxMS1/1sYMnEvOhODpv8XvsqCncVf9QGMQUtrF5GnTctd.W', 'Cliente', 'Activo');

INSERT INTO Cliente (cedula, nombres, apellidos, telefono, fecha_consentimiento_datos, idUsuario)
VALUES ('1001999', 'Andres', 'Sanchez', '3101112233', CURRENT_TIMESTAMP(), LAST_INSERT_ID());

-- Consulta 6.2: Registra una nueva empresa en el sector de Barberia.
-- Uso: Crea un establecimiento activo asociado a un empresario existente.
INSERT INTO Empresa (nombre_comercial, sector, direccion, estado, idEmpresario)
VALUES ('Barberia Estilo Urbano', 'Barberia', 'Calle 100 # 15-20', 1, 1);

-- Consulta 6.3: Agrega un nuevo recurso de tipo Barbero para una empresa.
-- Uso: Crea un nuevo puesto de atencion disponible para agendar citas.
INSERT INTO Recurso (identificador, capacidad, tipo_recurso, estado, idEmpresa)
VALUES ('Puesto Barba 5', 1, 'Barbero', 1, 1);

-- Consulta 6.4: Registra un nuevo empleado en una empresa existente.
-- Uso: Agrega un trabajador con su cedula, especialidad y correo unico.
INSERT INTO Empleado (nombres, cedula, especialidad, email, estado, idEmpresa)
VALUES ('Mateo Barbero', '901999', 'Fade & Barber', 'mateo.barbero@barberia.com', 1, 1);

-- Consulta 6.5: Agenda una nueva reserva en estado Pendiente.
-- Uso: Crea una cita conectando cliente, recurso y empleado en un horario valido.
INSERT INTO Reserva (fecha_reserva, hora_inicio, hora_fin, check_in, estado, idCliente, idRecurso, idEmpleado)
VALUES ('2026-08-15', '10:00:00', '11:00:00', 0, 'Pendiente', 1, 1, 1);

-- Consulta 6.6: Registra un pago pendiente asociado a la reserva recien creada.
-- Uso: Guarda el cobro inicial vinculado al ID de la ultima reserva insertada.
INSERT INTO Pago (monto, estado, fecha_pago, metodo_pago, idReserva)
VALUES (35000.00, 'Pendiente', CURRENT_TIMESTAMP(), 'Transferencia', LAST_INSERT_ID());

-- Consulta 6.7: Actualiza el telefono de un cliente buscandolo por su numero de cedula.
-- Uso: Modifica unicamente el telefono del cliente indicado en el WHERE.
UPDATE Cliente
SET telefono = '3209998877'
WHERE cedula = '1001001';

-- Consulta 6.8: Cambia el estado de una empresa a inactivo (0) aplicando baja logica.
-- Uso: Desactiva el negocio sin borrar su historial de reservas ni pagos.
UPDATE Empresa
SET estado = 0
WHERE idEmpresa = 5;

-- Consulta 6.9: Confirma una reserva y marca la asistencia del cliente (check_in = 1).
-- Uso: Actualiza el estado de la cita con ID 10 a Confirmada.
UPDATE Reserva
SET estado = 'Confirmada', check_in = 1
WHERE idReserva = 10;

-- Consulta 6.10: Elimina pagos rechazados antiguos anteriores al 1 de junio de 2026.
-- Uso: Depura transacciones rechazadas viejas usando una condicion segura en WHERE.
DELETE FROM Pago
WHERE estado = 'Rechazado' AND fecha_pago < '2026-06-01 00:00:00' AND idPago > 0;


-- ====================================================================================================
-- CATEGORIA 7: VISTAS Y ESTRUCTURA - DDL (CREATE VIEW, SELECT DE VISTAS, ALTER, DROP, TRUNCATE)
-- ====================================================================================================

-- Consulta 7.1: Crea una vista con el detalle completo de las reservas confirmadas.
-- Uso: Guarda la consulta bajo el nombre vw_ReservasConfirmadas para consultarla facil.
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
-- Uso: Muestra las citas confirmadas ordenadas por fecha sin repetir los JOIN.
SELECT *
FROM vw_ReservasConfirmadas
ORDER BY fecha_reserva ASC;

-- Consulta 7.3: Crea una vista que resume los ingresos aprobados por empresa.
-- Uso: Calcula el total recaudado y cantidad de pagos aprobados de cada negocio.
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

-- Consulta 7.4: Consulta la vista de ingresos ordenada de mayor a menor recaudo.
-- Uso: Muestra el ranking de ingresos por establecimiento.
SELECT nombre_comercial, sector, total_recaudado
FROM vw_IngresosPorEmpresa
ORDER BY total_recaudado DESC;

-- Consulta 7.5: Crea una vista con la calificacion promedio y total de resenas por empresa.
-- Uso: Guarda el calculo de estrellas promedio para mostrarlo en la plataforma.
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
-- Uso: Lista las empresas segun su promedio de estrellas.
SELECT *
FROM vw_CalificacionEmpresas
ORDER BY promedio_estrellas DESC;

-- Consulta 7.7: Agrega una nueva columna opcional 'sitio_web' a la tabla Empresa.
-- Uso: Ejemplo de ALTER TABLE ADD COLUMN para ampliar datos del negocio.
ALTER TABLE Empresa
ADD COLUMN sitio_web VARCHAR(150) NULL;

-- Consulta 7.8: Amplia la longitud del campo 'direccion' en la tabla Empresa a 200 caracteres.
-- Uso: Ejemplo de ALTER TABLE MODIFY COLUMN sin perder datos existentes.
ALTER TABLE Empresa
MODIFY COLUMN direccion VARCHAR(200) NOT NULL;

-- Consulta 7.9: Ejemplo de vaciado de una tabla reiniciando su contador (comentado por seguridad).
-- Uso: Muestra la sintaxis de TRUNCATE TABLE sin borrar los datos de prueba.
-- TRUNCATE TABLE Calificacion;

-- Consulta 7.10: Ejemplo de eliminacion de una vista de prueba (comentado por seguridad).
-- Uso: Muestra la sintaxis de DROP VIEW IF EXISTS conservando las vistas creadas.
-- DROP VIEW IF EXISTS vw_CalificacionEmpresas;

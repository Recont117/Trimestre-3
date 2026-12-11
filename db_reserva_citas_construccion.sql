-- ====================================================================================================
-- DB AGENDAMIENTO DE CITAS - ESTRUCTURA (PUNTO 1) - VERSIÓN MEJORADA CON CONTROLES ISO/IEC 27001:2013
-- ====================================================================================================
/*
  * REGISTRO DE CAMBIOS FRENTE A LA VERSIÓN ANTERIOR (control del Anexo A relacionado):
  *  1. Usuario: estado de cuenta, intentos fallidos, bloqueo, último acceso, cambio de contraseña, MFA
  *     (A.9.2.1, A.9.2.6, A.9.4.2).
  *  2. Nuevas tablas AuditoriaEvento (inmutable) y TokenRecuperacion (A.12.4.1-A.12.4.3, A.9.2.4).
  *  3. ON DELETE CASCADE desde Usuario cambiado a RESTRICT: la baja es lógica (estado = 'Inactivo')
     para conservar el historial (A.18.1.3, A.9.2.6).
  *  4. Restricciones CHECK: horas de reserva, estrellas 1-5 y monto >= 0 (A.14.1.3).
  *  5. Triggers: sin traslape de reservas, recurso y empleado de la misma empresa, y calificación solo
     sobre reservas completadas (A.14.1.3, A.14.2.5).
  *  6. Empleado.email único; Pago con método y referencia de pasarela (A.14.1.3, A.14.1.2).
  *  7. Campos de consentimiento de datos personales (A.18.1.4).
  *  8. Usuarios de base de datos con privilegios mínimos, bloqueados hasta definir su clave
     (A.9.1.1, A.9.2.3, A.9.4.4).
  *
  * NO resuelto en SQL (requiere la aplicación o la infraestructura): hash de contraseñas con bcrypt/Argon2id
  * en el backend, cifrado de cédula/teléfono, TLS, respaldos, MFA real y bloqueo por intentos.
*/

-- ----------------------------------------------------------------------------------------------------
-- 1. CREACIÓN Y CONFIGURACIÓN INICIAL DE LA BASE DE DATOS
-- ----------------------------------------------------------------------------------------------------
/*
  * Descripción: Crea el esquema central de la base de datos configurando el juego de caracteres a utf8mb4.
  * Justificación: Permite el soporte completo de caracteres latinos, tildes y emojis, garantizando la 
    compatibilidad con los datos requeridos por el estándar internacional y las normativas del SENA.
*/
CREATE DATABASE IF NOT EXISTS db_agendamiento_citas CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_agendamiento_citas;

-- Desactivar temporalmente la verificación de llaves foráneas para permitir un truncado o reinicio limpio
SET FOREIGN_KEY_CHECKS = 0;


-- ----------------------------------------------------------------------------------------------------
-- 2. CREACIÓN DE TABLAS (DDL) Y DOCUMENTACIÓN DE SU ESTRUCTURA
-- ----------------------------------------------------------------------------------------------------

/*
  * Tabla Maestra: Usuario
  * Función: Centraliza las credenciales de acceso, autenticación y control de roles de todos los actores.
  * Por qué se usó: Evita la redundancia de datos de inicio de sesión y unifica la política de seguridad.
  * Cumplimiento ISO/IEC 27001: El campo 'contrasena' almacena hashes criptográficos (bcrypt o Argon2id,
    calculados por el backend; caben en 255 caracteres) y nunca texto plano.
  * Controles de cuenta (A.9.2.1, A.9.2.6, A.9.4.2): estado, intentos_fallidos, bloqueado_hasta,
    ultimo_acceso, fecha_cambio_contrasena y mfa_habilitado. La baja es lógica (estado = 'Inactivo').
*/
CREATE TABLE Usuario (
    idUsuario INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL,
    rol ENUM('Administrador', 'Empresario', 'Cliente') NOT NULL,
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('Activo', 'Bloqueado', 'Inactivo') NOT NULL DEFAULT 'Activo',
    intentos_fallidos TINYINT UNSIGNED NOT NULL DEFAULT 0,
    bloqueado_hasta DATETIME NULL,
    ultimo_acceso DATETIME NULL,
    fecha_cambio_contrasena DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
    mfa_habilitado TINYINT(1) NOT NULL DEFAULT 0
);

/*
  * Tabla: TokenRecuperacion
  * Función: Soporta la recuperación de contraseña con tokens de un solo uso y vencimiento.
  * Cumplimiento ISO/IEC 27001 (A.9.2.4): se guarda el HASH del token (SHA-256 en hexadecimal), nunca
    el token enviado al usuario.
*/
CREATE TABLE TokenRecuperacion (
    idToken INT AUTO_INCREMENT PRIMARY KEY,
    idUsuario INT NOT NULL,
    token_hash CHAR(64) NOT NULL UNIQUE,
    expira_en DATETIME NOT NULL,
    usado TINYINT(1) NOT NULL DEFAULT 0,
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_token_usuario FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario) ON DELETE CASCADE
);

/*
  * Tabla: AuditoriaEvento
  * Función: Registra quién hizo qué, cuándo y desde dónde (inicios de sesión, cambios de rol, reservas,
    acciones de administradores).
  * Cumplimiento ISO/IEC 27001 (A.12.4.1, A.12.4.2, A.12.4.3): sin llave foránea para que el registro
    sobreviva a la baja de usuarios; los triggers de la sección 3 impiden modificar o borrar eventos.
*/
CREATE TABLE AuditoriaEvento (
    idEvento BIGINT AUTO_INCREMENT PRIMARY KEY,
    fecha_evento DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP (3),
    idUsuario INT NULL,
    accion VARCHAR(50) NOT NULL,
    entidad VARCHAR(50) NULL,
    idEntidad INT NULL,
    resultado ENUM('Exito', 'Fallo') NOT NULL,
    ip_origen VARCHAR(45) NULL,
    detalle VARCHAR(255) NULL,
    INDEX idx_aud_fecha (fecha_evento),
    INDEX idx_aud_usuario (idUsuario , fecha_evento)
);

/*
  * Tabla: Administrador
  * Función: Almacena la información específica de los usuarios con privilegios de gestión global.
  * Por qué se usó: Relación 1 a 1 estricta mediante llave foránea única con la tabla Usuario.
*/
CREATE TABLE Administrador (
    idAdministrador INT AUTO_INCREMENT PRIMARY KEY,
    nombre_usuario VARCHAR(50) NOT NULL,
    idUsuario INT NOT NULL UNIQUE,
    CONSTRAINT fk_admin_usuario FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario) ON DELETE RESTRICT
);

/*
  * Tabla: Empresario
  * Función: Registra los datos personales y de contacto de los propietarios de los establecimientos.
  * Por qué se usó: Vincula legalmente al responsable de uno o varios negocios con el sistema.
  * Privacidad (A.18.1.4): fecha_consentimiento_datos registra cuándo aceptó el tratamiento de sus datos.
*/
CREATE TABLE Empresario (
    idEmpresario INT AUTO_INCREMENT PRIMARY KEY,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    nombres VARCHAR(50) NOT NULL,
    apellidos VARCHAR(50) NOT NULL,
    telefono VARCHAR(15) NOT NULL,
    fecha_consentimiento_datos DATETIME NULL,
    idUsuario INT NOT NULL UNIQUE,
    CONSTRAINT fk_empresario_usuario FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario) ON DELETE RESTRICT
);

/*
  * Tabla: Cliente
  * Función: Almacena los datos de los usuarios finales que consumen los servicios.
  * Por qué se usó: Separa la identidad del consumidor final para asociarle su historial de citas y pagos.
  * Privacidad (A.18.1.4): fecha_consentimiento_datos registra cuándo aceptó el tratamiento de sus datos.
*/
CREATE TABLE Cliente (
    idCliente INT AUTO_INCREMENT PRIMARY KEY,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    nombres VARCHAR(50) NOT NULL,
    apellidos VARCHAR(50) NOT NULL,
    telefono VARCHAR(15) NOT NULL,
    fecha_consentimiento_datos DATETIME NULL,
    idUsuario INT NOT NULL UNIQUE,
    CONSTRAINT fk_cliente_usuario FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario) ON DELETE RESTRICT
);

/*
  * Tabla: Empresa
  * Función: Representa los establecimientos comerciales registrados (restaurantes, barberías, consultorios).
  * Por qué se usó: Agrupa bajo una misma entidad comercial a los recursos físicos, empleados y reservas.
*/
CREATE TABLE Empresa (
    idEmpresa INT AUTO_INCREMENT PRIMARY KEY,
    nombre_comercial VARCHAR(100) NOT NULL,
    sector ENUM('Restaurante', 'Barberia', 'Consultorio') NOT NULL,
    direccion VARCHAR(150) NOT NULL,
    estado TINYINT(1) DEFAULT 1,
    idEmpresario INT NOT NULL,
    CONSTRAINT fk_empresa_empresario FOREIGN KEY (idEmpresario) REFERENCES Empresario(idEmpresario)
);

/*
  * Tabla: Empleado
  * Función: Registra al personal operativo que atiende las citas (chefs, barberos, profesionales).
  * Por qué se usó: Permite asignar opcionalmente una reserva a un recurso humano específico.
  * Integridad (A.14.1.3): el email es único.
*/
CREATE TABLE Empleado (
    idEmpleado INT AUTO_INCREMENT PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    especialidad VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    estado TINYINT(1) DEFAULT 1,
    idEmpresa INT NOT NULL,
    CONSTRAINT fk_empleado_empresa FOREIGN KEY (idEmpresa) REFERENCES Empresa(idEmpresa)
);

/*
  * Tabla: Sancion
  * Función: Registra las medidas disciplinarias aplicadas a los establecimientos por mala calidad o faltas.
  * Por qué se usó: Garantiza la gobernanza y cumplimiento de las políticas de la plataforma.
*/
CREATE TABLE Sancion (
    idSancion INT AUTO_INCREMENT PRIMARY KEY,
    motivo VARCHAR(200) NOT NULL,
    fecha_sancion DATE NOT NULL,
    idEmpresa INT NOT NULL,
    idAdministrador INT NOT NULL,
    CONSTRAINT fk_sancion_empresa FOREIGN KEY (idEmpresa) REFERENCES Empresa(idEmpresa),
    CONSTRAINT fk_sancion_admin FOREIGN KEY (idAdministrador) REFERENCES Administrador(idAdministrador)
);

/*
  * Tabla: Recurso (Tabla Padre de Herencia Lógica)
  * Función: Modela los elementos físicos reservables (mesas, puestos de barbería, consultorios).
  * Por qué se usó: Aplica un diseño relacional para entidades con atributos compartidos y específicos.
*/
CREATE TABLE Recurso (
    idRecurso INT AUTO_INCREMENT PRIMARY KEY,
    identificador VARCHAR(100) NOT NULL,
    capacidad INT NOT NULL DEFAULT 1,
    tipo_recurso ENUM('Mesa', 'Consultorio', 'Barbero') NOT NULL,
    estado TINYINT(1) DEFAULT 1,
    idEmpresa INT NOT NULL,
    CONSTRAINT fk_recurso_empresa FOREIGN KEY (idEmpresa) REFERENCES Empresa(idEmpresa)
);

/*
  * Tabla Hija: mesaDetalle
  * Función: Almacena atributos exclusivos de los recursos de tipo mesa.
  * Por qué se usó: Evita columnas nulas masivas en la tabla principal Recurso.
*/
CREATE TABLE mesaDetalle (
    idMesaDetalle INT AUTO_INCREMENT PRIMARY KEY,
    ubicacion VARCHAR(50) NOT NULL,
    comensales INT NOT NULL,
    idRecurso INT NOT NULL UNIQUE,
    CONSTRAINT fk_mesa_recurso FOREIGN KEY (idRecurso) REFERENCES Recurso(idRecurso) ON DELETE CASCADE
);

/*
  * Tabla Hija: consultorioDetalle
  * Función: Almacena atributos exclusivos de los consultorios médicos u odontológicos.
  * Por qué se usó: Mantiene la normalización registrando equipamiento y permisos de mascotas.
*/
CREATE TABLE consultorioDetalle (
    idConsultorioDetalle INT AUTO_INCREMENT PRIMARY KEY,
    equipamiento TEXT NOT NULL,
    mascotas_admitidas TINYINT(1) DEFAULT 0,
    idRecurso INT NOT NULL UNIQUE,
    CONSTRAINT fk_consultorio_recurso FOREIGN KEY (idRecurso) REFERENCES Recurso(idRecurso) ON DELETE CASCADE
);

/*
  * Tabla Hija: barberoDetalle
  * Función: Almacena atributos exclusivos de los puestos de barbería.
  * Por qué se usó: Detalla el número de puesto y equipamiento técnico específico.
*/
CREATE TABLE barberoDetalle (
    idBarberoDetalle INT AUTO_INCREMENT PRIMARY KEY,
    numero_puesto INT NOT NULL,
    equipamiento TEXT NOT NULL,
    idRecurso INT NOT NULL UNIQUE,
    CONSTRAINT fk_barbero_recurso FOREIGN KEY (idRecurso) REFERENCES Recurso(idRecurso) ON DELETE CASCADE
);

/*
  * Tabla Transaccional: Reserva
  * Función: Gestiona el agendamiento de citas entre clientes y recursos físicos.
  * Por qué se usó: Conecta temporalmente al cliente, al recurso físico y al empleado responsable.
  * Integridad (A.14.1.3): CHECK de horas, índice para la validación de traslapes y triggers de la
    sección 3 (sin traslape, recurso y empleado de la misma empresa).
*/
CREATE TABLE Reserva (
    idReserva INT AUTO_INCREMENT PRIMARY KEY,
    fecha_reserva DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    check_in TINYINT(1) DEFAULT 0,
    estado ENUM('Pendiente', 'Confirmada', 'Completada', 'Cancelada') DEFAULT 'Pendiente',
    idCliente INT NOT NULL,
    idRecurso INT NOT NULL,
    idEmpleado INT NULL,
    CONSTRAINT chk_reserva_horas CHECK (hora_fin > hora_inicio),
    CONSTRAINT fk_reserva_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente),
    CONSTRAINT fk_reserva_recurso FOREIGN KEY (idRecurso) REFERENCES Recurso(idRecurso),
    CONSTRAINT fk_reserva_empleado FOREIGN KEY (idEmpleado) REFERENCES Empleado(idEmpleado),
    INDEX idx_reserva_recurso_fecha (idRecurso, fecha_reserva)
);

/*
  * Tabla: Calificacion
  * Función: Almacena las reseñas y puntuaciones otorgadas por los clientes tras una reserva.
  * Por qué se usó: Relación 1 a 1 estricta con Reserva mediante constraint UNIQUE en idReserva.
  * Integridad (A.14.1.3): estrellas entre 1 y 5; solo se califica una reserva 'Completada' (trigger).
*/
CREATE TABLE Calificacion (
    idCalificacion INT AUTO_INCREMENT PRIMARY KEY,
    comentarios VARCHAR(255) NULL,
    estrellas TINYINT NOT NULL,
    idReserva INT NOT NULL UNIQUE,
    CONSTRAINT chk_estrellas CHECK (estrellas BETWEEN 1 AND 5),
    CONSTRAINT fk_calificacion_reserva FOREIGN KEY (idReserva) REFERENCES Reserva(idReserva)
);

/*
  * Tabla Financiera: Pago
  * Función: Registra la trazabilidad monetaria y pasarela de cobros asociada a una reserva.
  * Por qué se usó: Esencial para auditorías contables y control de transacciones económicas.
  * Seguridad (A.14.1.2, A.14.1.3): monto >= 0; metodo_pago y referencia_pasarela identifican la
    transacción. NUNCA se almacenan números de tarjeta ni códigos de seguridad.
*/
CREATE TABLE Pago (
    idPago INT AUTO_INCREMENT PRIMARY KEY,
    monto DECIMAL(10, 2) NOT NULL,
    estado ENUM('Pendiente', 'Aprobado', 'Rechazado') DEFAULT 'Pendiente',
    fecha_pago DATETIME DEFAULT CURRENT_TIMESTAMP,
    metodo_pago VARCHAR(30) NULL,
    referencia_pasarela VARCHAR(100) NULL UNIQUE,
    idReserva INT NOT NULL,
    CONSTRAINT chk_pago_monto CHECK (monto >= 0),
    CONSTRAINT fk_pago_reserva FOREIGN KEY (idReserva) REFERENCES Reserva(idReserva)
);

SET FOREIGN_KEY_CHECKS = 1;


-- ----------------------------------------------------------------------------------------------------
-- 3. PROCEDIMIENTO Y TRIGGERS DE INTEGRIDAD Y AUDITORÍA
-- (Si usa phpMyAdmin, ejecute este bloque con el delimitador configurado en $$)
-- ----------------------------------------------------------------------------------------------------
DELIMITER $$

/*
  * Procedimiento: sp_validar_reserva
  * Función: Centraliza las reglas de negocio de una reserva (A.14.1.3):
  *   a) el empleado asignado debe pertenecer a la misma empresa que el recurso;
  *   b) un recurso no puede tener dos reservas activas (Pendiente/Confirmada) traslapadas el mismo día.
  * Limitación: evita traslapes en inserciones secuenciales. Dos solicitudes simultáneas pueden pasar la
    validación a la vez; la aplicación debe además usar transacciones con SELECT ... FOR UPDATE sobre el
    recurso antes de insertar.
*/
CREATE PROCEDURE sp_validar_reserva(
    IN p_idReserva INT, IN p_idRecurso INT, IN p_idEmpleado INT,
    IN p_fecha DATE, IN p_inicio TIME, IN p_fin TIME, IN p_estado VARCHAR(20))
BEGIN
    DECLARE v_empresa_recurso INT;
    DECLARE v_empresa_empleado INT;

    IF p_idEmpleado IS NOT NULL THEN
        SELECT idEmpresa INTO v_empresa_recurso FROM Recurso WHERE idRecurso = p_idRecurso;
        SELECT idEmpresa INTO v_empresa_empleado FROM Empleado WHERE idEmpleado = p_idEmpleado;
        IF v_empresa_recurso <> v_empresa_empleado THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'El empleado y el recurso pertenecen a empresas distintas';
        END IF;
    END IF;

    IF p_estado IN ('Pendiente', 'Confirmada') THEN
        IF EXISTS (
            SELECT 1 FROM Reserva
            WHERE idRecurso = p_idRecurso
              AND fecha_reserva = p_fecha
              AND estado IN ('Pendiente', 'Confirmada')
              AND idReserva <> IFNULL(p_idReserva, 0)
              AND p_inicio < hora_fin
              AND p_fin > hora_inicio
        ) THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'El recurso ya está reservado en ese horario';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_reserva_bi BEFORE INSERT ON Reserva
FOR EACH ROW
BEGIN
    CALL sp_validar_reserva(NULL, NEW.idRecurso, NEW.idEmpleado, NEW.fecha_reserva,
                            NEW.hora_inicio, NEW.hora_fin, NEW.estado);
END$$

CREATE TRIGGER trg_reserva_bu BEFORE UPDATE ON Reserva
FOR EACH ROW
BEGIN
    CALL sp_validar_reserva(OLD.idReserva, NEW.idRecurso, NEW.idEmpleado, NEW.fecha_reserva,
                            NEW.hora_inicio, NEW.hora_fin, NEW.estado);
END$$

-- Solo se puede calificar una reserva completada (A.14.1.3)
CREATE TRIGGER trg_calificacion_bi BEFORE INSERT ON Calificacion
FOR EACH ROW
BEGIN
    IF (SELECT estado FROM Reserva WHERE idReserva = NEW.idReserva) <> 'Completada' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Solo se puede calificar una reserva completada';
    END IF;
END$$

CREATE TRIGGER trg_calificacion_bu BEFORE UPDATE ON Calificacion
FOR EACH ROW
BEGIN
    IF (SELECT estado FROM Reserva WHERE idReserva = NEW.idReserva) <> 'Completada' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Solo se puede calificar una reserva completada';
    END IF;
END$$

-- Registro de auditoría inmutable (A.12.4.2). Para depurar por retención, el DBA debe hacerlo con un
-- procedimiento controlado y documentado, no con la cuenta de la aplicación.
CREATE TRIGGER trg_auditoria_bu BEFORE UPDATE ON AuditoriaEvento
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AuditoriaEvento es inmutable: no se permite modificar';
END$$

CREATE TRIGGER trg_auditoria_bd BEFORE DELETE ON AuditoriaEvento
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AuditoriaEvento es inmutable: no se permite borrar';
END$$

DELIMITER ;


-- ----------------------------------------------------------------------------------------------------
-- 4. USUARIOS DE BASE DE DATOS CON PRIVILEGIOS MÍNIMOS (A.9.1.1, A.9.2.3, A.9.4.4)
-- ----------------------------------------------------------------------------------------------------
/*
  * Las cuentas se crean BLOQUEADAS y con una clave de marcador: no se pueden usar hasta que el
  * administrador defina una clave larga y única y las desbloquee:
  *     ALTER USER 'app_agendamiento'@'localhost' IDENTIFIED BY '<clave-larga-desde-gestor-de-secretos>';
  *     ALTER USER 'app_agendamiento'@'localhost' ACCOUNT UNLOCK;
  * Ninguna cuenta recibe DROP, TRUNCATE, ALTER, TRIGGER, CREATE ni GRANT. REQUIRE SSL exige conexión
  * cifrada (A.13.2.1); requiere que el servidor tenga TLS habilitado.
  * Cambie 'localhost' por el host real del servidor de aplicación si es distinto.
*/
CREATE USER IF NOT EXISTS 'app_agendamiento'@'localhost'
    IDENTIFIED BY 'CAMBIAR_ANTES_DE_DESBLOQUEAR' REQUIRE SSL ACCOUNT LOCK;
GRANT SELECT, INSERT, UPDATE ON db_agendamiento_citas.* TO 'app_agendamiento'@'localhost';

CREATE USER IF NOT EXISTS 'app_reportes'@'localhost'
    IDENTIFIED BY 'CAMBIAR_ANTES_DE_DESBLOQUEAR' REQUIRE SSL ACCOUNT LOCK;
GRANT SELECT ON db_agendamiento_citas.* TO 'app_reportes'@'localhost';


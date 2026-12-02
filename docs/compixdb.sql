-- --------------------------------------------------------
-- Host:                         compix-gael122-bd86.e.aivencloud.com
-- Versión del servidor:         8.4.11 - Source distribution
-- SO del servidor:              Linux
-- HeidiSQL Versión:             12.22.0.7382
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Volcando estructura de base de datos para compix_db
CREATE DATABASE IF NOT EXISTS `compix_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `compix_db`;

-- Volcando estructura para tabla compix_db.Asignaciones
CREATE TABLE IF NOT EXISTS `Asignaciones` (
  `id_asignacion` int NOT NULL AUTO_INCREMENT,
  `id_equipo` int NOT NULL,
  `id_empleado` int NOT NULL,
  `id_usuario_asigna` int NOT NULL,
  `fecha_asignacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_devolucion` datetime DEFAULT NULL,
  `observaciones_entrega` text COLLATE utf8mb4_unicode_ci,
  `observaciones_devolucion` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id_asignacion`),
  KEY `fk_asignacion_empleado` (`id_empleado`),
  KEY `fk_asignacion_usuario` (`id_usuario_asigna`),
  KEY `idx_asignacion_activa` (`id_equipo`,`fecha_devolucion`),
  CONSTRAINT `fk_asignacion_empleado` FOREIGN KEY (`id_empleado`) REFERENCES `Empleados` (`id_empleado`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_asignacion_equipo` FOREIGN KEY (`id_equipo`) REFERENCES `Equipos` (`id_equipo`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_asignacion_usuario` FOREIGN KEY (`id_usuario_asigna`) REFERENCES `Usuarios_Sistema` (`id_usuario`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla compix_db.Departamentos
CREATE TABLE IF NOT EXISTS `Departamentos` (
  `id_departamento` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ubicacion_fisica` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_departamento`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla compix_db.Empleados
CREATE TABLE IF NOT EXISTS `Empleados` (
  `id_empleado` int NOT NULL AUTO_INCREMENT,
  `numero_nomina` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_completo` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo_corporativo` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `puesto` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `id_departamento` int DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_empleado`),
  UNIQUE KEY `numero_nomina` (`numero_nomina`),
  UNIQUE KEY `correo_corporativo` (`correo_corporativo`),
  KEY `fk_empleado_departamento` (`id_departamento`),
  CONSTRAINT `fk_empleado_departamento` FOREIGN KEY (`id_departamento`) REFERENCES `Departamentos` (`id_departamento`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=44 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla compix_db.Equipos
CREATE TABLE IF NOT EXISTS `Equipos` (
  `id_equipo` int NOT NULL AUTO_INCREMENT,
  `numero_serie` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `codigo_inventario` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_equipo` enum('Laptop','Desktop','Workstation','All-in-One') COLLATE utf8mb4_unicode_ci NOT NULL,
  `marca` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `modelo` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `procesador` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `memoria_ram_gb` int NOT NULL,
  `almacenamiento` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sistema_operativo` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estado_operativo` enum('Activo','En Mantenimiento','Disponible','Dado de Baja') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Disponible',
  `fecha_adquisicion` date DEFAULT NULL,
  `notas_generales` text COLLATE utf8mb4_unicode_ci,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_equipo`),
  UNIQUE KEY `numero_serie` (`numero_serie`),
  UNIQUE KEY `codigo_inventario` (`codigo_inventario`),
  KEY `idx_equipos_estado` (`estado_operativo`),
  KEY `idx_equipos_tipo` (`tipo_equipo`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla compix_db.Historial_Movimientos
CREATE TABLE IF NOT EXISTS `Historial_Movimientos` (
  `id_movimiento` int NOT NULL AUTO_INCREMENT,
  `id_equipo` int NOT NULL,
  `id_usuario_responsable` int NOT NULL,
  `tipo_movimiento` enum('Registro','Asignacion','Reasignacion','Devolucion','Cambio Estado','Mantenimiento','Baja') COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado_anterior` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estado_nuevo` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion_detalle` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_movimiento` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_movimiento`),
  KEY `fk_historial_equipo` (`id_equipo`),
  KEY `fk_historial_usuario` (`id_usuario_responsable`),
  KEY `idx_historial_fecha` (`fecha_movimiento`),
  CONSTRAINT `fk_historial_equipo` FOREIGN KEY (`id_equipo`) REFERENCES `Equipos` (`id_equipo`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_historial_usuario` FOREIGN KEY (`id_usuario_responsable`) REFERENCES `Usuarios_Sistema` (`id_usuario`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla compix_db.Mantenimientos
CREATE TABLE IF NOT EXISTS `Mantenimientos` (
  `id_mantenimiento` int NOT NULL AUTO_INCREMENT,
  `id_equipo` int NOT NULL,
  `id_usuario_tecnico` int NOT NULL,
  `tipo_mantenimiento` enum('Preventivo','Correctivo') COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion_problema` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `solucion_aplicada` text COLLATE utf8mb4_unicode_ci,
  `fecha_ingreso` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_salida` datetime DEFAULT NULL,
  PRIMARY KEY (`id_mantenimiento`),
  KEY `fk_mantenimiento_equipo` (`id_equipo`),
  KEY `fk_mantenimiento_tecnico` (`id_usuario_tecnico`),
  CONSTRAINT `fk_mantenimiento_equipo` FOREIGN KEY (`id_equipo`) REFERENCES `Equipos` (`id_equipo`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_mantenimiento_tecnico` FOREIGN KEY (`id_usuario_tecnico`) REFERENCES `Usuarios_Sistema` (`id_usuario`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para procedimiento compix_db.sp_AsignarEquipo
DELIMITER //
CREATE PROCEDURE "sp_AsignarEquipo"(
    IN p_id_equipo INT,
    IN p_id_empleado INT,
    IN p_id_usuario_asigna INT,
    IN p_observaciones_entrega TEXT
)
BEGIN
    DECLARE v_estado_actual VARCHAR(30);
    DECLARE v_nombre_empleado VARCHAR(100);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT estado_operativo INTO v_estado_actual 
    FROM Equipos WHERE id_equipo = p_id_equipo FOR UPDATE;

    IF v_estado_actual IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo no existe.';
    ELSEIF v_estado_actual != 'Disponible' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo no esta disponible para asignacion.';
    END IF;

    SELECT nombre_completo INTO v_nombre_empleado 
    FROM Empleados WHERE id_empleado = p_id_empleado AND activo = TRUE;

    IF v_nombre_empleado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El empleado no existe o esta inactivo.';
    END IF;

    INSERT INTO Asignaciones (
        id_equipo, id_empleado, id_usuario_asigna, observaciones_entrega
    ) VALUES (
        p_id_equipo, p_id_empleado, p_id_usuario_asigna, p_observaciones_entrega
    );

    UPDATE Equipos 
    SET estado_operativo = 'Activo' 
    WHERE id_equipo = p_id_equipo;

    INSERT INTO Historial_Movimientos (
        id_equipo, id_usuario_responsable, tipo_movimiento,
        estado_anterior, estado_nuevo, descripcion_detalle
    ) VALUES (
        p_id_equipo, p_id_usuario_asigna, 'Asignacion',
        v_estado_actual, 'Activo', CONCAT('Equipo asignado a: ', v_nombre_empleado)
    );

    COMMIT;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_CerrarMantenimiento
DELIMITER //
CREATE PROCEDURE "sp_CerrarMantenimiento"(
    IN p_id_mantenimiento INT,
    IN p_id_usuario_tecnico INT,
    IN p_solucion_aplicada TEXT
)
BEGIN
    DECLARE v_id_equipo INT;
    DECLARE v_fecha_salida DATETIME;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id_equipo, fecha_salida INTO v_id_equipo, v_fecha_salida
    FROM Mantenimientos WHERE id_mantenimiento = p_id_mantenimiento FOR UPDATE;

    IF v_id_equipo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Registro de mantenimiento no encontrado.';
    ELSEIF v_fecha_salida IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Este mantenimiento ya fue cerrado previamente.';
    END IF;

    UPDATE Mantenimientos 
    SET solucion_aplicada = p_solucion_aplicada,
        fecha_salida = CURRENT_TIMESTAMP
    WHERE id_mantenimiento = p_id_mantenimiento;

    UPDATE Equipos 
    SET estado_operativo = 'Disponible' 
    WHERE id_equipo = v_id_equipo;

    INSERT INTO Historial_Movimientos (
        id_equipo, id_usuario_responsable, tipo_movimiento,
        estado_anterior, estado_nuevo, descripcion_detalle
    ) VALUES (
        v_id_equipo, p_id_usuario_tecnico, 'Cambio Estado',
        'En Mantenimiento', 'Disponible', CONCAT('Mantenimiento finalizado. Solucion: ', p_solucion_aplicada)
    );

    COMMIT;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_consultar_empleados
DELIMITER //
CREATE PROCEDURE "sp_consultar_empleados"(
    IN p_nombre VARCHAR(255),
    IN p_id_departamento INT
)
BEGIN
    SELECT
        emp.id_empleado AS IdEmpleado,
        emp.numero_nomina AS NumeroNomina,
        emp.nombre_completo AS NombreCompleto,
        emp.correo_corporativo AS CorreoCorporativo,
        emp.puesto AS Puesto,
        emp.id_departamento AS IdDepartamento,
        dep.nombre AS Departamento,
        emp.activo AS Activo
    FROM Empleados emp
    LEFT JOIN Departamentos dep ON dep.id_departamento = emp.id_departamento
    WHERE (p_nombre IS NULL OR emp.nombre_completo LIKE CONCAT('%', p_nombre, '%'))
      AND (p_id_departamento IS NULL OR emp.id_departamento = p_id_departamento)
    ORDER BY emp.nombre_completo;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_ConsultarEquipos
DELIMITER //
CREATE PROCEDURE "sp_ConsultarEquipos"(
    IN p_estado VARCHAR(30),
    IN p_tipo VARCHAR(30),
    IN p_busqueda VARCHAR(100)
)
BEGIN
    SELECT 
        eq.id_equipo,
        eq.numero_serie,
        eq.codigo_inventario,
        eq.tipo_equipo,
        eq.marca,
        eq.modelo,
        eq.procesador,
        eq.memoria_ram_gb,
        eq.almacenamiento,
        eq.sistema_operativo,
        eq.estado_operativo,
        eq.fecha_adquisicion,
        emp.id_empleado AS id_empleado_asignado,
        emp.nombre_completo AS empleado_asignado,
        dep.nombre AS departamento_asignado
    FROM Equipos eq
    LEFT JOIN Asignaciones asig ON eq.id_equipo = asig.id_equipo AND asig.fecha_devolucion IS NULL
    LEFT JOIN Empleados emp ON asig.id_empleado = emp.id_empleado
    LEFT JOIN Departamentos dep ON emp.id_departamento = dep.id_departamento
    WHERE (p_estado IS NULL OR p_estado = '' OR eq.estado_operativo = p_estado)
      AND (p_tipo IS NULL OR p_tipo = '' OR eq.tipo_equipo = p_tipo)
      AND (p_busqueda IS NULL OR p_busqueda = '' OR 
           eq.numero_serie LIKE CONCAT('%', p_busqueda, '%') OR
           eq.codigo_inventario LIKE CONCAT('%', p_busqueda, '%') OR
           eq.marca LIKE CONCAT('%', p_busqueda, '%') OR
           eq.modelo LIKE CONCAT('%', p_busqueda, '%') OR
           emp.nombre_completo LIKE CONCAT('%', p_busqueda, '%'))
    ORDER BY eq.fecha_registro DESC;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_crear_empleado
DELIMITER //
CREATE PROCEDURE "sp_crear_empleado"(
    IN p_numero_nomina VARCHAR(20),
    IN p_nombre_completo VARCHAR(100),
    IN p_correo_corporativo VARCHAR(100),
    IN p_puesto VARCHAR(80),
    IN p_id_departamento INT
)
BEGIN
    INSERT INTO Empleados (
        numero_nomina,
        nombre_completo,
        correo_corporativo,
        puesto,
        id_departamento
    )
    VALUES (
        p_numero_nomina,
        p_nombre_completo,
        p_correo_corporativo,
        p_puesto,
        p_id_departamento
    );

    SELECT LAST_INSERT_ID() AS IdEmpleado;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_DarBajaEquipo
DELIMITER //
CREATE PROCEDURE "sp_DarBajaEquipo"(
    IN p_id_equipo INT,
    IN p_id_usuario_responsable INT,
    IN p_motivo_baja TEXT
)
BEGIN
    DECLARE v_estado_anterior VARCHAR(30);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT estado_operativo INTO v_estado_anterior 
    FROM Equipos WHERE id_equipo = p_id_equipo FOR UPDATE;

    IF v_estado_anterior = 'Dado de Baja' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo ya se encuentra dado de baja.';
    END IF;

    UPDATE Asignaciones 
    SET fecha_devolucion = CURRENT_TIMESTAMP,
        observaciones_devolucion = 'Cierre automatico por baja de equipo'
    WHERE id_equipo = p_id_equipo AND fecha_devolucion IS NULL;

    UPDATE Equipos 
    SET estado_operativo = 'Dado de Baja' 
    WHERE id_equipo = p_id_equipo;

    INSERT INTO Historial_Movimientos (
        id_equipo, id_usuario_responsable, tipo_movimiento,
        estado_anterior, estado_nuevo, descripcion_detalle
    ) VALUES (
        p_id_equipo, p_id_usuario_responsable, 'Baja',
        v_estado_anterior, 'Dado de Baja', CONCAT('Baja de equipo. Motivo: ', p_motivo_baja)
    );

    COMMIT;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_DevolverEquipo
DELIMITER //
CREATE PROCEDURE "sp_DevolverEquipo"(
    IN p_id_equipo INT,
    IN p_id_usuario_responsable INT,
    IN p_observaciones_devolucion TEXT
)
BEGIN
    DECLARE v_id_asignacion INT;
    DECLARE v_nombre_empleado VARCHAR(100);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT a.id_asignacion, e.nombre_completo 
    INTO v_id_asignacion, v_nombre_empleado
    FROM Asignaciones a
    INNER JOIN Empleados e ON a.id_empleado = e.id_empleado
    WHERE a.id_equipo = p_id_equipo AND a.fecha_devolucion IS NULL
    LIMIT 1 FOR UPDATE;

    IF v_id_asignacion IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo no tiene una asignacion activa para devolver.';
    END IF;

    UPDATE Asignaciones 
    SET fecha_devolucion = CURRENT_TIMESTAMP,
        observaciones_devolucion = p_observaciones_devolucion
    WHERE id_asignacion = v_id_asignacion;

    UPDATE Equipos 
    SET estado_operativo = 'Disponible' 
    WHERE id_equipo = p_id_equipo;

    INSERT INTO Historial_Movimientos (
        id_equipo, id_usuario_responsable, tipo_movimiento,
        estado_anterior, estado_nuevo, descripcion_detalle
    ) VALUES (
        p_id_equipo, p_id_usuario_responsable, 'Devolucion',
        'Activo', 'Disponible', CONCAT('Equipo devuelto por: ', v_nombre_empleado)
    );

    COMMIT;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_IngresarMantenimiento
DELIMITER //
CREATE PROCEDURE "sp_IngresarMantenimiento"(
    IN p_id_equipo INT,
    IN p_id_usuario_tecnico INT,
    IN p_tipo_mantenimiento VARCHAR(20),
    IN p_descripcion_problema TEXT
)
BEGIN
    DECLARE v_estado_anterior VARCHAR(30);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT estado_operativo INTO v_estado_anterior 
    FROM Equipos WHERE id_equipo = p_id_equipo FOR UPDATE;

    IF v_estado_anterior = 'Dado de Baja' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede enviar a mantenimiento un equipo dado de baja.';
    ELSEIF v_estado_anterior = 'En Mantenimiento' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo ya se encuentra en mantenimiento.';
    END IF;

    -- Si tenia asignacion activa, se libera automaticamente
    UPDATE Asignaciones 
    SET fecha_devolucion = CURRENT_TIMESTAMP,
        observaciones_devolucion = 'Retirado por ingreso a mantenimiento'
    WHERE id_equipo = p_id_equipo AND fecha_devolucion IS NULL;

    UPDATE Equipos 
    SET estado_operativo = 'En Mantenimiento' 
    WHERE id_equipo = p_id_equipo;

    INSERT INTO Mantenimientos (
        id_equipo, id_usuario_tecnico, tipo_mantenimiento, descripcion_problema
    ) VALUES (
        p_id_equipo, p_id_usuario_tecnico, p_tipo_mantenimiento, p_descripcion_problema
    );

    INSERT INTO Historial_Movimientos (
        id_equipo, id_usuario_responsable, tipo_movimiento,
        estado_anterior, estado_nuevo, descripcion_detalle
    ) VALUES (
        p_id_equipo, p_id_usuario_tecnico, 'Mantenimiento',
        v_estado_anterior, 'En Mantenimiento', CONCAT('Ingreso a mantenimiento ', p_tipo_mantenimiento, ': ', p_descripcion_problema)
    );

    COMMIT;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_ObtenerResumenDashboard
DELIMITER //
CREATE PROCEDURE "sp_ObtenerResumenDashboard"()
BEGIN
    SELECT 
        COUNT(*) AS total_equipos,
        SUM(CASE WHEN estado_operativo = 'Activo' THEN 1 ELSE 0 END) AS total_activos,
        SUM(CASE WHEN estado_operativo = 'Disponible' THEN 1 ELSE 0 END) AS total_disponibles,
        SUM(CASE WHEN estado_operativo = 'En Mantenimiento' THEN 1 ELSE 0 END) AS total_mantenimiento,
        SUM(CASE WHEN estado_operativo = 'Dado de Baja' THEN 1 ELSE 0 END) AS total_bajas
    FROM Equipos;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_ReasignarEquipo
DELIMITER //
CREATE PROCEDURE "sp_ReasignarEquipo"(
    IN p_id_equipo INT,
    IN p_id_nuevo_empleado INT,
    IN p_id_usuario_responsable INT,
    IN p_observaciones_devolucion TEXT,
    IN p_observaciones_entrega TEXT
)
BEGIN
    DECLARE v_id_asignacion_actual INT;
    DECLARE v_empleado_anterior VARCHAR(100);
    DECLARE v_empleado_nuevo VARCHAR(100);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT a.id_asignacion, e.nombre_completo 
    INTO v_id_asignacion_actual, v_empleado_anterior
    FROM Asignaciones a
    INNER JOIN Empleados e ON a.id_empleado = e.id_empleado
    WHERE a.id_equipo = p_id_equipo AND a.fecha_devolucion IS NULL
    LIMIT 1 FOR UPDATE;

    IF v_id_asignacion_actual IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo no tiene asignacion activa. Use sp_AsignarEquipo.';
    END IF;

    SELECT nombre_completo INTO v_empleado_nuevo 
    FROM Empleados WHERE id_empleado = p_id_nuevo_empleado AND activo = TRUE;

    IF v_empleado_nuevo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nuevo empleado no existe o esta inactivo.';
    END IF;

    -- Cerrar asignacion anterior
    UPDATE Asignaciones 
    SET fecha_devolucion = CURRENT_TIMESTAMP,
        observaciones_devolucion = p_observaciones_devolucion
    WHERE id_asignacion = v_id_asignacion_actual;

    -- Crear nueva asignacion
    INSERT INTO Asignaciones (
        id_equipo, id_empleado, id_usuario_asigna, observaciones_entrega
    ) VALUES (
        p_id_equipo, p_id_nuevo_empleado, p_id_usuario_responsable, p_observaciones_entrega
    );

    -- Registrar movimiento
    INSERT INTO Historial_Movimientos (
        id_equipo, id_usuario_responsable, tipo_movimiento,
        estado_anterior, estado_nuevo, descripcion_detalle
    ) VALUES (
        p_id_equipo, p_id_usuario_responsable, 'Reasignacion',
        'Activo', 'Activo', CONCAT('Reasignado de ', v_empleado_anterior, ' hacia ', v_empleado_nuevo)
    );

    COMMIT;
END//
DELIMITER ;

-- Volcando estructura para procedimiento compix_db.sp_RegistrarEquipo
DELIMITER //
CREATE PROCEDURE "sp_RegistrarEquipo"(
    IN p_numero_serie VARCHAR(100),
    IN p_codigo_inventario VARCHAR(50),
    IN p_tipo_equipo VARCHAR(20),
    IN p_marca VARCHAR(50),
    IN p_modelo VARCHAR(80),
    IN p_procesador VARCHAR(100),
    IN p_memoria_ram_gb INT,
    IN p_almacenamiento VARCHAR(80),
    IN p_sistema_operativo VARCHAR(80),
    IN p_fecha_adquisicion DATE,
    IN p_notas_generales TEXT,
    IN p_id_usuario_responsable INT
)
BEGIN
    DECLARE v_id_equipo INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO Equipos (
        numero_serie, codigo_inventario, tipo_equipo, marca, modelo,
        procesador, memoria_ram_gb, almacenamiento, sistema_operativo,
        estado_operativo, fecha_adquisicion, notas_generales
    ) VALUES (
        p_numero_serie, p_codigo_inventario, p_tipo_equipo, p_marca, p_modelo,
        p_procesador, p_memoria_ram_gb, p_almacenamiento, p_sistema_operativo,
        'Disponible', p_fecha_adquisicion, p_notas_generales
    );

    SET v_id_equipo = LAST_INSERT_ID();

    INSERT INTO Historial_Movimientos (
        id_equipo, id_usuario_responsable, tipo_movimiento,
        estado_anterior, estado_nuevo, descripcion_detalle
    ) VALUES (
        v_id_equipo, p_id_usuario_responsable, 'Registro',
        NULL, 'Disponible', CONCAT('Alta inicial de equipo: ', p_marca, ' ', p_modelo, ' (Serie: ', p_numero_serie, ')')
    );

    COMMIT;
    
    SELECT v_id_equipo AS id_equipo_creado;
END//
DELIMITER ;

-- Volcando estructura para tabla compix_db.Usuarios_Sistema
CREATE TABLE IF NOT EXISTS `Usuarios_Sistema` (
  `id_usuario` int NOT NULL AUTO_INCREMENT,
  `nombre_completo` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rol` enum('Admin','Soporte') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Soporte',
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `debe_cambiar_contrasena` tinyint(1) NOT NULL DEFAULT '0',
  `fecha_creacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;

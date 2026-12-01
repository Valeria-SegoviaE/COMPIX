DROP PROCEDURE IF EXISTS sp_crear_empleado;

DELIMITER $$

CREATE PROCEDURE sp_crear_empleado(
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
END$$

DELIMITER ;

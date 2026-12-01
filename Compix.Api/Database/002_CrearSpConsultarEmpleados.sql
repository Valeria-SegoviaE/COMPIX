DROP PROCEDURE IF EXISTS sp_consultar_empleados;

DELIMITER $$

CREATE PROCEDURE sp_consultar_empleados(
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
END$$

DELIMITER ;

ALTER TABLE Usuarios_Sistema
    ADD COLUMN debe_cambiar_contrasena BOOLEAN NOT NULL DEFAULT FALSE
    AFTER activo;

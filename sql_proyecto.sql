-- ============================================================
-- SCRIPT DE CREACIÓN DE BASE DE DATOS SIRS
-- Normalizado hasta 3FN
-- Compatible con MariaDB 10.4.32 (XAMPP)
-- ============================================================

-- Crear base de datos si no existe, con cotejamiento en español
CREATE DATABASE IF NOT EXISTS SIRS_DB
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_spanish_ci;

-- Usar la base de datos recién creada
USE SIRS_DB;

-- Ajustar zona horaria a -05:00 (Colombia)
SET time_zone = '-05:00';

-- ============================================================
-- TABLA ROLES
-- ============================================================
CREATE TABLE IF NOT EXISTS Roles (
    idRol INT AUTO_INCREMENT PRIMARY KEY,  -- PK única
    nombreRol VARCHAR(50) NOT NULL UNIQUE, -- Nombre del rol (sofisticado, aficionado, secundario)
    descripcion TEXT                       -- Descripción del rol
) ENGINE=InnoDB;

-- ============================================================
-- TABLA USUARIOS
-- ============================================================
CREATE TABLE IF NOT EXISTS Usuarios (
    idUsuario INT AUTO_INCREMENT PRIMARY KEY,  -- PK única
    nombre VARCHAR(100) NOT NULL,              -- Nombre del usuario
    apellido VARCHAR(100) NOT NULL,            -- Apellido
    email VARCHAR(150) NOT NULL UNIQUE,        -- Correo electrónico único
    password VARCHAR(255) NOT NULL,            -- Contraseña encriptada
    idRol INT NOT NULL,                        -- FK hacia Roles
    FOREIGN KEY (idRol) REFERENCES Roles(idRol) ON DELETE RESTRICT ON UPDATE CASCADE -- Relación 1:N
) ENGINE=InnoDB;

-- ============================================================
-- TABLA EXCUSAS
-- ============================================================
CREATE TABLE IF NOT EXISTS Excusas (
    idExcusa INT AUTO_INCREMENT PRIMARY KEY,   -- PK única
    idUsuario INT NOT NULL,                    -- Usuario que registra la excusa
    titulo VARCHAR(200) NOT NULL,              -- Título de la excusa
    descripcion TEXT NOT NULL,                 -- Detalle de la excusa
    fechaRegistro DATETIME DEFAULT CURRENT_TIMESTAMP, -- Fecha de registro
    FOREIGN KEY (idUsuario) REFERENCES Usuarios(idUsuario) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLA CHECKLIST
-- ============================================================
CREATE TABLE IF NOT EXISTS Checklist (
    idChecklist INT AUTO_INCREMENT PRIMARY KEY,
    idExcusa INT NOT NULL,
    descripcion TEXT NOT NULL,                 -- Descripción del ítem
    estado ENUM('Pendiente','Completo') DEFAULT 'Pendiente', -- Estado del ítem
    FOREIGN KEY (idExcusa) REFERENCES Excusas(idExcusa) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLA SPRINTS
-- ============================================================
CREATE TABLE IF NOT EXISTS Sprints (
    idSprint INT AUTO_INCREMENT PRIMARY KEY,
    idExcusa INT NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NOT NULL,
    observaciones TEXT,
    FOREIGN KEY (idExcusa) REFERENCES Excusas(idExcusa) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLA REQUISITOS
-- ============================================================
CREATE TABLE IF NOT EXISTS Requisitos (
    idRequisito INT AUTO_INCREMENT PRIMARY KEY,
    idExcusa INT NOT NULL,
    tipo ENUM('Funcional','No Funcional') NOT NULL,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT NOT NULL,
    FOREIGN KEY (idExcusa) REFERENCES Excusas(idExcusa) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLA DOCUMENTOS
-- ============================================================
CREATE TABLE IF NOT EXISTS Documentos (
    idDocumento INT AUTO_INCREMENT PRIMARY KEY,
    idExcusa INT NOT NULL,
    tipo ENUM('Modelo','Imagen','PDF','Word') NOT NULL,
    rutaArchivo VARCHAR(255) NOT NULL,         -- Ruta o URL del archivo
    fechaSubida DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idExcusa) REFERENCES Excusas(idExcusa) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLA PQRS
-- ============================================================
CREATE TABLE IF NOT EXISTS PQRS (
    idPQRS INT AUTO_INCREMENT PRIMARY KEY,
    idUsuario INT NOT NULL,
    tipo ENUM('Petición','Queja','Reclamo','Sugerencia') NOT NULL,
    descripcion TEXT NOT NULL,
    fechaRegistro DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idUsuario) REFERENCES Usuarios(idUsuario) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- INSERCIÓN DE DATOS DE PRUEBA
-- ============================================================

-- Insertar roles
INSERT INTO Roles (nombreRol, descripcion) VALUES
('Sofisticado', 'Administrador del sistema'),
('Aficionado', 'Analista con permisos intermedios'),
('Secundario', 'Usuario o cliente básico');

-- Insertar usuarios ficticios
INSERT INTO Usuarios (nombre, apellido, email, password, idRol) VALUES
('Karen', 'Parrado', 'karen@example.com', '12345', 1),
('Danna', 'Pinilla', 'danna@example.com', '12345', 2),
('Danna', 'Paez', 'paez@example.com', '12345', 3);

-- Insertar excusas
INSERT INTO Excusas (idUsuario, titulo, descripcion) VALUES
(1, 'Inasistencia por enfermedad', 'Usuario presenta excusa médica por incapacidad'),
(2, 'Retraso por transporte', 'Problemas de movilidad urbana que impidieron la asistencia');

-- Insertar checklist
INSERT INTO Checklist (idExcusa, descripcion, estado) VALUES
(1, 'Adjuntar documento médico', 'Pendiente'),
(2, 'Validar justificación con pruebas', 'Completo');

-- Insertar sprints
INSERT INTO Sprints (idExcusa, nombre, fechaInicio, fechaFin, observaciones) VALUES
(1, 'Sprint inicial', '2025-05-01', '2025-05-10', 'Primer seguimiento de excusa médica');

-- Insertar requisitos
INSERT INTO Requisitos (idExcusa, tipo, nombre, descripcion) VALUES
(1, 'Funcional', 'RF01 - Registrar Usuario', 'El sistema permite registrar usuarios'),
(1, 'No Funcional', 'RNF01 - Seguridad', 'El sistema debe cifrar contraseñas');

-- Insertar documentos
INSERT INTO Documentos (idExcusa, tipo, rutaArchivo) VALUES
(1, 'PDF', '/archivos/excusa1.pdf'),
(2, 'Imagen', '/archivos/excusa2.jpg');

-- Insertar PQRS
INSERT INTO PQRS (idUsuario, tipo, descripcion) VALUES
(3, 'Petición', 'Solicito acceso a mis documentos'),
(2, 'Queja', 'El sistema presenta lentitud al cargar');

-- ============================================================
-- BLOQUE DE COMENTARIOS: TIPOS DE RELACIONES
-- ============================================================
/*
Relaciones en la base de datos:

1. Usuarios (1) --- (N) Excusas : idUsuario → Excusas.idUsuario
2. Usuarios (1) --- (N) PQRS    : idUsuario → PQRS.idUsuario
3. Roles (1) --- (N) Usuarios   : idRol → Usuarios.idRol
4. Excusas (1) --- (N) Checklist: idExcusa → Checklist.idExcusa
5. Excusas (1) --- (N) Sprints  : idExcusa → Sprints.idExcusa
6. Excusas (1) --- (N) Requisitos: idExcusa → Requisitos.idExcusa
7. Excusas (1) --- (N) Documentos: idExcusa → Documentos.idExcusa
*/



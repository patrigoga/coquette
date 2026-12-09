-- Coquette: agenda multicentro. MySQL 8+, InnoDB.
CREATE TABLE centros (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(150) NOT NULL, direccion VARCHAR(255), telefono VARCHAR(40),
 zona_horaria VARCHAR(64) NOT NULL DEFAULT 'Europe/Madrid', activo BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE clientes (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(150) NOT NULL, email VARCHAR(254) UNIQUE, telefono VARCHAR(40),
 creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE profesionales (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(150) NOT NULL, activo BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE profesional_centros (
 profesional_id BIGINT UNSIGNED NOT NULL, centro_id BIGINT UNSIGNED NOT NULL,
 PRIMARY KEY(profesional_id,centro_id),
 FOREIGN KEY(profesional_id) REFERENCES profesionales(id), FOREIGN KEY(centro_id) REFERENCES centros(id)
) ENGINE=InnoDB;
CREATE TABLE tratamientos (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(150) NOT NULL, categoria VARCHAR(80) NOT NULL, descripcion TEXT,
 precio DECIMAL(10,2) NOT NULL, duracion_min SMALLINT UNSIGNED NOT NULL,
 preparacion_min SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 reserva_online BOOLEAN NOT NULL DEFAULT FALSE, activo BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK(precio>=0), CHECK(duracion_min>0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE tratamiento_centros (
 tratamiento_id BIGINT UNSIGNED NOT NULL, centro_id BIGINT UNSIGNED NOT NULL,
 PRIMARY KEY(tratamiento_id,centro_id),
 FOREIGN KEY(tratamiento_id) REFERENCES tratamientos(id), FOREIGN KEY(centro_id) REFERENCES centros(id)
) ENGINE=InnoDB;
CREATE TABLE profesional_tratamientos (
 profesional_id BIGINT UNSIGNED NOT NULL, tratamiento_id BIGINT UNSIGNED NOT NULL,
 PRIMARY KEY(profesional_id,tratamiento_id),
 FOREIGN KEY(profesional_id) REFERENCES profesionales(id), FOREIGN KEY(tratamiento_id) REFERENCES tratamientos(id)
) ENGINE=InnoDB;
CREATE TABLE horarios_centros (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, centro_id BIGINT UNSIGNED NOT NULL,
 dia_semana TINYINT UNSIGNED NOT NULL, inicio TIME NOT NULL, fin TIME NOT NULL,
 CHECK(dia_semana BETWEEN 1 AND 7), CHECK(fin>inicio),
 FOREIGN KEY(centro_id) REFERENCES centros(id)
) ENGINE=InnoDB;
CREATE TABLE horarios_profesionales (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, profesional_id BIGINT UNSIGNED NOT NULL, centro_id BIGINT UNSIGNED NOT NULL,
 dia_semana TINYINT UNSIGNED NOT NULL, inicio TIME NOT NULL, fin TIME NOT NULL,
 CHECK(dia_semana BETWEEN 1 AND 7), CHECK(fin>inicio),
 FOREIGN KEY(profesional_id,centro_id) REFERENCES profesional_centros(profesional_id,centro_id)
) ENGINE=InnoDB;
CREATE TABLE bloqueos_agenda (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, profesional_id BIGINT UNSIGNED NULL, centro_id BIGINT UNSIGNED NULL,
 inicio_utc DATETIME NOT NULL, fin_utc DATETIME NOT NULL, motivo VARCHAR(255),
 CHECK(fin_utc>inicio_utc), CHECK(profesional_id IS NOT NULL OR centro_id IS NOT NULL),
 FOREIGN KEY(profesional_id) REFERENCES profesionales(id), FOREIGN KEY(centro_id) REFERENCES centros(id)
) ENGINE=InnoDB;
CREATE TABLE citas (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, cliente_id BIGINT UNSIGNED NOT NULL,
 centro_id BIGINT UNSIGNED NOT NULL, profesional_id BIGINT UNSIGNED NOT NULL,
 inicio_utc DATETIME NOT NULL, fin_utc DATETIME NOT NULL,
 estado ENUM('PENDIENTE','CONFIRMADA','COMPLETADA','CANCELADA','NO_ASISTE') NOT NULL DEFAULT 'PENDIENTE',
 origen ENUM('WEB','ADMIN','IA','TELEFONO') NOT NULL,
 creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CHECK(fin_utc>inicio_utc),
 FOREIGN KEY(cliente_id) REFERENCES clientes(id),
 FOREIGN KEY(profesional_id,centro_id) REFERENCES profesional_centros(profesional_id,centro_id),
 INDEX idx_citas_profesional(profesional_id,inicio_utc,fin_utc,estado)
) ENGINE=InnoDB;
CREATE TABLE cita_tratamientos (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, cita_id BIGINT UNSIGNED NOT NULL,
 tratamiento_id BIGINT UNSIGNED NOT NULL, orden SMALLINT UNSIGNED NOT NULL,
 nombre_snapshot VARCHAR(150) NOT NULL, precio_snapshot DECIMAL(10,2) NOT NULL,
 duracion_min SMALLINT UNSIGNED NOT NULL, preparacion_min SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 UNIQUE(cita_id,orden), FOREIGN KEY(cita_id) REFERENCES citas(id), FOREIGN KEY(tratamiento_id) REFERENCES tratamientos(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE configuracion_agenda (
 id TINYINT UNSIGNED PRIMARY KEY, max_online_min SMALLINT UNSIGNED NOT NULL DEFAULT 240,
 intervalo_min SMALLINT UNSIGNED NOT NULL DEFAULT 15,
 CHECK(id=1), CHECK(max_online_min>0), CHECK(intervalo_min>0)
) ENGINE=InnoDB;
INSERT INTO configuracion_agenda(id) VALUES(1);

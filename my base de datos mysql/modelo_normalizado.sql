-- MODELO RELACIONAL NORMALIZADO (1NF, 2NF, 3NF)
-- Archivo: modelo_normalizado.sql
-- Motor: InnoDB, Charset utf8mb4

SET FOREIGN_KEY_CHECKS = 0;

-- ===========================
-- 1ERA FORMA NORMAL (1NF)
-- ===========================

-- 1.1 Aprendices CESGE (nombre descompuesto para búsquedas atómicas)
CREATE TABLE aprendiz (
    aprendiz_id INT AUTO_INCREMENT PRIMARY KEY,
    primer_nombre VARCHAR(100) NOT NULL,
    segundo_nombre VARCHAR(100),
    primer_apellido VARCHAR(100) NOT NULL,
    segundo_apellido VARCHAR(100),
    fecha_registro DATE,
    UNIQUE KEY uq_aprendiz_nombre (primer_nombre, segundo_nombre, primer_apellido, segundo_apellido)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_aprendiz_primer_nombre ON aprendiz(primer_nombre);
CREATE INDEX idx_aprendiz_segundo_nombre ON aprendiz(segundo_nombre);
CREATE INDEX idx_aprendiz_apellido ON aprendiz(primer_apellido, segundo_apellido);

-- 1.2 Geolocalización (calles y carreras, número exacto)
CREATE TABLE calle (
    calle_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE carrera (
    carrera_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE residencia (
    residencia_id INT AUTO_INCREMENT PRIMARY KEY,
    calle_id INT NOT NULL,
    carrera_id INT NOT NULL,
    numero INT NOT NULL, -- número exacto de la residencia
    piso VARCHAR(20),
    complemento VARCHAR(100),
    coord_x DECIMAL(10,6), -- opcional: coordenadas
    coord_y DECIMAL(10,6),
    UNIQUE KEY uq_direccion (calle_id, carrera_id, numero),
    FOREIGN KEY (calle_id) REFERENCES calle(calle_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (carrera_id) REFERENCES carrera(carrera_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_residencia_calles ON residencia(calle_id, carrera_id);

-- 1.3 Registro de automóviles (búsqueda por marca, serie y modelo)
CREATE TABLE marca_auto (
    marca_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE modelo_auto (
    modelo_id INT AUTO_INCREMENT PRIMARY KEY,
    marca_id INT NOT NULL,
    nombre_modelo VARCHAR(100) NOT NULL,
    anio INT,
    FOREIGN KEY (marca_id) REFERENCES marca_auto(marca_id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE KEY uq_marca_modelo (marca_id, nombre_modelo, anio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE automovil (
    auto_id INT AUTO_INCREMENT PRIMARY KEY,
    placa VARCHAR(15) UNIQUE,
    marca_id INT NOT NULL,
    modelo_id INT NOT NULL,
    serie VARCHAR(100),
    color VARCHAR(50),
    propietario VARCHAR(200),
    FOREIGN KEY (marca_id) REFERENCES marca_auto(marca_id),
    FOREIGN KEY (modelo_id) REFERENCES modelo_auto(modelo_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_auto_busqueda ON automovil(marca_id, serie, modelo_id);


-- ===========================
-- 2DA FORMA NORMAL (2NF)
-- ===========================

-- 2.1 Telefonos asociados a una persona (tabla de persona base + telefonos)
CREATE TABLE persona (
    persona_id INT AUTO_INCREMENT PRIMARY KEY,
    tipo_identificacion VARCHAR(50),
    numero_identificacion VARCHAR(50),
    primer_nombre VARCHAR(100),
    segundo_nombre VARCHAR(100),
    primer_apellido VARCHAR(100),
    segundo_apellido VARCHAR(100),
    fecha_nacimiento DATE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE telefono (
    telefono_id INT AUTO_INCREMENT PRIMARY KEY,
    persona_id INT NOT NULL,
    tipo_telefono ENUM('Casa','Movil','Trabajo','Otro') DEFAULT 'Movil',
    numero VARCHAR(50) NOT NULL,
    observacion VARCHAR(200),
    FOREIGN KEY (persona_id) REFERENCES persona(persona_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_telefono_persona ON telefono(persona_id);

-- 2.2 Firma de logística: conductores, vehiculos y asociación conductores <-> vehiculos
CREATE TABLE conductor (
    conductor_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    licencia VARCHAR(100),
    fecha_nacimiento DATE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE vehiculo (
    vehiculo_id INT AUTO_INCREMENT PRIMARY KEY,
    placa VARCHAR(20) UNIQUE,
    marca VARCHAR(100),
    modelo VARCHAR(100),
    anio INT,
    tipo VARCHAR(50)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Asociación M:N conductor <-> vehiculo (un conductor puede manejar varios vehiculos, un vehiculo puede tener varios conductores asociados a lo largo del tiempo)
CREATE TABLE conductor_vehiculo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    conductor_id INT NOT NULL,
    vehiculo_id INT NOT NULL,
    fecha_asignacion DATE,
    fecha_remocion DATE,
    rol VARCHAR(100), -- p.ej. principal, secundario
    FOREIGN KEY (conductor_id) REFERENCES conductor(conductor_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (vehiculo_id) REFERENCES vehiculo(vehiculo_id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE KEY uq_conductor_vehiculo (conductor_id, vehiculo_id, fecha_asignacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_conductor_vehiculo_conductor ON conductor_vehiculo(conductor_id);
CREATE INDEX idx_conductor_vehiculo_vehiculo ON conductor_vehiculo(vehiculo_id);

-- 2.3 Inventario de licencias software (normalizar tipo y suscripción)
CREATE TABLE categoria_software (
    categoria_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE -- ofimatica, diseño, seguridad, administración, logística
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE tipo_suscripcion (
    tipo_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre ENUM('Anual','Mensual','Vitalicia') NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE licencia_software (
    licencia_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    categoria_id INT NOT NULL,
    tipo_suscripcion_id INT NOT NULL,
    precio DECIMAL(12,2) NOT NULL DEFAULT 0.0,
    cantidad INT DEFAULT 1,
    proveedor VARCHAR(200),
    fecha_compra DATE,
    FOREIGN KEY (categoria_id) REFERENCES categoria_software(categoria_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (tipo_suscripcion_id) REFERENCES tipo_suscripcion(tipo_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2.4 Sistema de registro de personas a un edificio (registro de entradas/salidas)
CREATE TABLE tipo_empleado (
    tipo_empleado_id INT AUTO_INCREMENT PRIMARY KEY,
    descripcion VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE registro_acceso (
    registro_id INT AUTO_INCREMENT PRIMARY KEY,
    persona_id INT NOT NULL,
    identificacion VARCHAR(100),
    fecha DATE NOT NULL,
    hora_entrada TIME,
    hora_salida TIME,
    tipo_empleado_id INT,
    FOREIGN KEY (persona_id) REFERENCES persona(persona_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (tipo_empleado_id) REFERENCES tipo_empleado(tipo_empleado_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_registro_persona_fecha ON registro_acceso(persona_id, fecha);


-- ===========================
-- 3RA FORMA NORMAL (3NF)
-- ===========================

-- 3.1 Empleados y redes sociales (separar redes y perfiles)
CREATE TABLE red_social (
    red_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE  -- e.g., Facebook, Twitter, Instagram
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE perfil_social (
    perfil_id INT AUTO_INCREMENT PRIMARY KEY,
    persona_id INT NOT NULL,
    red_id INT NOT NULL,
    nombre_usuario VARCHAR(150),
    url_perfil VARCHAR(300),
    seguidores INT DEFAULT 0,
    FOREIGN KEY (persona_id) REFERENCES persona(persona_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (red_id) REFERENCES red_social(red_id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE KEY uq_persona_red (persona_id, red_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla para ranking / uso por red (normalizada en 3NF)
CREATE TABLE uso_red (
    uso_id INT AUTO_INCREMENT PRIMARY KEY,
    red_id INT NOT NULL,
    mes YEAR(4),
    uso_relativo INT, -- índice de uso
    FOREIGN KEY (red_id) REFERENCES red_social(red_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3.2 Tienda en línea: personas, pedidos, productos, items
CREATE TABLE producto (
    producto_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(12,2) NOT NULL DEFAULT 0.0,
    stock INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE pedido (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    persona_id INT NOT NULL,
    fecha_compra DATETIME NOT NULL,
    total DECIMAL(12,2) NOT NULL DEFAULT 0.0,
    direccion_envio VARCHAR(300),
    FOREIGN KEY (persona_id) REFERENCES persona(persona_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE pedido_item (
    pedido_item_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (pedido_id) REFERENCES pedido(pedido_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES producto(producto_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_pedido_persona_fecha ON pedido(persona_id, fecha_compra);

-- 3.3 PlayStation Store: lista de deseos (wishlist) many-to-many
CREATE TABLE juego (
    juego_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    plataforma VARCHAR(100),
    genero VARCHAR(100),
    precio DECIMAL(12,2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE wishlist (
    wishlist_id INT AUTO_INCREMENT PRIMARY KEY,
    persona_id INT NOT NULL,
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (persona_id) REFERENCES persona(persona_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE wishlist_item (
    wishlist_item_id INT AUTO_INCREMENT PRIMARY KEY,
    wishlist_id INT NOT NULL,
    juego_id INT NOT NULL,
    fecha_agregado DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (wishlist_id) REFERENCES wishlist(wishlist_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (juego_id) REFERENCES juego(juego_id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE KEY uq_wl_juego (wishlist_id, juego_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3.4 Carnes gourmet y recetas (M:N entre carnes y recetas)
CREATE TABLE tipo_carne (
    carne_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL UNIQUE,
    descripcion TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE receta (
    receta_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    tiempo_preparacion INT -- minutos
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE receta_carne (
    receta_carne_id INT AUTO_INCREMENT PRIMARY KEY,
    receta_id INT NOT NULL,
    carne_id INT NOT NULL,
    cantidad_sugerida VARCHAR(50),
    detalles TEXT,
    FOREIGN KEY (receta_id) REFERENCES receta(receta_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (carne_id) REFERENCES tipo_carne(carne_id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE KEY uq_receta_carne (receta_id, carne_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ===========================
-- FIN DEL SCRIPT
-- ===========================
SET FOREIGN_KEY_CHECKS = 1;

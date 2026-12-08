-- Relational schema for Telegram SQL Analytics Agent (PostgreSQL / Neon)

CREATE TABLE IF NOT EXISTS clientes (
    cliente_id SERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    estatus VARCHAR(30) DEFAULT 'activo',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS productos (
    producto_id SERIAL PRIMARY KEY,
    sku VARCHAR(50) UNIQUE NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    categoria VARCHAR(80) NOT NULL,
    precio NUMERIC(10, 2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS pedidos (
    pedido_id VARCHAR(50) PRIMARY KEY,
    cliente_id INT REFERENCES clientes(cliente_id),
    producto_id INT REFERENCES productos(producto_id),
    cantidad INT NOT NULL,
    total NUMERIC(12, 2) NOT NULL,
    estado_entrega VARCHAR(40) DEFAULT 'pendiente',
    guia_rastreo VARCHAR(100),
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS historial_mensajes (
    id SERIAL PRIMARY KEY,
    chat_id BIGINT NOT NULL,
    rol VARCHAR(20) NOT NULL,
    mensaje TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS logs_agente (
    log_id SERIAL PRIMARY KEY,
    chat_id BIGINT,
    consulta_usuario TEXT,
    sql_generado TEXT,
    latencia_ms INT,
    tokens_consumidos INT,
    modelo_usado VARCHAR(60),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

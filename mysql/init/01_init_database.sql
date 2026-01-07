-- Script de inicialización de ejemplo para múltiples bases de datos
-- Este archivo se ejecuta automáticamente cuando se crea el contenedor de MySQL
-- Colócalo en la carpeta init/ para que se ejecute

-- ============================================
-- BASE DE DATOS: app_core
-- ============================================
CREATE DATABASE IF NOT EXISTS app_core CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE app_core;

-- Tabla de usuarios del sistema
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    uuid VARCHAR(36) UNIQUE NOT NULL,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    role ENUM('admin', 'moderator', 'user', 'guest') DEFAULT 'user',
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Tabla de configuraciones
CREATE TABLE IF NOT EXISTS settings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    setting_type ENUM('string', 'number', 'boolean', 'json') DEFAULT 'string',
    description VARCHAR(255),
    is_public BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Tabla de permisos
CREATE TABLE IF NOT EXISTS permissions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) UNIQUE NOT NULL,
    description VARCHAR(255),
    module VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Tabla de relación usuarios-permisos
CREATE TABLE IF NOT EXISTS user_permissions (
    user_id INT NOT NULL,
    permission_id INT NOT NULL,
    granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    granted_by INT,
    PRIMARY KEY (user_id, permission_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Datos de ejemplo para app_core
INSERT INTO users (uuid, username, email, password_hash, first_name, last_name, role) VALUES
    (UUID(), 'admin', 'admin@app.local', SHA2('admin123', 256), 'Admin', 'Sistema', 'admin'),
    (UUID(), 'jperez', 'jperez@app.local', SHA2('pass123', 256), 'Juan', 'Pérez', 'user'),
    (UUID(), 'mgarcia', 'mgarcia@app.local', SHA2('pass123', 256), 'María', 'García', 'moderator');

INSERT INTO settings (setting_key, setting_value, setting_type, description, is_public) VALUES
    ('app_name', 'Mi Aplicación', 'string', 'Nombre de la aplicación', TRUE),
    ('max_upload_size', '10485760', 'number', 'Tamaño máximo de archivo en bytes', FALSE),
    ('maintenance_mode', 'false', 'boolean', 'Modo de mantenimiento activo', FALSE),
    ('smtp_config', '{"host":"smtp.local","port":587}', 'json', 'Configuración SMTP', FALSE);

INSERT INTO permissions (name, description, module) VALUES
    ('users.create', 'Crear usuarios', 'users'),
    ('users.read', 'Ver usuarios', 'users'),
    ('users.update', 'Editar usuarios', 'users'),
    ('users.delete', 'Eliminar usuarios', 'users'),
    ('settings.manage', 'Gestionar configuraciones', 'settings');

-- ============================================
-- BASE DE DATOS: app_lives
-- ============================================
CREATE DATABASE IF NOT EXISTS app_lives CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE app_lives;

-- Tabla de transmisiones en vivo
CREATE TABLE IF NOT EXISTS streams (
    id INT PRIMARY KEY AUTO_INCREMENT,
    stream_key VARCHAR(64) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    streamer_id INT NOT NULL,
    category_id INT,
    status ENUM('offline', 'live', 'ended') DEFAULT 'offline',
    viewer_count INT DEFAULT 0,
    max_viewers INT DEFAULT 0,
    started_at TIMESTAMP NULL,
    ended_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Tabla de categorías de streams
CREATE TABLE IF NOT EXISTS categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    icon_url VARCHAR(255),
    parent_id INT NULL,
    sort_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Tabla de chat en vivo
CREATE TABLE IF NOT EXISTS chat_messages (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    stream_id INT NOT NULL,
    user_id INT NOT NULL,
    message TEXT NOT NULL,
    message_type ENUM('text', 'emote', 'system', 'donation') DEFAULT 'text',
    is_highlighted BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (stream_id) REFERENCES streams(id) ON DELETE CASCADE,
    INDEX idx_stream_sent (stream_id, sent_at)
) ENGINE=InnoDB;

-- Tabla de donaciones/tips
CREATE TABLE IF NOT EXISTS donations (
    id INT PRIMARY KEY AUTO_INCREMENT,
    stream_id INT NOT NULL,
    donor_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'USD',
    message VARCHAR(500),
    is_anonymous BOOLEAN DEFAULT FALSE,
    status ENUM('pending', 'completed', 'refunded') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (stream_id) REFERENCES streams(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Tabla de seguidores
CREATE TABLE IF NOT EXISTS followers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    streamer_id INT NOT NULL,
    follower_id INT NOT NULL,
    notifications_enabled BOOLEAN DEFAULT TRUE,
    followed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_follow (streamer_id, follower_id)
) ENGINE=InnoDB;

-- Datos de ejemplo para app_lives
INSERT INTO categories (name, slug, sort_order) VALUES
    ('Gaming', 'gaming', 1),
    ('Música', 'musica', 2),
    ('Charlas', 'charlas', 3),
    ('Educación', 'educacion', 4),
    ('Deportes', 'deportes', 5);

INSERT INTO streams (stream_key, title, description, streamer_id, category_id, status, viewer_count) VALUES
    (MD5(RAND()), 'Stream de Gaming', 'Jugando los últimos títulos', 1, 1, 'live', 150),
    (MD5(RAND()), 'Sesión de Jazz', 'Música en vivo', 2, 2, 'live', 45),
    (MD5(RAND()), 'Tutorial Python', 'Aprendiendo programación', 3, 4, 'offline', 0);

INSERT INTO followers (streamer_id, follower_id) VALUES
    (1, 2), (1, 3), (2, 1), (2, 3), (3, 1);

-- ============================================
-- BASE DE DATOS: app_logs
-- ============================================
CREATE DATABASE IF NOT EXISTS app_logs CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE app_logs;

-- Tabla de logs de aplicación
CREATE TABLE IF NOT EXISTS application_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    log_level ENUM('DEBUG', 'INFO', 'WARNING', 'ERROR', 'CRITICAL') NOT NULL,
    source VARCHAR(100) NOT NULL,
    message TEXT NOT NULL,
    context JSON,
    trace TEXT,
    request_id VARCHAR(36),
    user_id INT,
    ip_address VARCHAR(45),
    user_agent VARCHAR(500),
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_level_date (log_level, logged_at),
    INDEX idx_source (source),
    INDEX idx_request (request_id)
) ENGINE=InnoDB;

-- Tabla de logs de auditoría
CREATE TABLE IF NOT EXISTS audit_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id INT NOT NULL,
    old_values JSON,
    new_values JSON,
    user_id INT,
    ip_address VARCHAR(45),
    performed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_entity (entity_type, entity_id),
    INDEX idx_user_action (user_id, action),
    INDEX idx_date (performed_at)
) ENGINE=InnoDB;

-- Tabla de logs de acceso/seguridad
CREATE TABLE IF NOT EXISTS security_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    event_type ENUM('login', 'logout', 'failed_login', 'password_change', 'permission_denied', '2fa_enabled', '2fa_disabled') NOT NULL,
    user_id INT,
    username VARCHAR(100),
    ip_address VARCHAR(45) NOT NULL,
    user_agent VARCHAR(500),
    location VARCHAR(100),
    success BOOLEAN DEFAULT TRUE,
    failure_reason VARCHAR(255),
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_event_date (event_type, logged_at),
    INDEX idx_user (user_id),
    INDEX idx_ip (ip_address)
) ENGINE=InnoDB;

-- Tabla de métricas de rendimiento
CREATE TABLE IF NOT EXISTS performance_metrics (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    endpoint VARCHAR(255) NOT NULL,
    method VARCHAR(10) NOT NULL,
    response_time_ms INT NOT NULL,
    status_code INT NOT NULL,
    memory_usage_mb DECIMAL(10, 2),
    cpu_percent DECIMAL(5, 2),
    request_size_bytes INT,
    response_size_bytes INT,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_endpoint_date (endpoint, recorded_at),
    INDEX idx_status (status_code)
) ENGINE=InnoDB;

-- Tabla de logs de errores detallados
CREATE TABLE IF NOT EXISTS error_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    error_code VARCHAR(50),
    error_type VARCHAR(100) NOT NULL,
    message TEXT NOT NULL,
    stack_trace TEXT,
    file_name VARCHAR(255),
    line_number INT,
    request_data JSON,
    environment VARCHAR(20) DEFAULT 'production',
    resolved BOOLEAN DEFAULT FALSE,
    resolved_at TIMESTAMP NULL,
    resolved_by INT,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_error_type (error_type),
    INDEX idx_resolved (resolved, logged_at)
) ENGINE=InnoDB;

-- Datos de ejemplo para app_logs
INSERT INTO application_logs (log_level, source, message, context, user_id, ip_address) VALUES
    ('INFO', 'auth.service', 'Usuario autenticado exitosamente', '{"method": "password"}', 1, '192.168.1.100'),
    ('WARNING', 'upload.service', 'Archivo muy grande rechazado', '{"size": 15000000, "max": 10485760}', 2, '192.168.1.101'),
    ('ERROR', 'payment.service', 'Error al procesar pago', '{"gateway": "stripe", "error_code": "card_declined"}', 3, '192.168.1.102'),
    ('DEBUG', 'cache.service', 'Cache miss para key', '{"key": "user:profile:1"}', NULL, '127.0.0.1'),
    ('INFO', 'scheduler', 'Tarea programada ejecutada', '{"task": "cleanup_temp_files", "duration_ms": 1250}', NULL, '127.0.0.1');

INSERT INTO audit_logs (action, entity_type, entity_id, old_values, new_values, user_id, ip_address) VALUES
    ('UPDATE', 'user', 1, '{"email": "old@app.local"}', '{"email": "new@app.local"}', 1, '192.168.1.100'),
    ('DELETE', 'post', 42, '{"title": "Post eliminado", "status": "published"}', NULL, 2, '192.168.1.101'),
    ('CREATE', 'category', 5, NULL, '{"name": "Nueva Categoría", "slug": "nueva-categoria"}', 1, '192.168.1.100');

INSERT INTO security_logs (event_type, user_id, username, ip_address, user_agent, success) VALUES
    ('login', 1, 'admin', '192.168.1.100', 'Mozilla/5.0 Chrome/120.0', TRUE),
    ('failed_login', NULL, 'hacker', '10.0.0.50', 'curl/7.68.0', FALSE),
    ('password_change', 2, 'jperez', '192.168.1.101', 'Mozilla/5.0 Firefox/121.0', TRUE),
    ('permission_denied', 3, 'mgarcia', '192.168.1.102', 'Mozilla/5.0 Safari/17.0', FALSE);

INSERT INTO performance_metrics (endpoint, method, response_time_ms, status_code, memory_usage_mb, cpu_percent) VALUES
    ('/api/users', 'GET', 45, 200, 128.5, 12.3),
    ('/api/streams', 'GET', 120, 200, 256.0, 25.8),
    ('/api/auth/login', 'POST', 350, 200, 64.2, 8.5),
    ('/api/upload', 'POST', 2500, 201, 512.0, 45.2),
    ('/api/search', 'GET', 85, 200, 192.0, 18.7);

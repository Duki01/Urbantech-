-- Base de datos para el sistema de inventario
-- Compatible con MySQL 8.0.16+ / MariaDB reciente

CREATE DATABASE IF NOT EXISTS urban_inventory
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE urban_inventory;

CREATE TABLE IF NOT EXISTS productos (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    nombre VARCHAR(180) NOT NULL,
    sku VARCHAR(80) NOT NULL,
    categoria VARCHAR(120) NULL,
    unidad_medida VARCHAR(20) NOT NULL DEFAULT 'UND',

    cantidad_stock INT UNSIGNED NOT NULL DEFAULT 0,

    precio_importadora DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    precio_venta DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    precio_sugerido DECIMAL(12,2) NULL,

    -- auto = calcular por rangos; los otros valores fijan el estado manualmente.
    estado_stock ENUM('auto', 'en-stock', 'bajo', 'agotado') NOT NULL DEFAULT 'auto',

    -- Valores predeterminados de la interfaz: 6+ en stock, 1+ stock bajo.
    stock_desde INT UNSIGNED NOT NULL DEFAULT 6,
    stock_bajo_desde INT UNSIGNED NOT NULL DEFAULT 1,

    -- Guardar aquí la ruta relativa del archivo, no el contenido binario.
    -- Ejemplo: uploads/productos/foto-abc123.webp
    imagen VARCHAR(500) NULL,

    nota TEXT NULL,

    creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actualizado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY uq_productos_sku (sku),
    KEY idx_productos_nombre (nombre),
    KEY idx_productos_categoria (categoria),
    KEY idx_productos_estado (estado_stock),

    CONSTRAINT chk_productos_precios
      CHECK (
        precio_importadora >= 0
        AND precio_venta >= 0
        AND (precio_sugerido IS NULL OR precio_sugerido >= 0)
      ),
    CONSTRAINT chk_productos_rangos
      CHECK (stock_bajo_desde >= 1 AND stock_desde > stock_bajo_desde)
) ENGINE=InnoDB;

-- Ejemplo de inserción (no se ejecuta automáticamente):
-- INSERT INTO productos (
--   nombre, sku, categoria, unidad_medida, cantidad_stock,
--   precio_importadora, precio_venta, precio_sugerido,
--   estado_stock, stock_desde, stock_bajo_desde, imagen, nota
-- ) VALUES (
--   'Producto de ejemplo', 'SKU-001', 'Accesorios', 'UND', 10,
--   5.50, 8.00, 9.00,
--   'auto', 6, 1, 'uploads/productos/sku-001.webp', 'Nota de ejemplo'
-- );

-- Para consultar todos los productos:
-- SELECT * FROM productos ORDER BY creado_en DESC;

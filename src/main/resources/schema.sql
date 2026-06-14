-- ============================================
-- DATABASE: farmfresh_db
-- E-COMMERCE SAYUR SEGAR DARI PETANI
-- ============================================

-- Buat database jika belum ada
CREATE DATABASE IF NOT EXISTS farmfresh_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE farmfresh_db;

-- ============================================
-- TABEL USERS (Pengguna)
-- ============================================
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('CUSTOMER', 'FARMER') NOT NULL DEFAULT 'CUSTOMER',
    full_name VARCHAR(100) NOT NULL,
    address TEXT,
    phone VARCHAR(20),
    profile_image VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL CATEGORIES (Kategori Produk)
-- ============================================
CREATE TABLE IF NOT EXISTS categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    icon VARCHAR(50),
    color VARCHAR(20),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_name (name),
    INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL PRODUCTS (Produk)
-- ============================================
CREATE TABLE IF NOT EXISTS products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    farmer_id INT NOT NULL,
    category_id INT,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(120) UNIQUE NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    original_price DECIMAL(10,2),
    discount_percent INT DEFAULT 0,
    stock INT NOT NULL DEFAULT 0,
    min_order INT DEFAULT 1,
    max_order INT DEFAULT 10,
    unit VARCHAR(20) DEFAULT 'kg',
    weight DECIMAL(6,2) DEFAULT 1.00,
    is_organic BOOLEAN DEFAULT FALSE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    image_url VARCHAR(255),
    image_urls JSON,
    rating_avg DECIMAL(3,2) DEFAULT 0.00,
    rating_count INT DEFAULT 0,
    sold_count INT DEFAULT 0,
    view_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (farmer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
    INDEX idx_farmer_id (farmer_id),
    INDEX idx_category_id (category_id),
    INDEX idx_price (price),
    INDEX idx_stock (stock),
    INDEX idx_is_active (is_active),
    INDEX idx_is_featured (is_featured),
    INDEX idx_created_at (created_at),
    INDEX idx_rating_avg (rating_avg),
    INDEX idx_sold_count (sold_count),
    FULLTEXT idx_search (name, description)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL ORDERS (Pesanan)
-- ============================================
CREATE TABLE IF NOT EXISTS orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_number VARCHAR(20) UNIQUE NOT NULL,
    customer_id INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    shipping_fee DECIMAL(10,2) DEFAULT 0,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    final_amount DECIMAL(10,2) NOT NULL,
    status ENUM('PENDING', 'PROCESSED', 'SHIPPED', 'DELIVERED', 'CANCELLED', 'REFUNDED') DEFAULT 'PENDING',
    payment_method ENUM('COD', 'TRANSFER', 'E_WALLET') DEFAULT 'COD',
    payment_status ENUM('PENDING', 'PAID', 'FAILED', 'REFUNDED') DEFAULT 'PENDING',
    shipping_address TEXT NOT NULL,
    recipient_name VARCHAR(100) NOT NULL,
    recipient_phone VARCHAR(20) NOT NULL,
    shipping_notes TEXT,
    tracking_number VARCHAR(50),
    estimated_delivery DATE,
    delivered_at TIMESTAMP NULL,
    cancelled_at TIMESTAMP NULL,
    cancellation_reason TEXT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_order_number (order_number),
    INDEX idx_customer_id (customer_id),
    INDEX idx_status (status),
    INDEX idx_payment_status (payment_status),
    INDEX idx_order_date (order_date),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL ORDER_ITEMS (Item Pesanan)
-- ============================================
CREATE TABLE IF NOT EXISTS order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    farmer_id INT NOT NULL,
    quantity INT NOT NULL,
    price_at_time DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    farmer_earnings DECIMAL(10,2) NOT NULL,
    platform_fee DECIMAL(10,2) NOT NULL,
    item_status ENUM('PENDING', 'PREPARING', 'READY', 'SHIPPED', 'DELIVERED', 'CANCELLED') DEFAULT 'PENDING',
    farmer_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (farmer_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_order_id (order_id),
    INDEX idx_product_id (product_id),
    INDEX idx_farmer_id (farmer_id),
    INDEX idx_item_status (item_status),
    UNIQUE KEY unique_order_product (order_id, product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL REVIEWS (Ulasan Produk)
-- ============================================
CREATE TABLE IF NOT EXISTS reviews (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    customer_id INT NOT NULL,
    order_item_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title VARCHAR(200),
    comment TEXT,
    is_verified BOOLEAN DEFAULT FALSE,
    is_helpful INT DEFAULT 0,
    is_reported BOOLEAN DEFAULT FALSE,
    admin_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (order_item_id) REFERENCES order_items(id) ON DELETE CASCADE,
    INDEX idx_product_id (product_id),
    INDEX idx_customer_id (customer_id),
    INDEX idx_rating (rating),
    INDEX idx_created_at (created_at),
    UNIQUE KEY unique_order_review (order_item_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL CART (Keranjang Belanja - Session based, tapi kita buat table untuk demo)
-- ============================================
CREATE TABLE IF NOT EXISTS cart_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_product_id (product_id),
    UNIQUE KEY unique_user_product (user_id, product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL WISHLIST (Daftar Keinginan)
-- ============================================
CREATE TABLE IF NOT EXISTS wishlist (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_product_id (product_id),
    UNIQUE KEY unique_user_product_wishlist (user_id, product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL NOTIFICATIONS (Notifikasi)
-- ============================================
CREATE TABLE IF NOT EXISTS notifications (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('ORDER', 'PRODUCT', 'SYSTEM', 'PROMOTION') DEFAULT 'SYSTEM',
    is_read BOOLEAN DEFAULT FALSE,
    related_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_is_read (is_read),
    INDEX idx_created_at (created_at),
    INDEX idx_type (type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL TRANSACTIONS (Transaksi Pembayaran)
-- ============================================
CREATE TABLE IF NOT EXISTS transactions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    transaction_number VARCHAR(50) UNIQUE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_channel VARCHAR(50),
    status ENUM('PENDING', 'SUCCESS', 'FAILED', 'EXPIRED') DEFAULT 'PENDING',
    payment_proof VARCHAR(255),
    admin_notes TEXT,
    paid_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    INDEX idx_order_id (order_id),
    INDEX idx_transaction_number (transaction_number),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL FARMER_STATISTICS (Statistik Petani)
-- ============================================
CREATE TABLE IF NOT EXISTS farmer_statistics (
    id INT PRIMARY KEY AUTO_INCREMENT,
    farmer_id INT NOT NULL,
    date DATE NOT NULL,
    total_products INT DEFAULT 0,
    total_orders INT DEFAULT 0,
    total_sales DECIMAL(15,2) DEFAULT 0,
    total_views INT DEFAULT 0,
    total_reviews INT DEFAULT 0,
    avg_rating DECIMAL(3,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (farmer_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_farmer_id (farmer_id),
    INDEX idx_date (date),
    UNIQUE KEY unique_farmer_date (farmer_id, date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABEL SETTINGS (Pengaturan Sistem)
-- ============================================
CREATE TABLE IF NOT EXISTS settings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    setting_type ENUM('STRING', 'NUMBER', 'BOOLEAN', 'JSON', 'ARRAY') DEFAULT 'STRING',
    category VARCHAR(50),
    description TEXT,
    is_public BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_setting_key (setting_key),
    INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- FUNCTIONS dan PROCEDURES
-- ============================================

-- Function untuk generate order number
DELIMITER //
CREATE FUNCTION generate_order_number() RETURNS VARCHAR(20)
BEGIN
    DECLARE prefix VARCHAR(2) DEFAULT 'FF';
    DECLARE year VARCHAR(2);
    DECLARE month VARCHAR(2);
    DECLARE sequence INT;
    DECLARE order_number VARCHAR(20);
    
    SET year = DATE_FORMAT(NOW(), '%y');
    SET month = DATE_FORMAT(NOW(), '%m');
    
    -- Get next sequence for today
    SELECT COALESCE(MAX(SUBSTRING(order_number, 9, 4)), 0) + 1 
    INTO sequence
    FROM orders 
    WHERE order_number LIKE CONCAT(prefix, year, month, '%');
    
    SET order_number = CONCAT(prefix, year, month, LPAD(sequence, 4, '0'));
    
    RETURN order_number;
END//
DELIMITER ;

-- Procedure untuk update product ratings
DELIMITER //
CREATE PROCEDURE update_product_rating(IN product_id_param INT)
BEGIN
    DECLARE avg_rating DECIMAL(3,2);
    DECLARE rating_count INT;
    
    SELECT AVG(rating), COUNT(*)
    INTO avg_rating, rating_count
    FROM reviews 
    WHERE product_id = product_id_param 
    AND is_reported = FALSE;
    
    UPDATE products 
    SET rating_avg = COALESCE(avg_rating, 0), 
        rating_count = COALESCE(rating_count, 0)
    WHERE id = product_id_param;
END//
DELIMITER ;

-- Trigger untuk update product sold count
DELIMITER //
CREATE TRIGGER after_order_item_insert
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products 
    SET sold_count = sold_count + NEW.quantity
    WHERE id = NEW.product_id;
END//
DELIMITER ;

-- Trigger untuk update farmer statistics
DELIMITER //
CREATE TRIGGER after_order_status_update
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF NEW.status = 'DELIVERED' AND OLD.status != 'DELIVERED' THEN
        -- Update farmer statistics for delivered orders
        UPDATE farmer_statistics fs
        JOIN order_items oi ON fs.farmer_id = oi.farmer_id
        SET fs.total_orders = fs.total_orders + 1,
            fs.total_sales = fs.total_sales + oi.farmer_earnings
        WHERE oi.order_id = NEW.id
        AND fs.date = DATE(NEW.delivered_at);
    END IF;
END//
DELIMITER ;

-- ============================================
-- VIEWS untuk reporting
-- ============================================

-- View untuk daily sales report
CREATE VIEW daily_sales_report AS
SELECT 
    DATE(o.order_date) as sales_date,
    COUNT(DISTINCT o.id) as total_orders,
    COUNT(oi.id) as total_items,
    SUM(o.final_amount) as total_sales,
    AVG(o.final_amount) as avg_order_value
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
WHERE o.status IN ('DELIVERED', 'SHIPPED')
GROUP BY DATE(o.order_date);

-- View untuk farmer performance
CREATE VIEW farmer_performance AS
SELECT 
    u.id as farmer_id,
    u.full_name as farmer_name,
    COUNT(DISTINCT p.id) as total_products,
    COUNT(DISTINCT oi.order_id) as total_orders,
    SUM(oi.farmer_earnings) as total_earnings,
    AVG(r.rating) as avg_rating,
    COUNT(r.id) as total_reviews
FROM users u
LEFT JOIN products p ON u.id = p.farmer_id
LEFT JOIN order_items oi ON u.id = oi.farmer_id
LEFT JOIN reviews r ON oi.id = r.order_item_id
WHERE u.role = 'FARMER'
GROUP BY u.id, u.full_name;

-- View untuk product popularity
CREATE VIEW product_popularity AS
SELECT 
    p.id as product_id,
    p.name as product_name,
    u.full_name as farmer_name,
    p.sold_count,
    p.view_count,
    p.rating_avg,
    p.rating_count,
    COUNT(DISTINCT w.id) as wishlist_count,
    (p.sold_count * 0.5 + p.view_count * 0.2 + p.rating_avg * 20 + p.rating_count * 0.3 + COUNT(DISTINCT w.id) * 0.5) as popularity_score
FROM products p
JOIN users u ON p.farmer_id = u.id
LEFT JOIN wishlist w ON p.id = w.product_id
WHERE p.is_active = TRUE
GROUP BY p.id, p.name, u.full_name, p.sold_count, p.view_count, p.rating_avg, p.rating_count;

-- ============================================
-- INITIAL DATA (Settings)
-- ============================================
INSERT INTO settings (setting_key, setting_value, setting_type, category, description, is_public) VALUES
('platform_name', 'FarmFresh Market', 'STRING', 'general', 'Nama platform e-commerce', TRUE),
('platform_email', 'support@farmfreshmarket.com', 'STRING', 'general', 'Email resmi platform', TRUE),
('platform_phone', '021-1234-5678', 'STRING', 'general', 'Telepon customer service', TRUE),
('platform_address', 'Jl. Pertanian No. 123, Jakarta', 'STRING', 'general', 'Alamat kantor', TRUE),
('shipping_fee_free_minimum', '50000', 'NUMBER', 'shipping', 'Minimum belanja untuk gratis ongkir', TRUE),
('platform_fee_percentage', '10', 'NUMBER', 'commission', 'Persentase fee platform dari penjualan', FALSE),
('cod_available', 'true', 'BOOLEAN', 'payment', 'Apakah COD tersedia', TRUE),
('min_order_amount', '10000', 'NUMBER', 'order', 'Minimum amount untuk checkout', TRUE),
('max_order_amount', '1000000', 'NUMBER', 'order', 'Maximum amount per order', TRUE),
('order_processing_time', '24', 'NUMBER', 'order', 'Waktu maksimal proses order (jam)', TRUE),
('refund_policy_days', '3', 'NUMBER', 'refund', 'Hari maksimal untuk refund setelah delivery', TRUE),
('auto_cancel_hours', '24', 'NUMBER', 'order', 'Jam sebelum order pending otomatis dibatalkan', FALSE),
('new_farmer_approval', 'true', 'BOOLEAN', 'farmer', 'Apakah petani baru butuh approval', FALSE),
('maintenance_mode', 'false', 'BOOLEAN', 'system', 'Mode maintenance website', TRUE);

-- Insert default categories
INSERT INTO categories (name, description, icon, color) VALUES
('SAYURAN', 'Sayuran segar langsung dari kebun', 'fas fa-carrot', '#27ae60'),
('BUAH', 'Buah-buahan segar hasil panen', 'fas fa-apple-alt', '#e74c3c'),
('BUMBU', 'Bumbu dapur fresh dan berkualitas', 'fas fa-pepper-hot', '#f39c12'),
('ORGANIK', 'Produk organik tanpa pestisida', 'fas fa-leaf', '#2ecc71'),
('HERBAL', 'Tanaman herbal untuk kesehatan', 'fas fa-spa', '#9b59b6'),
('BIJI-BIJIAN', 'Biji-bijian dan kacang-kacangan', 'fas fa-seedling', '#d35400'),
('MINUMAN', 'Minuman segar dan sehat', 'fas fa-wine-bottle', '#3498db'),
('LAINNYA', 'Produk pertanian lainnya', 'fas fa-ellipsis-h', '#95a5a6');

-- ============================================
-- COMMENTS untuk dokumentasi
-- ============================================
ALTER TABLE users COMMENT 'Tabel untuk menyimpan data pengguna (customer dan petani)';
ALTER TABLE products COMMENT 'Tabel untuk menyimpan data produk yang dijual';
ALTER TABLE orders COMMENT 'Tabel untuk menyimpan data pesanan';
ALTER TABLE order_items COMMENT 'Tabel untuk menyimpan item-item dalam pesanan';
ALTER TABLE reviews COMMENT 'Tabel untuk menyimpan ulasan produk dari customer';
ALTER TABLE categories COMMENT 'Tabel untuk kategori produk';
ALTER TABLE settings COMMENT 'Tabel untuk pengaturan sistem';

-- ============================================
-- END OF SCHEMA
-- ============================================
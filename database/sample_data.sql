-- =============================================
-- SAMPLE DATA FOR E-COMMERCE SLVETE
-- =============================================

USE ecommerce_svelte;

-- =============================================
-- 1. INSERT USERS
-- =============================================
INSERT INTO users (name, email, password, phone, role, is_active) VALUES
('Admin User', 'admin@admin.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '0123456789', 'admin', TRUE),
('Nguyễn Văn A', 'user@user.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '0987654321', 'user', TRUE),
('Trần Thị B', 'user2@user.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '0912345678', 'user', TRUE),
('Lê Văn C', 'user3@user.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '0934567890', 'user', TRUE);

-- =============================================
-- 2. INSERT ADDRESSES
-- =============================================
INSERT INTO addresses (user_id, full_name, phone, address_line1, city, district, ward, is_default) VALUES
(2, 'Nguyễn Văn A', '0987654321', '123 Đường ABC', 'TP.HCM', 'Quận 1', 'Phường Bến Nghé', TRUE),
(2, 'Nguyễn Văn A', '0987654321', '456 Đường XYZ', 'TP.HCM', 'Quận 3', 'Phường Võ Thị Sáu', FALSE),
(3, 'Trần Thị B', '0912345678', '789 Đường DEF', 'Hà Nội', 'Quận Ba Đình', 'Phường Phúc Xá', TRUE),
(4, 'Lê Văn C', '0934567890', '321 Đường GHI', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', TRUE);

-- =============================================
-- 3. INSERT CATEGORIES
-- =============================================
INSERT INTO categories (name, slug, description, sort_order, is_active) VALUES
('Điện thoại', 'dien-thoai', 'Điện thoại di động và phụ kiện', 1, TRUE),
('Laptop', 'laptop', 'Máy tính xách tay và phụ kiện', 2, TRUE),
('Tai nghe', 'tai-nghe', 'Tai nghe và âm thanh', 3, TRUE),
('Phụ kiện', 'phu-kien', 'Phụ kiện điện tử', 4, TRUE);

-- Sub-categories
INSERT INTO categories (name, slug, description, parent_id, sort_order, is_active) VALUES
('iPhone', 'iphone', 'Điện thoại iPhone', 1, 1, TRUE),
('Samsung', 'samsung', 'Điện thoại Samsung', 1, 2, TRUE),
('Xiaomi', 'xiaomi', 'Điện thoại Xiaomi', 1, 3, TRUE),
('MacBook', 'macbook', 'Laptop Apple MacBook', 2, 1, TRUE),
('Dell', 'dell', 'Laptop Dell', 2, 2, TRUE),
('Asus', 'asus', 'Laptop Asus', 2, 3, TRUE),
('AirPods', 'airpods', 'Tai nghe Apple AirPods', 3, 1, TRUE),
('Sony', 'sony', 'Tai nghe Sony', 3, 2, TRUE),
('Sạc', 'sac', 'Sạc và cáp', 4, 1, TRUE),
('Ốp lưng', 'op-lung', 'Ốp lưng điện thoại', 4, 2, TRUE);

-- =============================================
-- 4. INSERT PRODUCTS
-- =============================================
INSERT INTO products (name, slug, description, short_description, sku, price, compare_price, stock_quantity, category_id, brand, status, featured) VALUES
('iPhone 15 Pro 128GB', 'iphone-15-pro-128gb', 'iPhone 15 Pro với chip A17 Pro mạnh mẽ, camera 48MP chuyên nghiệp', 'iPhone 15 Pro 128GB - Titanium', 'IP15P128', 25000000, 27000000, 50, 5, 'Apple', 'active', TRUE),
('iPhone 15 Pro Max 256GB', 'iphone-15-pro-max-256gb', 'iPhone 15 Pro Max với màn hình 6.7 inch và camera zoom 5x', 'iPhone 15 Pro Max 256GB - Titanium', 'IP15PM256', 30000000, 32000000, 30, 5, 'Apple', 'active', TRUE),
('Samsung Galaxy S24 Ultra', 'samsung-galaxy-s24-ultra', 'Galaxy S24 Ultra với S Pen và camera 200MP', 'Galaxy S24 Ultra 256GB', 'SGS24U256', 28000000, 30000000, 25, 6, 'Samsung', 'active', TRUE),
('Samsung Galaxy S24', 'samsung-galaxy-s24', 'Galaxy S24 với thiết kế hiện đại và hiệu năng mạnh mẽ', 'Galaxy S24 128GB', 'SGS24128', 18000000, 20000000, 40, 6, 'Samsung', 'active', FALSE),
('Xiaomi 14 Pro', 'xiaomi-14-pro', 'Xiaomi 14 Pro với camera Leica và chip Snapdragon 8 Gen 3', 'Xiaomi 14 Pro 256GB', 'XM14P256', 15000000, 17000000, 35, 7, 'Xiaomi', 'active', FALSE),
('MacBook Air M2 13"', 'macbook-air-m2-13', 'MacBook Air với chip M2, màn hình 13.6 inch Liquid Retina', 'MacBook Air M2 13" 256GB', 'MBA13M2', 25000000, 27000000, 20, 8, 'Apple', 'active', TRUE),
('MacBook Pro M3 14"', 'macbook-pro-m3-14', 'MacBook Pro với chip M3, màn hình 14.2 inch Liquid Retina XDR', 'MacBook Pro M3 14" 512GB', 'MBP14M3', 35000000, 37000000, 15, 8, 'Apple', 'active', TRUE),
('Dell XPS 13', 'dell-xps-13', 'Dell XPS 13 với thiết kế cao cấp và hiệu năng mạnh mẽ', 'Dell XPS 13 512GB', 'DXPS13', 22000000, 24000000, 18, 9, 'Dell', 'active', FALSE),
('Asus ROG Zephyrus G14', 'asus-rog-zephyrus-g14', 'Laptop gaming Asus ROG với RTX 4060 và AMD Ryzen 9', 'Asus ROG Zephyrus G14 RTX4060', 'ARG14', 28000000, 30000000, 12, 10, 'Asus', 'active', FALSE),
('AirPods Pro 2', 'airpods-pro-2', 'AirPods Pro thế hệ 2 với chống ồn chủ động và không gian âm thanh', 'AirPods Pro 2nd Gen', 'APP2', 5500000, 6000000, 100, 11, 'Apple', 'active', TRUE),
('AirPods 3', 'airpods-3', 'AirPods thế hệ 3 với thiết kế mới và âm thanh chất lượng cao', 'AirPods 3rd Gen', 'AP3', 3500000, 4000000, 80, 11, 'Apple', 'active', FALSE),
('Sony WH-1000XM5', 'sony-wh-1000xm5', 'Tai nghe chống ồn Sony với công nghệ noise canceling tiên tiến', 'Sony WH-1000XM5', 'SWH1000XM5', 8000000, 8500000, 30, 12, 'Sony', 'active', FALSE),
('Cáp Lightning', 'cap-lightning', 'Cáp sạc Lightning 1m chính hãng Apple', 'Cáp Lightning 1m', 'CL1M', 500000, 600000, 200, 13, 'Apple', 'active', FALSE),
('Cáp USB-C', 'cap-usb-c', 'Cáp sạc USB-C 2m tốc độ cao', 'Cáp USB-C 2m', 'CUC2M', 300000, 400000, 150, 13, 'Generic', 'active', FALSE),
('Ốp lưng iPhone 15 Pro', 'op-lung-iphone-15-pro', 'Ốp lưng trong suốt cho iPhone 15 Pro', 'Ốp lưng iPhone 15 Pro', 'OLIP15P', 200000, 250000, 100, 14, 'Generic', 'active', FALSE);

-- =============================================
-- 5. INSERT PRODUCT IMAGES
-- =============================================
INSERT INTO product_images (product_id, image_url, alt_text, sort_order, is_primary) VALUES
-- iPhone 15 Pro
(1, '/images/products/iphone-15-pro-1.jpg', 'iPhone 15 Pro mặt trước', 1, TRUE),
(1, '/images/products/iphone-15-pro-2.jpg', 'iPhone 15 Pro mặt sau', 2, FALSE),
(1, '/images/products/iphone-15-pro-3.jpg', 'iPhone 15 Pro góc nghiêng', 3, FALSE),
-- iPhone 15 Pro Max
(2, '/images/products/iphone-15-pro-max-1.jpg', 'iPhone 15 Pro Max mặt trước', 1, TRUE),
(2, '/images/products/iphone-15-pro-max-2.jpg', 'iPhone 15 Pro Max mặt sau', 2, FALSE),
-- Samsung Galaxy S24 Ultra
(3, '/images/products/galaxy-s24-ultra-1.jpg', 'Galaxy S24 Ultra mặt trước', 1, TRUE),
(3, '/images/products/galaxy-s24-ultra-2.jpg', 'Galaxy S24 Ultra mặt sau', 2, FALSE),
-- MacBook Air M2
(6, '/images/products/macbook-air-m2-1.jpg', 'MacBook Air M2 mở', 1, TRUE),
(6, '/images/products/macbook-air-m2-2.jpg', 'MacBook Air M2 đóng', 2, FALSE),
-- AirPods Pro 2
(10, '/images/products/airpods-pro-2-1.jpg', 'AirPods Pro 2 hộp', 1, TRUE),
(10, '/images/products/airpods-pro-2-2.jpg', 'AirPods Pro 2 tai nghe', 2, FALSE);

-- =============================================
-- 6. INSERT PRODUCT ATTRIBUTES
-- =============================================
INSERT INTO product_attributes (product_id, attribute_name, attribute_value) VALUES
-- iPhone 15 Pro
(1, 'Màn hình', '6.1 inch Super Retina XDR'),
(1, 'Chip', 'A17 Pro'),
(1, 'Camera', '48MP chính + 12MP ultra wide + 12MP telephoto'),
(1, 'Pin', 'Lên đến 23 giờ video'),
(1, 'Màu sắc', 'Titanium tự nhiên'),
-- iPhone 15 Pro Max
(2, 'Màn hình', '6.7 inch Super Retina XDR'),
(2, 'Chip', 'A17 Pro'),
(2, 'Camera', '48MP chính + 12MP ultra wide + 12MP telephoto 5x zoom'),
(2, 'Pin', 'Lên đến 29 giờ video'),
(2, 'Màu sắc', 'Titanium tự nhiên'),
-- Samsung Galaxy S24 Ultra
(3, 'Màn hình', '6.8 inch Dynamic AMOLED 2X'),
(3, 'Chip', 'Snapdragon 8 Gen 3'),
(3, 'Camera', '200MP chính + 50MP periscope + 10MP telephoto + 12MP ultra wide'),
(3, 'Pin', '5000mAh'),
(3, 'Màu sắc', 'Titanium Black'),
-- MacBook Air M2
(6, 'Màn hình', '13.6 inch Liquid Retina'),
(6, 'Chip', 'Apple M2'),
(6, 'RAM', '8GB'),
(6, 'Ổ cứng', '256GB SSD'),
(6, 'Màu sắc', 'Midnight'),
-- AirPods Pro 2
(10, 'Chống ồn', 'Có'),
(10, 'Thời lượng pin', 'Lên đến 6 giờ'),
(10, 'Hộp sạc', 'MagSafe'),
(10, 'Kết nối', 'Bluetooth 5.3'),
(10, 'Màu sắc', 'Trắng');

-- =============================================
-- 7. INSERT CART ITEMS
-- =============================================
INSERT INTO cart_items (user_id, product_id, quantity) VALUES
(2, 1, 1), -- User 2 có iPhone 15 Pro trong giỏ
(2, 10, 2), -- User 2 có 2 AirPods Pro 2 trong giỏ
(3, 3, 1), -- User 3 có Galaxy S24 Ultra trong giỏ
(3, 6, 1); -- User 3 có MacBook Air M2 trong giỏ

-- =============================================
-- 8. INSERT ORDERS
-- =============================================
INSERT INTO orders (order_number, user_id, status, payment_status, payment_method, shipping_address, subtotal, shipping_fee, total_amount) VALUES
('ORD001', 2, 'delivered', 'paid', 'cod', '{"full_name":"Nguyễn Văn A","phone":"0987654321","address":"123 Đường ABC, Phường Bến Nghé, Quận 1, TP.HCM"}', 25000000, 0, 25000000),
('ORD002', 2, 'processing', 'paid', 'bank_transfer', '{"full_name":"Nguyễn Văn A","phone":"0987654321","address":"123 Đường ABC, Phường Bến Nghé, Quận 1, TP.HCM"}', 15000000, 0, 15000000),
('ORD003', 3, 'shipped', 'paid', 'cod', '{"full_name":"Trần Thị B","phone":"0912345678","address":"789 Đường DEF, Phường Phúc Xá, Quận Ba Đình, Hà Nội"}', 8000000, 0, 8000000),
('ORD004', 3, 'delivered', 'paid', 'credit_card', '{"full_name":"Trần Thị B","phone":"0912345678","address":"789 Đường DEF, Phường Phúc Xá, Quận Ba Đình, Hà Nội"}', 32000000, 0, 32000000),
('ORD005', 4, 'pending', 'pending', 'cod', '{"full_name":"Lê Văn C","phone":"0934567890","address":"321 Đường GHI, Phường Thạch Thang, Quận Hải Châu, Đà Nẵng"}', 5500000, 0, 5500000);

-- =============================================
-- 9. INSERT ORDER ITEMS
-- =============================================
INSERT INTO order_items (order_id, product_id, product_name, product_sku, quantity, unit_price, total_price) VALUES
-- Order ORD001
(1, 1, 'iPhone 15 Pro 128GB', 'IP15P128', 1, 25000000, 25000000),
-- Order ORD002
(2, 3, 'Samsung Galaxy S24 Ultra', 'SGS24U256', 1, 15000000, 15000000),
-- Order ORD003
(3, 10, 'AirPods Pro 2', 'APP2', 1, 8000000, 8000000),
-- Order ORD004
(4, 2, 'iPhone 15 Pro Max 256GB', 'IP15PM256', 1, 30000000, 30000000),
(4, 6, 'MacBook Air M2 13"', 'MBA13M2', 1, 2000000, 2000000),
-- Order ORD005
(5, 10, 'AirPods Pro 2', 'APP2', 1, 5500000, 5500000);

-- =============================================
-- 10. INSERT ORDER HISTORY
-- =============================================
INSERT INTO order_history (order_id, status, notes, created_by) VALUES
-- Order ORD001
(1, 'pending', 'Đơn hàng được tạo', 2),
(1, 'processing', 'Đơn hàng đang được xử lý', 1),
(1, 'shipped', 'Đơn hàng đã được giao cho đơn vị vận chuyển', 1),
(1, 'delivered', 'Đơn hàng đã giao thành công', 1),
-- Order ORD002
(2, 'pending', 'Đơn hàng được tạo', 2),
(2, 'processing', 'Đơn hàng đang được xử lý', 1),
-- Order ORD003
(3, 'pending', 'Đơn hàng được tạo', 3),
(3, 'processing', 'Đơn hàng đang được xử lý', 1),
(3, 'shipped', 'Đơn hàng đã được giao cho đơn vị vận chuyển', 1),
-- Order ORD004
(4, 'pending', 'Đơn hàng được tạo', 3),
(4, 'processing', 'Đơn hàng đang được xử lý', 1),
(4, 'shipped', 'Đơn hàng đã được giao cho đơn vị vận chuyển', 1),
(4, 'delivered', 'Đơn hàng đã giao thành công', 1),
-- Order ORD005
(5, 'pending', 'Đơn hàng được tạo', 4);

-- =============================================
-- 11. INSERT COUPONS
-- =============================================
INSERT INTO coupons (code, name, description, type, value, minimum_amount, usage_limit, is_active, starts_at, expires_at) VALUES
('WELCOME10', 'Giảm 10% cho khách hàng mới', 'Giảm 10% cho đơn hàng đầu tiên', 'percentage', 10.00, 1000000, 100, TRUE, '2024-01-01 00:00:00', '2024-12-31 23:59:59'),
('SAVE500K', 'Tiết kiệm 500K', 'Giảm 500,000 VNĐ cho đơn hàng từ 5 triệu', 'fixed_amount', 500000.00, 5000000, 50, TRUE, '2024-01-01 00:00:00', '2024-12-31 23:59:59'),
('NEWYEAR20', 'Năm mới 20%', 'Giảm 20% cho tất cả sản phẩm', 'percentage', 20.00, 2000000, 200, TRUE, '2024-01-01 00:00:00', '2024-02-29 23:59:59'),
('VIP15', 'Khách VIP 15%', 'Giảm 15% cho khách hàng VIP', 'percentage', 15.00, 3000000, 30, TRUE, '2024-01-01 00:00:00', '2024-12-31 23:59:59');

-- =============================================
-- 12. INSERT COUPON USAGES
-- =============================================
INSERT INTO coupon_usages (coupon_id, user_id, order_id, discount_amount) VALUES
(1, 2, 1, 2500000), -- User 2 dùng WELCOME10 cho order 1
(2, 3, 4, 500000),  -- User 3 dùng SAVE500K cho order 4
(3, 2, 2, 3000000); -- User 2 dùng NEWYEAR20 cho order 2

-- =============================================
-- 13. INSERT PRODUCT REVIEWS
-- =============================================
INSERT INTO product_reviews (product_id, user_id, order_id, rating, title, comment, is_verified, is_approved) VALUES
(1, 2, 1, 5, 'iPhone 15 Pro tuyệt vời!', 'Sản phẩm chất lượng cao, camera rất đẹp. Giao hàng nhanh chóng.', TRUE, TRUE),
(3, 3, 2, 4, 'Galaxy S24 Ultra tốt', 'Màn hình đẹp, hiệu năng mạnh. Chỉ hơi nặng một chút.', TRUE, TRUE),
(10, 2, 3, 5, 'AirPods Pro 2 xuất sắc', 'Chống ồn rất tốt, âm thanh chất lượng cao.', TRUE, TRUE),
(2, 3, 4, 5, 'iPhone 15 Pro Max hoàn hảo', 'Màn hình lớn, camera zoom 5x rất ấn tượng.', TRUE, TRUE);

-- =============================================
-- 14. INSERT WISHLISTS
-- =============================================
INSERT INTO wishlists (user_id, product_id) VALUES
(2, 2),  -- User 2 thích iPhone 15 Pro Max
(2, 6),  -- User 2 thích MacBook Air M2
(3, 1),  -- User 3 thích iPhone 15 Pro
(3, 7),  -- User 3 thích MacBook Pro M3
(4, 3),  -- User 4 thích Galaxy S24 Ultra
(4, 10); -- User 4 thích AirPods Pro 2

-- =============================================
-- 15. INSERT SETTINGS
-- =============================================
INSERT INTO settings (setting_key, setting_value, setting_type, description) VALUES
('site_name', 'E-commerce Svelte', 'string', 'Tên website'),
('site_description', 'Cửa hàng điện tử trực tuyến', 'string', 'Mô tả website'),
('currency', 'VND', 'string', 'Đơn vị tiền tệ'),
('tax_rate', '10', 'number', 'Thuế VAT (%)'),
('shipping_fee', '0', 'number', 'Phí vận chuyển mặc định'),
('free_shipping_threshold', '500000', 'number', 'Ngưỡng miễn phí ship'),
('max_cart_items', '10', 'number', 'Số sản phẩm tối đa trong giỏ'),
('order_auto_cancel_hours', '24', 'number', 'Tự động hủy đơn hàng sau (giờ)'),
('email_notifications', 'true', 'boolean', 'Bật thông báo email'),
('maintenance_mode', 'false', 'boolean', 'Chế độ bảo trì');

-- =============================================
-- 16. INSERT ACTIVITY LOGS
-- =============================================
INSERT INTO activity_logs (user_id, action, entity_type, entity_id, ip_address, created_at) VALUES
(1, 'login', 'user', 1, '127.0.0.1', '2024-01-20 09:00:00'),
(2, 'register', 'user', 2, '127.0.0.1', '2024-01-20 10:00:00'),
(2, 'add_to_cart', 'product', 1, '127.0.0.1', '2024-01-20 10:30:00'),
(2, 'place_order', 'order', 1, '127.0.0.1', '2024-01-20 11:00:00'),
(1, 'update_order_status', 'order', 1, '127.0.0.1', '2024-01-20 11:30:00'),
(3, 'register', 'user', 3, '127.0.0.1', '2024-01-21 09:00:00'),
(3, 'add_to_cart', 'product', 3, '127.0.0.1', '2024-01-21 10:00:00'),
(3, 'place_order', 'order', 3, '127.0.0.1', '2024-01-21 11:00:00');

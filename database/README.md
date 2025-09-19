# Database Design cho E-commerce Svelte

## Tổng quan
Database được thiết kế để hỗ trợ đầy đủ các tính năng của ứng dụng E-commerce Svelte, bao gồm quản lý sản phẩm, đơn hàng, người dùng, và các tính năng nâng cao.

## Cấu trúc Database

### 1. Bảng chính

#### 👥 **users** - Quản lý người dùng
- Lưu trữ thông tin admin và khách hàng
- Hỗ trợ phân quyền (admin/user)
- Bảo mật với password hash

#### 🏠 **addresses** - Địa chỉ giao hàng
- Một user có thể có nhiều địa chỉ
- Hỗ trợ địa chỉ mặc định
- Lưu trữ đầy đủ thông tin giao hàng

#### 📦 **categories** - Danh mục sản phẩm
- Hỗ trợ danh mục con (parent-child)
- SEO-friendly với slug
- Sắp xếp linh hoạt

#### 🛍️ **products** - Sản phẩm
- Thông tin chi tiết sản phẩm
- Quản lý kho hàng
- SEO và meta data
- Hỗ trợ tìm kiếm full-text

#### 🖼️ **product_images** - Hình ảnh sản phẩm
- Một sản phẩm có thể có nhiều hình
- Hỗ trợ hình ảnh chính
- Sắp xếp thứ tự hiển thị

#### ⚙️ **product_attributes** - Thuộc tính sản phẩm
- Lưu trữ thông số kỹ thuật
- Linh hoạt với key-value pairs

### 2. Bảng giao dịch

#### 🛒 **cart_items** - Giỏ hàng
- Lưu trữ sản phẩm trong giỏ
- Hỗ trợ nhiều user đồng thời

#### 📋 **orders** - Đơn hàng
- Thông tin đơn hàng chính
- Trạng thái và thanh toán
- Địa chỉ giao hàng dạng JSON

#### 📝 **order_items** - Chi tiết đơn hàng
- Sản phẩm trong đơn hàng
- Lưu snapshot giá tại thời điểm đặt hàng

#### 📊 **order_history** - Lịch sử đơn hàng
- Theo dõi thay đổi trạng thái
- Audit trail cho admin

### 3. Bảng marketing

#### 🎫 **coupons** - Mã giảm giá
- Hỗ trợ % và số tiền cố định
- Giới hạn sử dụng và thời gian

#### 💰 **coupon_usages** - Lịch sử sử dụng coupon
- Theo dõi việc sử dụng mã giảm giá

### 4. Bảng tương tác

#### ⭐ **product_reviews** - Đánh giá sản phẩm
- Rating 1-5 sao
- Comment và review
- Xác thực mua hàng

#### ❤️ **wishlists** - Danh sách yêu thích
- Sản phẩm user quan tâm

### 5. Bảng hệ thống

#### ⚙️ **settings** - Cài đặt hệ thống
- Cấu hình linh hoạt
- Hỗ trợ nhiều kiểu dữ liệu

#### 📋 **activity_logs** - Log hoạt động
- Audit trail toàn hệ thống
- Theo dõi thay đổi dữ liệu

## Relationships

```
users (1) ──→ (n) addresses
users (1) ──→ (n) cart_items
users (1) ──→ (n) orders
users (1) ──→ (n) product_reviews
users (1) ──→ (n) wishlists

categories (1) ──→ (n) products
categories (1) ──→ (n) categories (parent-child)

products (1) ──→ (n) product_images
products (1) ──→ (n) product_attributes
products (1) ──→ (n) cart_items
products (1) ──→ (n) order_items
products (1) ──→ (n) product_reviews
products (1) ──→ (n) wishlists

orders (1) ──→ (n) order_items
orders (1) ──→ (n) order_history
orders (1) ──→ (n) coupon_usages
```

## Indexes quan trọng

### Performance Indexes
- `idx_email` trên users.email
- `idx_slug` trên products.slug và categories.slug
- `idx_user_id` trên các bảng liên quan đến user
- `idx_product_id` trên các bảng liên quan đến product
- `idx_status` trên orders.status
- `idx_created_at` trên các bảng có timestamp

### Search Indexes
- `FULLTEXT` trên products (name, description, short_description)
- `idx_search` cho tìm kiếm sản phẩm

## Sample Data

File `sample_data.sql` chứa:
- ✅ 4 users (1 admin, 3 customers)
- ✅ 4 địa chỉ giao hàng
- ✅ 10 danh mục sản phẩm (có sub-categories)
- ✅ 15 sản phẩm đa dạng
- ✅ Hình ảnh và thuộc tính sản phẩm
- ✅ 5 đơn hàng với các trạng thái khác nhau
- ✅ 4 mã giảm giá
- ✅ Đánh giá sản phẩm
- ✅ Wishlist items
- ✅ Cài đặt hệ thống
- ✅ Activity logs

## Cách sử dụng

### 1. Tạo database
```sql
mysql -u root -p < schema.sql
```

### 2. Import sample data
```sql
mysql -u root -p < sample_data.sql
```

### 3. Kết nối từ ứng dụng
```javascript
// Cấu hình database
const dbConfig = {
  host: 'localhost',
  user: 'root',
  password: 'your_password',
  database: 'ecommerce_svelte',
  charset: 'utf8mb4'
};
```

## Tối ưu hóa

### 1. Query Optimization
- Sử dụng indexes phù hợp
- Tránh SELECT * không cần thiết
- Sử dụng LIMIT cho phân trang

### 2. Caching
- Cache danh mục sản phẩm
- Cache thông tin sản phẩm phổ biến
- Cache kết quả tìm kiếm

### 3. Backup
- Backup định kỳ database
- Lưu trữ backup ở nhiều nơi
- Test restore thường xuyên

## Mở rộng trong tương lai

### 1. Multi-vendor
- Thêm bảng `vendors`
- Liên kết products với vendors
- Quản lý commission

### 2. Inventory Management
- Bảng `inventory_transactions`
- Theo dõi nhập/xuất kho
- Cảnh báo hết hàng

### 3. Analytics
- Bảng `page_views`
- Bảng `user_behavior`
- Dashboard thống kê

### 4. Multi-language
- Bảng `translations`
- Hỗ trợ đa ngôn ngữ
- SEO đa quốc gia

## Bảo mật

### 1. Data Protection
- Mã hóa password với bcrypt
- Hash sensitive data
- Backup encryption

### 2. Access Control
- Phân quyền chi tiết
- API rate limiting
- SQL injection prevention

### 3. Compliance
- GDPR compliance
- Data retention policies
- User consent tracking

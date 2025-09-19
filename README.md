# E-commerce Svelte

Dự án E-commerce được xây dựng bằng Svelte với cấu trúc màn hình đầy đủ cho cả Admin và User.

## Cấu trúc màn hình

### Màn hình chung
- **Đăng ký/Đăng nhập**: Màn hình chung cho cả admin và user với phân quyền tự động

### Role Admin
- **Dashboard**: Hiển thị 4 thống kê chính (tổng người dùng, đơn hàng, sản phẩm, doanh thu)
- **Thanh điều hướng** gồm 6 mục:
  - Dashboard (màn chính)
  - Thông tin cá nhân
  - Quản lý user
  - Quản lý đơn hàng
  - Quản lý category
  - Quản lý sản phẩm

### Role User (Client)
- **Dashboard**: Hiển thị danh sách sản phẩm để mua sắm
- **Thanh điều hướng** gồm 4 mục:
  - Dashboard (trang chủ sản phẩm)
  - Thông tin cá nhân
  - Giỏ hàng
  - Đơn hàng

## Tính năng chính

### Admin
- ✅ Quản lý thông tin cá nhân
- ✅ Quản lý người dùng (thêm, sửa, xóa, thay đổi trạng thái)
- ✅ Quản lý đơn hàng (xem, cập nhật trạng thái)
- ✅ Quản lý danh mục sản phẩm
- ✅ Quản lý sản phẩm (thêm, sửa, xóa, quản lý tồn kho)
- ✅ Dashboard với thống kê tổng quan

### User
- ✅ Duyệt và tìm kiếm sản phẩm
- ✅ Xem chi tiết sản phẩm
- ✅ Thêm sản phẩm vào giỏ hàng
- ✅ Quản lý giỏ hàng
- ✅ Xem lịch sử đơn hàng
- ✅ Quản lý thông tin cá nhân

## Cài đặt và chạy

1. **Cài đặt dependencies:**
```bash
npm install
```

2. **Chạy dự án ở chế độ development:**
```bash
npm run dev
```

3. **Build dự án:**
```bash
npm run build
```

4. **Chạy dự án production:**
```bash
npm start
```

## Tài khoản demo

### Admin
- **Email**: admin@admin.com
- **Mật khẩu**: admin123

### User
- **Email**: user@user.com
- **Mật khẩu**: user123

## Cấu trúc thư mục

```
src/
├── components/
│   ├── AuthScreen.svelte          # Màn hình đăng nhập/đăng ký
│   ├── admin/
│   │   ├── AdminDashboard.svelte  # Dashboard admin chính
│   │   ├── AdminNavigation.svelte # Thanh điều hướng admin
│   │   ├── AdminStats.svelte      # Thống kê admin
│   │   ├── ProfileManagement.svelte # Quản lý profile admin
│   │   ├── UserManagement.svelte  # Quản lý người dùng
│   │   ├── OrderManagement.svelte # Quản lý đơn hàng
│   │   ├── CategoryManagement.svelte # Quản lý danh mục
│   │   └── ProductManagement.svelte # Quản lý sản phẩm
│   └── user/
│       ├── UserDashboard.svelte   # Dashboard user chính
│       ├── UserNavigation.svelte  # Thanh điều hướng user
│       ├── ProductList.svelte     # Danh sách sản phẩm
│       ├── UserProfile.svelte     # Profile user
│       ├── ShoppingCart.svelte    # Giỏ hàng
│       ├── OrderList.svelte       # Danh sách đơn hàng
│       ├── ProductDetail.svelte   # Chi tiết sản phẩm
│       └── OrderDetail.svelte     # Chi tiết đơn hàng
├── App.svelte                     # Component chính
└── main.js                        # Entry point
```

## Công nghệ sử dụng

- **Svelte**: Framework JavaScript
- **CSS**: Styling với CSS thuần
- **Rollup**: Build tool
- **Page.js**: Client-side routing (có thể thêm sau)

## Tính năng nổi bật

- 🎨 **UI/UX hiện đại**: Thiết kế responsive, đẹp mắt
- 🔐 **Phân quyền**: Tự động phân quyền admin/user
- 📱 **Responsive**: Tương thích mọi thiết bị
- ⚡ **Performance**: Tối ưu tốc độ với Svelte
- 🛒 **E-commerce đầy đủ**: Đầy đủ tính năng mua sắm online
- 📊 **Dashboard**: Thống kê chi tiết cho admin
- 🎯 **User-friendly**: Giao diện thân thiện với người dùng

## Hướng dẫn sử dụng

1. **Đăng nhập**: Sử dụng tài khoản demo để trải nghiệm
2. **Admin**: Quản lý toàn bộ hệ thống từ dashboard
3. **User**: Mua sắm và quản lý đơn hàng
4. **Responsive**: Sử dụng trên mobile, tablet, desktop

## Phát triển thêm

Dự án có thể được mở rộng thêm:
- Kết nối API thực
- Thanh toán online
- Quản lý kho hàng
- Báo cáo chi tiết
- Push notifications
- Multi-language support


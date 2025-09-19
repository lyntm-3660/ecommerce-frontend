<script>
	import { onMount } from 'svelte';
	import adminApiService from '../../services/adminApi.js';
	
	let orders = [];
	let isLoading = true;
	let searchTerm = '';
	let selectedStatus = 'all';
	let selectedDateRange = 'all';
	let error = '';
	
	onMount(() => {
		loadOrders();
	});
	
	async function loadOrders() {
		try {
			isLoading = true;
			error = '';
			
			const params = {};
			if (searchTerm) params.search = searchTerm;
			if (selectedStatus !== 'all') params.status = selectedStatus;
			if (selectedDateRange !== 'all') params.dateRange = selectedDateRange;
			
			const response = await adminApiService.getOrders(params);
			console.log('Orders API response:', response);
			
			// Handle API response structure - API returns array directly
			if (Array.isArray(response)) {
				orders = response;
			} else if (response.success && response.data) {
				orders = Array.isArray(response.data) ? response.data : response.data.orders || [];
			} else {
				orders = [];
			}
			
			console.log('Loaded orders:', orders);
			if (orders.length > 0) {
				console.log('First order structure:', orders[0]);
				console.log('First order keys:', Object.keys(orders[0]));
				if (orders[0].items) {
					console.log('First order items:', orders[0].items);
					if (orders[0].items.length > 0) {
						console.log('First item structure:', orders[0].items[0]);
						console.log('First item keys:', Object.keys(orders[0].items[0]));
					}
				}
			}
		} catch (err) {
			console.error('Failed to load orders:', err);
			error = 'Không thể tải danh sách đơn hàng. Vui lòng thử lại sau.';
			
			// Fallback to mock data for development
			orders = [
				{
					id: 'ORD001',
					customerName: 'Nguyễn Văn An',
					customerEmail: 'nguyenvanan@email.com',
					customerPhone: '0123456789',
					total: 500000,
					status: 'pending',
					createdAt: '2024-01-20',
					shippingAddress: '123 Đường ABC, Quận 1, TP.HCM',
					items: [
						{ name: 'Áo thun nam cổ tròn cotton', quantity: 2, price: 250000, image: '/images/products/p_img1.png', category: 'Nam' }
					]
				},
				{
					id: 'ORD002',
					customerName: 'Trần Thị Bình',
					customerEmail: 'tranthibinh@email.com',
					customerPhone: '0987654321',
					total: 700000,
					status: 'processing',
					createdAt: '2024-01-19',
					shippingAddress: '456 Đường XYZ, Quận 2, TP.HCM',
					items: [
						{ name: 'Quần jean nam ống thẳng', quantity: 1, price: 450000, image: '/images/products/p_img3.png', category: 'Nam' },
						{ name: 'Áo sơ mi nam dài tay', quantity: 1, price: 250000, image: '/images/products/p_img5.png', category: 'Nam' }
					]
				},
				{
					id: 'ORD003',
					customerName: 'Lê Văn Cường',
					customerEmail: 'levancuong@email.com',
					customerPhone: '0369258147',
					total: 380000,
					status: 'shipped',
					createdAt: '2024-01-18',
					shippingAddress: '789 Đường DEF, Quận 3, TP.HCM',
					items: [
						{ name: 'Váy nữ dài tay cổ chữ V', quantity: 1, price: 380000, image: '/images/products/p_img4.png', category: 'Nữ' }
					]
				},
				{
					id: 'ORD004',
					customerName: 'Phạm Thị Dung',
					customerEmail: 'phamthidung@email.com',
					customerPhone: '0912345678',
					total: 560000,
					status: 'delivered',
					createdAt: '2024-01-17',
					shippingAddress: '321 Đường GHI, Quận 4, TP.HCM',
					items: [
						{ name: 'Đầm nữ ngắn tay cổ tròn', quantity: 2, price: 280000, image: '/images/products/p_img6.png', category: 'Nữ' }
					]
				},
				{
					id: 'ORD005',
					customerName: 'Hoàng Văn Em',
					customerEmail: 'hoangvanem@email.com',
					customerPhone: '0945678901',
					total: 1250000,
					status: 'delivered',
					createdAt: '2024-01-16',
					shippingAddress: '654 Đường JKL, Quận 5, TP.HCM',
					items: [
						{ name: 'Áo thun nam cổ tròn cotton', quantity: 3, price: 250000, image: '/images/products/p_img2.png', category: 'Nam' },
						{ name: 'Quần jean nam ống thẳng', quantity: 2, price: 450000, image: '/images/products/p_img3.png', category: 'Nam' }
					]
				},
				{
					id: 'ORD006',
					customerName: 'Vũ Thị Phương',
					customerEmail: 'vuthiphuong@email.com',
					customerPhone: '0978901234',
					total: 320000,
					status: 'cancelled',
					createdAt: '2024-01-15',
					shippingAddress: '987 Đường MNO, Quận 6, TP.HCM',
					items: [
						{ name: 'Áo sơ mi nam dài tay', quantity: 1, price: 320000, image: '/images/products/p_img5.png', category: 'Nam' }
					]
				}
			];
		} finally {
			isLoading = false;
		}
	}
	
	$: filteredOrders = orders.filter(order => {
		const orderId = String(order.id || order.orderNumber || '');
		const customerName = order.customerName || '';
		const customerEmail = order.customerEmail || '';
		
		const matchesSearch = orderId.toLowerCase().includes(searchTerm.toLowerCase()) ||
							customerName.toLowerCase().includes(searchTerm.toLowerCase()) ||
							customerEmail.toLowerCase().includes(searchTerm.toLowerCase());
		const matchesStatus = selectedStatus === 'all' || order.status === selectedStatus;
		return matchesSearch && matchesStatus;
	});
	
	async function updateOrderStatus(orderId, newStatus) {
		try {
			console.log('Updating order status:', { orderId, newStatus });
			await adminApiService.updateOrder(orderId, { status: newStatus });
			const order = orders.find(o => o.id === orderId);
			if (order) {
				order.status = newStatus;
				orders = [...orders];
			}
			console.log('Order status updated successfully');
		} catch (err) {
			console.error('Failed to update order status:', err);
			alert('Không thể cập nhật trạng thái đơn hàng. Vui lòng thử lại sau.');
		}
	}
	
	function getStatusLabel(status) {
		const statusMap = {
			pending: 'Chờ xử lý',
			confirmed: 'Đã xác nhận',
			shipping: 'Đang giao hàng',
			delivered: 'Hoàn thành',
			cancelled: 'Đã hủy'
		};
		return statusMap[status] || status;
	}
	
	function getStatusClass(status) {
		const classMap = {
			pending: 'status-pending',
			confirmed: 'status-confirmed',
			shipping: 'status-shipping',
			delivered: 'status-delivered',
			cancelled: 'status-cancelled'
		};
		return classMap[status] || '';
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
</script>

<div class="order-management">
	<header class="page-header">
		<h1>Quản lý đơn hàng</h1>
		<p>Xem và xử lý các đơn hàng</p>
	</header>
	
	<div class="management-toolbar">
		<div class="search-filters">
			<div class="search-box">
				<input
					type="text"
					placeholder="Tìm kiếm theo ID, tên khách hàng..."
					bind:value={searchTerm}
					class="form-input"
				/>
			</div>
			
			<select bind:value={selectedStatus} class="form-input">
				<option value="all">Tất cả trạng thái</option>
				<option value="pending">Chờ xử lý</option>
				<option value="processing">Đang xử lý</option>
				<option value="shipped">Đã giao hàng</option>
				<option value="delivered">Hoàn thành</option>
				<option value="cancelled">Đã hủy</option>
			</select>
			
			<select bind:value={selectedDateRange} class="form-input">
				<option value="all">Tất cả thời gian</option>
				<option value="today">Hôm nay</option>
				<option value="week">Tuần này</option>
				<option value="month">Tháng này</option>
			</select>
		</div>
	</div>
	
	{#if error}
		<div class="error-message">
			<p>⚠️ {error}</p>
			<button class="btn btn-primary" on:click={loadOrders}>Thử lại</button>
		</div>
	{/if}
	
	{#if isLoading}
		<div class="loading">
			<div class="loading-spinner"></div>
			<p>Đang tải danh sách đơn hàng...</p>
		</div>
	{:else}
		<div class="orders-grid">
			{#each filteredOrders as order}
				<div class="order-card">
					<div class="order-header">
						<div class="order-info">
							<h3>Đơn hàng #{order.orderNumber || order.id}</h3>
							<p class="order-date">{order.createdAt}</p>
						</div>
						<div class="order-status">
							<span class="status-badge" class:status-pending={order.status === 'pending'} 
								  class:status-processing={order.status === 'processing'}
								  class:status-shipped={order.status === 'shipped'}
								  class:status-delivered={order.status === 'delivered'}
								  class:status-cancelled={order.status === 'cancelled'}>
								{getStatusLabel(order.status)}
							</span>
						</div>
					</div>
					
					<div class="order-customer">
						<p><strong>Khách hàng:</strong> {order.customerName}</p>
						<p><strong>Email:</strong> {order.customerEmail}</p>
						<p><strong>Địa chỉ:</strong> {order.shippingAddress ? 
							(typeof order.shippingAddress === 'string' ? 
								order.shippingAddress : 
								`${order.shippingAddress.address || ''}, ${order.shippingAddress.district || ''}, ${order.shippingAddress.city || ''}`.replace(/^,\s*|,\s*$/g, '')) 
							: 'N/A'}</p>
						<p><strong>Phương thức thanh toán:</strong> {order.paymentMethod}</p>
					</div>
					
					<div class="order-items">
						<h4>Sản phẩm:</h4>
						{#if order.items && order.items.length > 0}
							{#each order.items as item}
								<div class="order-item">
									<div class="item-image">
										<img src={item.image || 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMTAwIiBoZWlnaHQ9IjEwMCIgdmlld0JveD0iMCAwIDEwMCAxMDAiIGZpbGw9Im5vbmUiIHhtbG5zPSJodHRwOi8vd3d3LnczLm9yZy8yMDAwL3N2ZyI+CjxyZWN0IHdpZHRoPSIxMDAiIGhlaWdodD0iMTAwIiBmaWxsPSIjRjNGNEY2Ii8+CjxwYXRoIGQ9Ik01MCAzNUw2NSA1MEg1NVY2NUg0NVY1MEgzNUw1MCAzNVoiIGZpbGw9IiM5Q0EzQUYiLz4KPC9zdmc+'} alt={item.name || 'Sản phẩm'} />
									</div>
									<div class="item-details">
										<span class="item-name">{item.name || item.productName || 'Tên sản phẩm không xác định'}</span>
										<div class="item-meta">
											<span class="item-quantity">x{item.quantity || 1}</span>
											<span class="item-price">{formatCurrency(item.price || item.productPrice || 0)}</span>
										</div>
									</div>
								</div>
							{/each}
						{:else}
							<p>Không có sản phẩm nào</p>
						{/if}
					</div>
					
					<div class="order-total">
						<p><strong>Tổng cộng: {formatCurrency(order.totalAmount)}</strong></p>
					</div>
					
					<div class="order-actions">
						{#if order.status === 'pending'}
							<button class="btn btn-primary btn-sm" on:click={() => updateOrderStatus(order.id, 'confirmed')}>
								Xác nhận
							</button>
						{:else if order.status === 'confirmed'}
							<button class="btn btn-primary btn-sm" on:click={() => updateOrderStatus(order.id, 'shipping')}>
								Giao hàng
							</button>
						{:else if order.status === 'shipping'}
							<button class="btn btn-primary btn-sm" on:click={() => updateOrderStatus(order.id, 'delivered')}>
								Hoàn thành
							</button>
						{/if}
						
						{#if order.status !== 'delivered' && order.status !== 'cancelled'}
							<button class="btn btn-danger btn-sm" on:click={() => updateOrderStatus(order.id, 'cancelled')}>
								Hủy đơn
							</button>
						{/if}
						
						<button class="btn btn-secondary btn-sm">
							Chi tiết
						</button>
					</div>
				</div>
			{/each}
		</div>
	{/if}
</div>

<style>
	.order-management {
		max-width: 1200px;
		margin: 0 auto;
	}
	
	.page-header {
		margin-bottom: 2rem;
	}
	
	.page-header h1 {
		font-size: 2rem;
		color: #1f2937;
		margin-bottom: 0.5rem;
	}
	
	.page-header p {
		color: #6b7280;
	}
	
	.management-toolbar {
		margin-bottom: 2rem;
	}
	
	.search-filters {
		display: flex;
		gap: 1rem;
		align-items: center;
		flex-wrap: wrap;
	}
	
	.search-box {
		flex: 1;
		min-width: 300px;
	}
	
	.orders-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(400px, 1fr));
		gap: 1.5rem;
	}
	
	.order-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
		border: 1px solid #e5e7eb;
	}
	
	.order-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1rem;
		padding-bottom: 1rem;
		border-bottom: 1px solid #e5e7eb;
	}
	
	.order-info h3 {
		margin: 0 0 0.25rem 0;
		color: #1f2937;
		font-size: 1.1rem;
	}
	
	.order-date {
		margin: 0;
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.status-badge {
		padding: 0.25rem 0.75rem;
		border-radius: 12px;
		font-size: 0.8rem;
		font-weight: 500;
	}
	
	.status-pending {
		background: #fef3c7;
		color: #92400e;
	}
	
	.status-processing {
		background: #dbeafe;
		color: #1e40af;
	}
	
	.status-shipped {
		background: #e0e7ff;
		color: #3730a3;
	}
	
	.status-delivered {
		background: #d1fae5;
		color: #065f46;
	}
	
	.status-cancelled {
		background: #fee2e2;
		color: #dc2626;
	}
	
	.order-customer {
		margin-bottom: 1rem;
	}
	
	.order-customer p {
		margin: 0.25rem 0;
		color: #374151;
		font-size: 0.9rem;
	}
	
	.order-items {
		margin-bottom: 1rem;
	}
	
	.order-items h4 {
		margin: 0 0 0.5rem 0;
		color: #1f2937;
		font-size: 0.9rem;
	}
	
	.order-item {
		display: flex;
		align-items: center;
		padding: 0.75rem 0;
		border-bottom: 1px solid #f3f4f6;
		gap: 0.75rem;
	}
	
	.order-item:last-child {
		border-bottom: none;
	}
	
	.item-image {
		width: 50px;
		height: 50px;
		border-radius: 6px;
		overflow: hidden;
		flex-shrink: 0;
	}
	
	.item-image img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}
	
	.item-details {
		flex: 1;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}
	
	.item-name {
		color: #374151;
		font-size: 0.9rem;
		font-weight: 500;
	}
	
	.item-meta {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}
	
	.item-quantity {
		color: #6b7280;
		font-size: 0.8rem;
	}
	
	.item-price {
		color: #1f2937;
		font-weight: 600;
		font-size: 0.9rem;
	}
	
	.order-total {
		margin-bottom: 1rem;
		padding-top: 1rem;
		border-top: 1px solid #e5e7eb;
	}
	
	.order-total p {
		margin: 0;
		color: #1f2937;
		font-size: 1.1rem;
	}
	
	.order-actions {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}
	
	.btn-sm {
		padding: 0.375rem 0.75rem;
		font-size: 0.8rem;
	}
	
	.loading {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		padding: 4rem 2rem;
	}
	
	.loading-spinner {
		width: 40px;
		height: 40px;
		border: 4px solid #e5e7eb;
		border-top: 4px solid #2563eb;
		border-radius: 50%;
		animation: spin 1s linear infinite;
		margin-bottom: 1rem;
	}
	
	@keyframes spin {
		0% { transform: rotate(0deg); }
		100% { transform: rotate(360deg); }
	}
	
	@media (max-width: 768px) {
		.search-filters {
			flex-direction: column;
		}
		
		.search-box {
			min-width: auto;
		}
		
		.orders-grid {
			grid-template-columns: 1fr;
		}
		
		.order-header {
			flex-direction: column;
			gap: 0.5rem;
		}
		
		.order-actions {
			justify-content: stretch;
		}
		
		.btn-sm {
			flex: 1;
		}
	}
</style>

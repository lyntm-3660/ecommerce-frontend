<script>
	import { onMount, createEventDispatcher } from 'svelte';
	import { apiService } from '../../services/api.js';
	
	const dispatch = createEventDispatcher();
	
	let orders = [];
	let isLoading = true;
	let selectedStatus = 'all';
	let error = null;
	
	onMount(() => {
		loadOrders();
	});
	
	async function loadOrders() {
		try {
			isLoading = true;
			error = null;
			
			console.log('Loading orders from API...');
			const response = await apiService.getOrders();
			console.log('Orders API response:', response);
			console.log('Orders API response.data:', response.data);
			console.log('Orders API response.data type:', typeof response.data);
			
			// Handle different response structures
			if (Array.isArray(response)) {
				orders = response;
			} else if (response.data) {
				orders = response.data.orders || response.data;
			} else {
				orders = [];
			}
			
			// Ensure orders is an array
			if (!Array.isArray(orders)) {
				console.error('Orders is not an array:', orders);
				orders = [];
			}
			
			console.log('Loaded orders:', orders);
			console.log('First order structure:', orders[0]);
			console.log('First order items:', orders[0]?.items);
			console.log('First order item structure:', orders[0]?.items?.[0]);
			console.log('Orders count:', orders.length);
			isLoading = false;
		} catch (err) {
			console.error('Failed to load orders:', err);
			error = err.message || 'Không thể tải danh sách đơn hàng';
			isLoading = false;
			
			// Fallback to mock data for development
			console.log('Using fallback mock data...');
			orders = [
				{
					id: 'ORD001',
					total: 2500000,
					status: 'pending',
					createdAt: '2024-01-20',
					items: [
						{ name: 'iPhone 15 Pro', quantity: 1, price: 2500000 }
					]
				},
				{
					id: 'ORD002',
					total: 1500000,
					status: 'processing',
					createdAt: '2024-01-19',
					items: [
						{ name: 'Samsung Galaxy S24', quantity: 1, price: 1500000 }
					]
				},
				{
					id: 'ORD003',
					total: 800000,
					status: 'shipped',
					createdAt: '2024-01-18',
					items: [
						{ name: 'AirPods Pro', quantity: 1, price: 800000 }
					]
				},
				{
					id: 'ORD004',
					total: 3200000,
					status: 'delivered',
					createdAt: '2024-01-17',
					items: [
						{ name: 'MacBook Air M2', quantity: 1, price: 3200000 }
					]
				}
			];
		}
	}
	
	$: filteredOrders = selectedStatus === 'all' 
		? orders 
		: orders.filter(order => order.status === selectedStatus);
	
	function viewOrder(order) {
		dispatch('viewOrder', order);
	}

	async function cancelOrder(order) {
		if (!confirm(`Bạn có chắc chắn muốn hủy đơn hàng #${order.id}?`)) {
			return;
		}

		try {
			console.log('Cancelling order:', order.id);
			await apiService.cancelOrder(order.id);
			
			// Update order status locally
			order.status = 'cancelled';
			orders = [...orders]; // Trigger reactivity
			
			console.log('Order cancelled successfully');
		} catch (error) {
			console.error('Failed to cancel order:', error);
			alert('Không thể hủy đơn hàng. Vui lòng thử lại sau.');
		}
	}

	function buyAgain(order) {
		// Dispatch event to add all items from this order to cart
		dispatch('buyAgain', order);
	}
	
	function getStatusLabel(status) {
		const statusMap = {
			pending: 'Chờ xử lý',
			processing: 'Đang xử lý',
			shipped: 'Đã giao hàng',
			delivered: 'Hoàn thành',
			cancelled: 'Đã hủy'
		};
		return statusMap[status] || status;
	}
	
	function getStatusClass(status) {
		const classMap = {
			pending: 'status-pending',
			processing: 'status-processing',
			shipped: 'status-shipped',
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

<div class="order-list">
	<header class="page-header">
		<h1>Đơn hàng của tôi</h1>
		<p>Danh sách các đơn hàng đã đặt</p>
	</header>
	
	<div class="filters-toolbar">
		<select bind:value={selectedStatus} class="form-input">
			<option value="all">Tất cả trạng thái</option>
			<option value="pending">Chờ xử lý</option>
			<option value="processing">Đang xử lý</option>
			<option value="shipped">Đã giao hàng</option>
			<option value="delivered">Hoàn thành</option>
			<option value="cancelled">Đã hủy</option>
		</select>
	</div>
	
	{#if isLoading}
		<div class="loading">
			<div class="loading-spinner"></div>
			<p>Đang tải danh sách đơn hàng...</p>
		</div>
	{:else if error}
		<div class="error-state">
			<div class="error-icon">⚠️</div>
			<h3>Lỗi tải dữ liệu</h3>
			<p>{error}</p>
			<button class="btn btn-primary" on:click={loadOrders}>
				Thử lại
			</button>
		</div>
	{:else}
		<div class="orders-list">
			{#each filteredOrders as order}
				<div class="order-card">
					<div class="order-header">
						<div class="order-info">
							<h3>Đơn hàng #{order.id}</h3>
							<p class="order-date">Ngày đặt: {order.createdAt}</p>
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
					
					<div class="order-items">
						<h4>Sản phẩm:</h4>
						{#each order.items as item}
							<div class="order-item">
								<span class="item-name">{item.productName || item.name}</span>
								<span class="item-quantity">x{item.quantity}</span>
								<span class="item-price">{formatCurrency(parseFloat(item.productPrice || item.price))}</span>
							</div>
						{/each}
					</div>
					
					<div class="order-footer">
						<div class="order-total">
							<strong>Tổng cộng: {formatCurrency(parseFloat(order.totalAmount || order.total))}</strong>
						</div>
						<div class="order-actions">
							<button class="btn btn-secondary" on:click={() => viewOrder(order)}>
								Xem chi tiết
							</button>
							{#if order.status === 'pending'}
								<button class="btn btn-danger" on:click={() => cancelOrder(order)}>
									Hủy đơn hàng
								</button>
							{:else if order.status === 'delivered'}
								<button class="btn btn-primary" on:click={() => buyAgain(order)}>
									Mua lại
								</button>
							{/if}
						</div>
					</div>
				</div>
			{/each}
		</div>
		
		{#if filteredOrders.length === 0}
			<div class="empty-state">
				<div class="empty-icon">📦</div>
				<h3>Không có đơn hàng nào</h3>
				<p>Bạn chưa có đơn hàng nào với trạng thái này</p>
			</div>
		{/if}
	{/if}
</div>

<style>
	.order-list {
		max-width: 800px;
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
	
	.filters-toolbar {
		margin-bottom: 2rem;
	}
	
	.form-input {
		padding: 0.75rem;
		border: 1px solid #d1d5db;
		border-radius: 6px;
		font-size: 1rem;
		background: white;
	}
	
	.orders-list {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}
	
	.order-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
		border: 1px solid #e5e7eb;
		transition: transform 0.3s ease;
	}
	
	.order-card:hover {
		transform: translateY(-2px);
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
		justify-content: space-between;
		align-items: center;
		padding: 0.5rem 0;
		border-bottom: 1px solid #f3f4f6;
		font-size: 0.9rem;
	}
	
	.order-item:last-child {
		border-bottom: none;
	}
	
	.item-name {
		flex: 1;
		color: #374151;
	}
	
	.item-quantity {
		color: #6b7280;
		margin: 0 1rem;
	}
	
	.item-price {
		color: #1f2937;
		font-weight: 500;
	}
	
	.order-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-top: 1rem;
		border-top: 1px solid #e5e7eb;
	}
	
	.order-total {
		color: #1f2937;
		font-size: 1.1rem;
	}
	
	.order-actions {
		display: flex;
		gap: 0.75rem;
	}
	
	.btn {
		padding: 0.5rem 1rem;
		border: none;
		border-radius: 6px;
		font-weight: 500;
		cursor: pointer;
		transition: all 0.3s ease;
		font-size: 0.9rem;
	}
	
	.btn-primary {
		background: #2563eb;
		color: white;
	}
	
	.btn-primary:hover {
		background: #1d4ed8;
	}
	
	.btn-secondary {
		background: #6b7280;
		color: white;
	}
	
	.btn-secondary:hover {
		background: #4b5563;
	}
	
	.btn-danger {
		background: #dc2626;
		color: white;
	}
	
	.btn-danger:hover {
		background: #b91c1c;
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
	
	.empty-state {
		text-align: center;
		padding: 4rem 2rem;
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
	}
	
	.empty-icon {
		font-size: 4rem;
		margin-bottom: 1rem;
	}
	
	.empty-state h3 {
		color: #1f2937;
		margin-bottom: 0.5rem;
		font-size: 1.5rem;
	}
	
	.empty-state p {
		color: #6b7280;
	}
	
	.error-state {
		text-align: center;
		padding: 4rem 2rem;
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		border: 1px solid #fecaca;
	}
	
	.error-icon {
		font-size: 4rem;
		margin-bottom: 1rem;
	}
	
	.error-state h3 {
		color: #dc2626;
		margin-bottom: 0.5rem;
		font-size: 1.5rem;
	}
	
	.error-state p {
		color: #6b7280;
		margin-bottom: 1.5rem;
	}
	
	@media (max-width: 768px) {
		.order-header {
			flex-direction: column;
			gap: 0.5rem;
		}
		
		.order-footer {
			flex-direction: column;
			gap: 1rem;
			align-items: stretch;
		}
		
		.order-actions {
			justify-content: center;
		}
	}
</style>

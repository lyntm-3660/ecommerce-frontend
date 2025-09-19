<script>
	import { createEventDispatcher } from 'svelte';
	
	const dispatch = createEventDispatcher();
	
	export let order;
	
	
	function goBack() {
		dispatch('back');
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

<div class="order-detail">
	
	<div class="order-header">
		<button class="back-btn" on:click={goBack}>
			← Quay lại
		</button>
		<h1>Chi tiết đơn hàng #{order?.id || 'N/A'}</h1>
	</div>
	
	<div class="order-content">
		<div class="order-info">
			<div class="info-card">
				<h3>Thông tin đơn hàng</h3>
				<div class="info-grid">
					<div class="info-item">
						<span class="info-label">Mã đơn hàng:</span>
						<span class="info-value">#{order.id}</span>
					</div>
					<div class="info-item">
						<span class="info-label">Ngày đặt:</span>
						<span class="info-value">{order.createdAt}</span>
					</div>
					<div class="info-item">
						<span class="info-label">Trạng thái:</span>
						<span class="status-badge" class:status-pending={order.status === 'pending'} 
							  class:status-processing={order.status === 'processing'}
							  class:status-shipped={order.status === 'shipped'}
							  class:status-delivered={order.status === 'delivered'}
							  class:status-cancelled={order.status === 'cancelled'}>
							{getStatusLabel(order.status)}
						</span>
					</div>
					<div class="info-item">
						<span class="info-label">Phương thức thanh toán:</span>
						<span class="info-value">Thanh toán khi nhận hàng</span>
					</div>
				</div>
			</div>
			
			<div class="info-card">
				<h3>Thông tin giao hàng</h3>
				<div class="shipping-info">
					<div class="shipping-address">
						<h4>Địa chỉ giao hàng:</h4>
						<p>Nguyễn Văn A<br>
						123 Đường ABC, Phường XYZ<br>
						Quận 1, TP.HCM<br>
						Điện thoại: 0123456789</p>
					</div>
					
					<div class="shipping-method">
						<h4>Phương thức giao hàng:</h4>
						<p>Giao hàng tiêu chuẩn - Miễn phí</p>
						<p>Dự kiến giao hàng: 2-3 ngày làm việc</p>
					</div>
				</div>
			</div>
		</div>
		
		<div class="order-items">
			<div class="items-card">
				<h3>Sản phẩm đã đặt</h3>
				<div class="items-list">
					{#if order.items && Array.isArray(order.items)}
						{#each order.items as item}
							{@const itemPrice = parseFloat(item.productPrice || item.price)}
							{@const itemTotal = itemPrice * item.quantity}
							<div class="item-row">
								<div class="item-image">
									<div class="placeholder-image">📱</div>
								</div>
								<div class="item-details">
									<h4 class="item-name">{item.productName || item.name}</h4>
									<div class="item-quantity">Số lượng: {item.quantity}</div>
								</div>
								<div class="item-price">
									{formatCurrency(itemPrice)}
								</div>
							</div>
						{/each}
					{:else}
						<div class="no-items">
							<p>Không có sản phẩm nào trong đơn hàng này</p>
						</div>
					{/if}
				</div>
				
				<div class="order-summary">
					<div class="summary-row">
						<span>Tạm tính:</span>
						<span>{formatCurrency(parseFloat(order.subtotal || 0))}</span>
					</div>
					<div class="summary-row">
						<span>Phí vận chuyển:</span>
						<span>{parseFloat(order.shippingFee || 0) > 0 ? formatCurrency(parseFloat(order.shippingFee)) : 'Miễn phí'}</span>
					</div>
					{#if parseFloat(order.taxAmount || 0) > 0}
					<div class="summary-row">
						<span>Thuế:</span>
						<span>{formatCurrency(parseFloat(order.taxAmount))}</span>
					</div>
					{/if}
					<div class="summary-row total">
						<span>Tổng cộng:</span>
						<span>{formatCurrency(parseFloat(order.totalAmount || order.total))}</span>
					</div>
				</div>
			</div>
		</div>
	</div>
	
	<div class="order-timeline">
		<h3>Lịch sử đơn hàng</h3>
		<div class="timeline">
			<div class="timeline-item" class:completed={order.status !== 'pending'}>
				<div class="timeline-marker"></div>
				<div class="timeline-content">
					<h4>Đơn hàng đã được đặt</h4>
					<p>Đơn hàng đã được tạo và chờ xử lý</p>
					<span class="timeline-date">{order.createdAt}</span>
				</div>
			</div>
			
			<div class="timeline-item" class:completed={order.status === 'processing' || order.status === 'shipped' || order.status === 'delivered'}>
				<div class="timeline-marker"></div>
				<div class="timeline-content">
					<h4>Đang xử lý</h4>
					<p>Đơn hàng đang được chuẩn bị</p>
					<span class="timeline-date">2024-01-21</span>
				</div>
			</div>
			
			<div class="timeline-item" class:completed={order.status === 'shipped' || order.status === 'delivered'}>
				<div class="timeline-marker"></div>
				<div class="timeline-content">
					<h4>Đã giao hàng</h4>
					<p>Đơn hàng đã được giao cho đơn vị vận chuyển</p>
					<span class="timeline-date">2024-01-22</span>
				</div>
			</div>
			
			<div class="timeline-item" class:completed={order.status === 'delivered'}>
				<div class="timeline-marker"></div>
				<div class="timeline-content">
					<h4>Giao hàng thành công</h4>
					<p>Đơn hàng đã được giao thành công</p>
					<span class="timeline-date">2024-01-23</span>
				</div>
			</div>
		</div>
	</div>
	
	<div class="order-actions">
		{#if order.status === 'pending'}
			<button class="btn btn-danger">
				Hủy đơn hàng
			</button>
		{:else if order.status === 'delivered'}
			<button class="btn btn-primary">
				Mua lại
			</button>
			<button class="btn btn-secondary">
				Đánh giá sản phẩm
			</button>
		{/if}
		
		<button class="btn btn-secondary">
			In hóa đơn
		</button>
	</div>
</div>

<style>
	.order-detail {
		max-width: 1000px;
		margin: 0 auto;
	}
	
	.order-header {
		display: flex;
		align-items: center;
		gap: 1rem;
		margin-bottom: 2rem;
	}
	
	.back-btn {
		background: none;
		border: 1px solid #d1d5db;
		padding: 0.5rem 1rem;
		border-radius: 6px;
		cursor: pointer;
		color: #374151;
		transition: all 0.3s ease;
	}
	
	.back-btn:hover {
		background: #f9fafb;
		border-color: #9ca3af;
	}
	
	.order-header h1 {
		font-size: 2rem;
		color: #1f2937;
		margin: 0;
	}
	
	.order-content {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 2rem;
		margin-bottom: 3rem;
	}
	
	.info-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
		margin-bottom: 1.5rem;
	}
	
	.info-card h3 {
		color: #1f2937;
		margin-bottom: 1rem;
		font-size: 1.25rem;
	}
	
	.info-grid {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}
	
	.info-item {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.5rem 0;
		border-bottom: 1px solid #f3f4f6;
	}
	
	.info-item:last-child {
		border-bottom: none;
	}
	
	.info-label {
		color: #6b7280;
		font-weight: 500;
	}
	
	.info-value {
		color: #1f2937;
		font-weight: 500;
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
	
	.shipping-info h4 {
		color: #1f2937;
		margin-bottom: 0.5rem;
		font-size: 1rem;
	}
	
	.shipping-info p {
		color: #6b7280;
		margin-bottom: 1rem;
		line-height: 1.5;
	}
	
	.items-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
	}
	
	.items-card h3 {
		color: #1f2937;
		margin-bottom: 1rem;
		font-size: 1.25rem;
	}
	
	.items-list {
		margin-bottom: 1.5rem;
	}
	
	.item-row {
		display: flex;
		align-items: center;
		gap: 1rem;
		padding: 1rem 0;
		border-bottom: 1px solid #f3f4f6;
	}
	
	.item-row:last-child {
		border-bottom: none;
	}
	
	.item-image {
		width: 60px;
		height: 60px;
		background: #f3f4f6;
		border-radius: 8px;
		display: flex;
		align-items: center;
		justify-content: center;
	}
	
	.placeholder-image {
		font-size: 1.5rem;
		color: #9ca3af;
	}
	
	.item-details {
		flex: 1;
	}
	
	.item-name {
		margin: 0 0 0.25rem 0;
		color: #1f2937;
		font-size: 1rem;
		font-weight: 600;
	}
	
	.item-quantity {
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.item-price {
		color: #1f2937;
		font-weight: 600;
		font-size: 1.1rem;
	}
	
	.no-items {
		text-align: center;
		padding: 2rem;
		color: #6b7280;
	}
	
	.no-items p {
		margin: 0.5rem 0;
	}
	
	.order-summary {
		background: #f9fafb;
		padding: 1rem;
		border-radius: 8px;
	}
	
	.summary-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.5rem 0;
		color: #6b7280;
	}
	
	.summary-row.total {
		font-size: 1.1rem;
		font-weight: bold;
		color: #1f2937;
		border-top: 1px solid #e5e7eb;
		margin-top: 0.5rem;
		padding-top: 0.75rem;
	}
	
	.order-timeline {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 2rem;
		margin-bottom: 2rem;
	}
	
	.order-timeline h3 {
		color: #1f2937;
		margin-bottom: 1.5rem;
		font-size: 1.25rem;
	}
	
	.timeline {
		position: relative;
		padding-left: 2rem;
	}
	
	.timeline::before {
		content: '';
		position: absolute;
		left: 1rem;
		top: 0;
		bottom: 0;
		width: 2px;
		background: #e5e7eb;
	}
	
	.timeline-item {
		position: relative;
		margin-bottom: 2rem;
	}
	
	.timeline-item:last-child {
		margin-bottom: 0;
	}
	
	.timeline-marker {
		position: absolute;
		left: -2rem;
		top: 0.5rem;
		width: 12px;
		height: 12px;
		border-radius: 50%;
		background: #e5e7eb;
		border: 3px solid white;
		box-shadow: 0 0 0 2px #e5e7eb;
	}
	
	.timeline-item.completed .timeline-marker {
		background: #10b981;
		box-shadow: 0 0 0 2px #10b981;
	}
	
	.timeline-content h4 {
		margin: 0 0 0.25rem 0;
		color: #1f2937;
		font-size: 1rem;
	}
	
	.timeline-content p {
		margin: 0 0 0.25rem 0;
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.timeline-date {
		color: #9ca3af;
		font-size: 0.8rem;
	}
	
	.order-actions {
		display: flex;
		gap: 1rem;
		justify-content: center;
		flex-wrap: wrap;
	}
	
	.btn {
		padding: 0.75rem 1.5rem;
		border: none;
		border-radius: 6px;
		font-weight: 500;
		cursor: pointer;
		transition: all 0.3s ease;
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
	
	@media (max-width: 768px) {
		.order-content {
			grid-template-columns: 1fr;
		}
		
		.order-header {
			flex-direction: column;
			align-items: flex-start;
		}
		
		.order-header h1 {
			font-size: 1.5rem;
		}
		
		.timeline {
			padding-left: 1.5rem;
		}
		
		.timeline::before {
			left: 0.75rem;
		}
		
		.timeline-marker {
			left: -1.5rem;
		}
		
		.order-actions {
			flex-direction: column;
		}
		
		.btn {
			width: 100%;
		}
	}
</style>


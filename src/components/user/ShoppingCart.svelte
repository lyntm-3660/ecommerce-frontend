<script>
	import { createEventDispatcher } from 'svelte';
	
	const dispatch = createEventDispatcher();
	
	export let cart = [];
	
	let isCheckingOut = false;
	
	function updateQuantity(productId, quantity) {
		dispatch('updateQuantity', { productId, quantity });
	}
	
	function removeItem(cartItemId) {
		console.log('ShoppingCart removeItem - cartItemId:', cartItemId);
		dispatch('removeItem', cartItemId);
	}
	
	function clearCart() {
		dispatch('clearCart');
	}
	
	function checkout() {
		// Dispatch event to parent to handle checkout
		dispatch('checkout', cart);
	}
	
	function getTotalPrice() {
		return cart.reduce((total, item) => {
			const price = item.price || 0;
			const quantity = item.quantity || 0;
			return total + (price * quantity);
		}, 0);
	}
	
	function getTotalItems() {
		return cart.reduce((total, item) => total + (item.quantity || 0), 0);
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
</script>

<div class="shopping-cart">
	<header class="page-header">
		<h1>Giỏ hàng</h1>
		<p>Xem và quản lý sản phẩm đã chọn mua</p>
	</header>
	
	{#if cart.length === 0}
		<div class="empty-cart">
			<div class="empty-icon">🛒</div>
			<h3>Giỏ hàng trống</h3>
			<p>Hãy thêm một số sản phẩm vào giỏ hàng của bạn</p>
			<button class="btn btn-primary" on:click={() => dispatch('navigate', 'dashboard')}>
				Tiếp tục mua sắm
			</button>
		</div>
	{:else}
		<div class="cart-content">
			<div class="cart-items">
				{#each cart as item}
					<div class="cart-item">
						<div class="item-image">
							{#if item.image}
								<img src={item.image} alt={item.name} />
							{:else}
								<div class="placeholder-image">
									<span>📱</span>
								</div>
							{/if}
						</div>
						
						<div class="item-details">
							<h3 class="item-name">{item.name || 'Tên sản phẩm không xác định'}</h3>
							<p class="item-description">{item.description || 'Mô tả không có'}</p>
							<div class="item-meta">
								<span class="item-category">Danh mục: {item.category || 'Không xác định'}</span>
								<span class="item-stock">Còn lại: {item.stockQuantity || 0} sản phẩm</span>
							</div>
							<div class="item-price">{formatCurrency(item.price || 0)}</div>
						</div>
						
						<div class="item-quantity">
							<span class="quantity-label">Số lượng:</span>
							<div class="quantity-controls">
								<button 
									class="quantity-btn" 
									on:click={() => updateQuantity(item.id, item.quantity - 1)}
									disabled={item.quantity <= 1}
								>
									-
								</button>
								<span class="quantity-value">{item.quantity}</span>
								<button 
									class="quantity-btn" 
									on:click={() => updateQuantity(item.id, item.quantity + 1)}
								>
									+
								</button>
							</div>
						</div>
						
						<div class="item-total">
							<div class="total-price">{formatCurrency((item.price || 0) * (item.quantity || 0))}</div>
						</div>
						
						<div class="item-actions">
							<button 
								class="remove-btn" 
								on:click={() => {
									console.log('ShoppingCart - item before remove:', item);
									console.log('ShoppingCart - item.id type:', typeof item.id, 'value:', item.id);
									removeItem(item.id);
								}}
								title="Xóa sản phẩm"
							>
								🗑️
							</button>
						</div>
					</div>
				{/each}
			</div>
			
			<div class="cart-summary">
				<div class="summary-card">
					<h3>Tóm tắt đơn hàng</h3>
					
					<div class="summary-row">
						<span>Tổng sản phẩm:</span>
						<span>{getTotalItems()} sản phẩm</span>
					</div>
					
					<div class="summary-row">
						<span>Tạm tính:</span>
						<span>{formatCurrency(getTotalPrice())}</span>
					</div>
					
					<div class="summary-row">
						<span>Phí vận chuyển:</span>
						<span>Miễn phí</span>
					</div>
					
					<div class="summary-row total">
						<span>Tổng cộng:</span>
						<span>{formatCurrency(getTotalPrice())}</span>
					</div>
					
					<div class="summary-actions">
						<button class="btn btn-secondary" on:click={clearCart}>
							Xóa tất cả
						</button>
						<button 
							class="btn btn-primary" 
							on:click={checkout}
							disabled={isCheckingOut}
						>
							{isCheckingOut ? 'Đang xử lý...' : 'Thanh toán'}
						</button>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.shopping-cart {
		max-width: 1000px;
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
	
	.empty-cart {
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
	
	.empty-cart h3 {
		color: #1f2937;
		margin-bottom: 0.5rem;
		font-size: 1.5rem;
	}
	
	.empty-cart p {
		color: #6b7280;
		margin-bottom: 2rem;
	}
	
	.cart-content {
		display: grid;
		grid-template-columns: 1fr 350px;
		gap: 2rem;
	}
	
	.cart-items {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}
	
	.cart-item {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
		display: grid;
		grid-template-columns: 100px 1fr auto auto auto;
		gap: 1rem;
		align-items: center;
	}
	
	.item-image {
		width: 100px;
		height: 100px;
		background: #f3f4f6;
		border-radius: 8px;
		display: flex;
		align-items: center;
		justify-content: center;
		overflow: hidden;
	}
	
	.item-image img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}
	
	.placeholder-image {
		font-size: 2rem;
		color: #9ca3af;
	}
	
	.item-details {
		flex: 1;
	}
	
	.item-name {
		margin: 0 0 0.5rem 0;
		color: #1f2937;
		font-size: 1.1rem;
		font-weight: 600;
	}
	
	.item-description {
		margin: 0 0 0.5rem 0;
		color: #6b7280;
		font-size: 0.9rem;
		line-height: 1.4;
	}
	
	.item-meta {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
		margin: 0.5rem 0;
		font-size: 0.8rem;
		color: #6b7280;
	}
	
	.item-category,
	.item-stock {
		display: block;
	}
	
	.item-price {
		color: #2563eb;
		font-weight: 600;
		font-size: 1rem;
	}
	
	.item-quantity {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 0.5rem;
	}
	
	.quantity-label {
		font-size: 0.8rem;
		color: #6b7280;
		font-weight: 500;
	}
	
	.quantity-controls {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		border: 1px solid #d1d5db;
		border-radius: 6px;
		overflow: hidden;
	}
	
	.quantity-btn {
		width: 32px;
		height: 32px;
		border: none;
		background: #f9fafb;
		color: #374151;
		cursor: pointer;
		display: flex;
		align-items: center;
		justify-content: center;
		font-weight: 600;
		transition: background 0.3s ease;
	}
	
	.quantity-btn:hover:not(:disabled) {
		background: #e5e7eb;
	}
	
	.quantity-btn:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
	
	.quantity-value {
		padding: 0 0.75rem;
		font-weight: 600;
		color: #1f2937;
		min-width: 40px;
		text-align: center;
	}
	
	.item-total {
		text-align: right;
	}
	
	.total-price {
		font-size: 1.1rem;
		font-weight: bold;
		color: #1f2937;
	}
	
	.item-actions {
		display: flex;
		align-items: center;
	}
	
	.remove-btn {
		background: none;
		border: none;
		font-size: 1.2rem;
		cursor: pointer;
		padding: 0.5rem;
		border-radius: 6px;
		transition: background 0.3s ease;
	}
	
	.remove-btn:hover {
		background: #fee2e2;
	}
	
	.cart-summary {
		position: sticky;
		top: 2rem;
		height: fit-content;
	}
	
	.summary-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
	}
	
	.summary-card h3 {
		margin: 0 0 1.5rem 0;
		color: #1f2937;
		font-size: 1.25rem;
	}
	
	.summary-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.75rem 0;
		border-bottom: 1px solid #e5e7eb;
		color: #6b7280;
	}
	
	.summary-row.total {
		font-size: 1.1rem;
		font-weight: bold;
		color: #1f2937;
		border-bottom: none;
		margin-top: 0.5rem;
		padding-top: 1rem;
		border-top: 2px solid #e5e7eb;
	}
	
	.summary-actions {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		margin-top: 1.5rem;
	}
	
	.btn {
		padding: 0.75rem 1rem;
		border: none;
		border-radius: 6px;
		font-weight: 500;
		cursor: pointer;
		transition: all 0.3s ease;
		text-align: center;
	}
	
	.btn:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}
	
	@media (max-width: 768px) {
		.cart-content {
			grid-template-columns: 1fr;
		}
		
		.cart-item {
			grid-template-columns: 80px 1fr;
			gap: 1rem;
		}
		
		.item-quantity,
		.item-total,
		.item-actions {
			grid-column: 1 / -1;
			justify-self: start;
		}
		
		.item-quantity {
			flex-direction: row;
			justify-content: space-between;
		}
		
		.item-total {
			text-align: left;
		}
		
		.summary-actions {
			flex-direction: column;
		}
	}
</style>


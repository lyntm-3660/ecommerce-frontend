<script>
	import { createEventDispatcher } from 'svelte';
	import { apiService } from '../../services/api.js';
	
	const dispatch = createEventDispatcher();
	
	export let product;
	
	
	let quantity = 1;
	let selectedImage = 0;
	let isAddingToCart = false;
	let isBuyingNow = false;
	
	async function addToCart() {
		if ((product.stockQuantity || product.stock) === 0) return;
		
		isAddingToCart = true;
		try {
			console.log('Adding to cart:', product.id, quantity);
			await apiService.addToCart(product.id, quantity);
			alert(`Đã thêm ${quantity} sản phẩm vào giỏ hàng!`);
		} catch (error) {
			console.error('Failed to add to cart:', error);
			alert('Không thể thêm sản phẩm vào giỏ hàng. Vui lòng thử lại sau.');
		} finally {
			isAddingToCart = false;
		}
	}
	
	function goBack() {
		dispatch('back');
	}
	
	async function buyNow() {
		if ((product.stockQuantity || product.stock) === 0) return;
		
		isBuyingNow = true;
		try {
			console.log('Buy now - creating order:', product.id, quantity);
			
			// Create order data with backend expected structure
			const orderData = {
				customerName: 'Người dùng',
				customerEmail: 'user@example.com',
				customerPhone: '0123456789',
				shippingAddress: {
					fullName: 'Người dùng',
					phone: '0123456789',
					address: 'Địa chỉ mặc định',
					city: 'Hà Nội',
					district: 'Quận 1'
				},
				items: [{
					productId: parseInt(product.id, 10),
					productName: product.name,
					productPrice: parseFloat(product.price),
					quantity: parseInt(quantity, 10)
				}],
				subtotal: parseFloat(product.price) * parseInt(quantity, 10),
				shippingFee: 30000, // 30k VND
				taxAmount: 0,
				totalAmount: (parseFloat(product.price) * parseInt(quantity, 10)) + 30000,
				paymentMethod: 'cod',
				notes: 'Mua ngay từ trang sản phẩm'
			};
			
			console.log('Order data:', orderData);
			const response = await apiService.createOrder(orderData);
			console.log('Order created:', response);
			
			alert('Đặt hàng thành công! Đơn hàng đã được tạo.');
			
			// Navigate to orders page
			dispatch('orderCreated', response);
			
		} catch (error) {
			console.error('Failed to create order:', error);
			alert('Không thể tạo đơn hàng. Vui lòng thử lại sau.');
		} finally {
			isBuyingNow = false;
		}
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
</script>

<div class="product-detail">
	<div class="product-header">
		<button class="back-btn" on:click={goBack}>
			← Quay lại
		</button>
	</div>
	
	{#if !product}
		<div class="error-message">
			<h2>Không tìm thấy sản phẩm</h2>
			<p>Sản phẩm bạn đang tìm kiếm không tồn tại hoặc đã bị xóa.</p>
			<button class="btn btn-primary" on:click={goBack}>
				Quay lại danh sách sản phẩm
			</button>
		</div>
	{:else}
	
	<div class="product-content">
		<div class="product-images">
			<div class="main-image">
				{#if product.images && product.images.length > 0}
					<img src={product.images[selectedImage]} alt={product.name} />
				{:else if product.image}
					<img src={product.image} alt={product.name} />
				{:else}
					<div class="placeholder-image">
						<span>👕</span>
					</div>
				{/if}
			</div>
			
			{#if product.images && product.images.length > 1}
				<div class="image-gallery">
					{#each product.images as image, index}
						<button 
							class="gallery-thumb" 
							class:active={selectedImage === index}
							on:click={() => selectedImage = index}
						>
							<img src={image} alt={`${product.name} - Hình ${index + 1}`} />
						</button>
					{/each}
				</div>
			{/if}
		</div>
		
		<div class="product-info">
			<div class="product-breadcrumb">
				<span>Trang chủ</span> / <span>Danh mục</span> / <span>{product.category?.name || product.category || 'Không xác định'}</span>
			</div>
			
			<h1 class="product-title">{product.name}</h1>
			
			<div class="product-rating">
				<div class="stars">
					{#each Array(5) as _, i}
						<span class="star" class:filled={i < Math.floor(product.rating)}>★</span>
					{/each}
				</div>
				<span class="rating-text">({product.reviewsCount || product.reviews || 0} đánh giá)</span>
			</div>
			
			<div class="product-price">
				{#if product.comparePrice && product.comparePrice > product.price}
					<div class="price-compare">
						<span class="original-price">{formatCurrency(product.comparePrice)}</span>
						<span class="discount-badge">-{Math.round((1 - product.price / product.comparePrice) * 100)}%</span>
					</div>
				{/if}
				<div class="current-price">{formatCurrency(product.price)}</div>
			</div>
			
			<div class="product-description">
				<h3>Mô tả sản phẩm</h3>
				<p>{product.description}</p>
			</div>
			
			<div class="product-specs">
				<h3>Thông số kỹ thuật</h3>
				<div class="specs-grid">
					<div class="spec-item">
						<span class="spec-label">Danh mục:</span>
						<span class="spec-value">{product.category?.name || product.category || 'Không xác định'}</span>
					</div>
					<div class="spec-item">
						<span class="spec-label">Tình trạng:</span>
						<span class="spec-value">Mới 100%</span>
					</div>
					<div class="spec-item">
						<span class="spec-label">Bảo hành:</span>
						<span class="spec-value">12 tháng</span>
					</div>
					<div class="spec-item">
						<span class="spec-label">Xuất xứ:</span>
						<span class="spec-value">Hàn Quốc</span>
					</div>
				</div>
			</div>
			
			<div class="product-actions">
				<div class="quantity-selector">
					<label for="quantity">Số lượng:</label>
					<div class="quantity-controls">
						<button 
							class="quantity-btn" 
							on:click={() => quantity = Math.max(1, quantity - 1)}
						>
							-
						</button>
						<span class="quantity-value">{quantity}</span>
						<button 
							class="quantity-btn" 
							on:click={() => quantity = Math.min((product.stockQuantity || product.stock), quantity + 1)}
							disabled={quantity >= (product.stockQuantity || product.stock)}
						>
							+
						</button>
					</div>
				</div>
				
				<div class="action-buttons">
					<button 
						class="btn btn-primary btn-large" 
						on:click={addToCart}
						disabled={(product.stockQuantity || product.stock) === 0 || isAddingToCart}
					>
						{isAddingToCart ? 'Đang thêm...' : ((product.stockQuantity || product.stock) === 0 ? 'Hết hàng' : 'Thêm vào giỏ hàng')}
					</button>
					
					<button 
						class="btn btn-secondary btn-large" 
						on:click={buyNow}
						disabled={(product.stockQuantity || product.stock) === 0 || isBuyingNow}
					>
						{isBuyingNow ? 'Đang xử lý...' : ((product.stockQuantity || product.stock) === 0 ? 'Hết hàng' : 'Mua ngay')}
					</button>
				</div>
			</div>
			
			<div class="product-stock">
				{#if (product.stockQuantity || product.stock) > 0}
					<span class="stock-available">✓ Còn {product.stockQuantity || product.stock} sản phẩm</span>
				{:else}
					<span class="stock-out">✗ Hết hàng</span>
				{/if}
			</div>
		</div>
	</div>
	
	<div class="product-tabs">
		<div class="tab-content">
			<h3>Đánh giá sản phẩm</h3>
			<div class="reviews-summary">
				<div class="rating-overview">
					<div class="overall-rating">
						<span class="rating-number">{product.rating}</span>
						<div class="rating-stars">
							{#each Array(5) as _, i}
								<span class="star" class:filled={i < Math.floor(product.rating)}>★</span>
							{/each}
						</div>
						<span class="rating-count">({product.reviews} đánh giá)</span>
					</div>
				</div>
				
				<div class="reviews-list">
					<div class="review-item">
						<div class="review-header">
							<span class="reviewer-name">Nguyễn Văn A</span>
							<div class="review-rating">
								{#each Array(5) as _, i}
									<span class="star filled">★</span>
								{/each}
							</div>
						</div>
						<p class="review-text">Sản phẩm rất tốt, đóng gói cẩn thận. Giao hàng nhanh.</p>
						<span class="review-date">2 ngày trước</span>
					</div>
					
					<div class="review-item">
						<div class="review-header">
							<span class="reviewer-name">Trần Thị B</span>
							<div class="review-rating">
								{#each Array(4) as _, i}
									<span class="star filled">★</span>
								{/each}
								<span class="star">★</span>
							</div>
						</div>
						<p class="review-text">Chất lượng tốt, giá cả hợp lý. Sẽ mua lại.</p>
						<span class="review-date">1 tuần trước</span>
					</div>
				</div>
			</div>
		</div>
	</div>
	{/if}
</div>

<style>
	.product-detail {
		max-width: 1200px;
		margin: 0 auto;
	}
	
	.product-header {
		margin-bottom: 2rem;
	}
	
	.error-message {
		text-align: center;
		padding: 4rem 2rem;
		background: #f9fafb;
		border-radius: 12px;
		margin: 2rem 0;
	}
	
	.error-message h2 {
		color: #dc2626;
		margin-bottom: 1rem;
		font-size: 1.5rem;
	}
	
	.error-message p {
		color: #6b7280;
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
	
	.product-content {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 3rem;
		margin-bottom: 3rem;
	}
	
	.product-images {
		position: sticky;
		top: 2rem;
	}
	
	.main-image {
		width: 100%;
		height: 400px;
		background: #f3f4f6;
		border-radius: 12px;
		display: flex;
		align-items: center;
		justify-content: center;
		overflow: hidden;
	}
	
	.main-image img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}
	
	.placeholder-image {
		font-size: 4rem;
		color: #9ca3af;
	}
	
	.image-gallery {
		display: flex;
		gap: 0.5rem;
		margin-top: 1rem;
		overflow-x: auto;
		padding: 0.5rem 0;
	}
	
	.gallery-thumb {
		flex-shrink: 0;
		width: 80px;
		height: 80px;
		border: 2px solid #e5e7eb;
		border-radius: 8px;
		overflow: hidden;
		cursor: pointer;
		background: none;
		padding: 0;
		transition: all 0.3s ease;
	}
	
	.gallery-thumb:hover {
		border-color: #3b82f6;
		transform: scale(1.05);
	}
	
	.gallery-thumb.active {
		border-color: #3b82f6;
		box-shadow: 0 0 0 2px rgba(59, 130, 246, 0.2);
	}
	
	.gallery-thumb img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}
	
	.product-info {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}
	
	.product-breadcrumb {
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.product-title {
		font-size: 2rem;
		color: #1f2937;
		margin: 0;
		line-height: 1.3;
	}
	
	.product-rating {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}
	
	.stars {
		display: flex;
		gap: 0.125rem;
	}
	
	.star {
		color: #d1d5db;
		font-size: 1.2rem;
	}
	
	.star.filled {
		color: #fbbf24;
	}
	
	.rating-text {
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.product-price {
		margin-bottom: 1rem;
	}
	
	.price-compare {
		display: flex;
		align-items: center;
		gap: 1rem;
		margin-bottom: 0.5rem;
	}
	
	.original-price {
		font-size: 1.5rem;
		color: #9ca3af;
		text-decoration: line-through;
	}
	
	.discount-badge {
		background: #ef4444;
		color: white;
		padding: 0.25rem 0.5rem;
		border-radius: 4px;
		font-size: 0.8rem;
		font-weight: bold;
	}
	
	.current-price {
		font-size: 2.5rem;
		font-weight: bold;
		color: #2563eb;
	}
	
	.product-description h3,
	.product-specs h3 {
		color: #1f2937;
		margin-bottom: 1rem;
		font-size: 1.25rem;
	}
	
	.product-description p {
		color: #6b7280;
		line-height: 1.6;
	}
	
	.specs-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 0.75rem;
	}
	
	.spec-item {
		display: flex;
		justify-content: space-between;
		padding: 0.5rem 0;
		border-bottom: 1px solid #f3f4f6;
	}
	
	.spec-label {
		color: #6b7280;
		font-weight: 500;
	}
	
	.spec-value {
		color: #1f2937;
		font-weight: 500;
	}
	
	.product-actions {
		background: #f9fafb;
		padding: 1.5rem;
		border-radius: 12px;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}
	
	.quantity-selector {
		display: flex;
		align-items: center;
		gap: 1rem;
	}
	
	.quantity-selector label {
		font-weight: 500;
		color: #374151;
	}
	
	.quantity-controls {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		border: 1px solid #d1d5db;
		border-radius: 6px;
		overflow: hidden;
		background: white;
	}
	
	.quantity-btn {
		width: 40px;
		height: 40px;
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
		padding: 0 1rem;
		font-weight: 600;
		color: #1f2937;
		min-width: 50px;
		text-align: center;
	}
	
	.action-buttons {
		display: flex;
		gap: 1rem;
	}
	
	.btn {
		flex: 1;
		padding: 1rem;
		border: none;
		border-radius: 8px;
		font-weight: 600;
		cursor: pointer;
		transition: all 0.3s ease;
		font-size: 1rem;
	}
	
	.btn-large {
		padding: 1rem 2rem;
	}
	
	.btn:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}
	
	.product-stock {
		text-align: center;
		padding: 0.75rem;
		border-radius: 6px;
		font-weight: 500;
	}
	
	.stock-available {
		color: #059669;
		background: #d1fae5;
	}
	
	.stock-out {
		color: #dc2626;
		background: #fee2e2;
	}
	
	.product-tabs {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 2rem;
	}
	
	.tab-content h3 {
		color: #1f2937;
		margin-bottom: 1.5rem;
		font-size: 1.5rem;
	}
	
	.reviews-summary {
		display: flex;
		flex-direction: column;
		gap: 2rem;
	}
	
	.rating-overview {
		display: flex;
		justify-content: center;
		padding: 2rem;
		background: #f9fafb;
		border-radius: 12px;
	}
	
	.overall-rating {
		text-align: center;
	}
	
	.rating-number {
		font-size: 3rem;
		font-weight: bold;
		color: #1f2937;
		display: block;
		margin-bottom: 0.5rem;
	}
	
	.rating-stars {
		display: flex;
		justify-content: center;
		gap: 0.25rem;
		margin-bottom: 0.5rem;
	}
	
	.rating-count {
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.reviews-list {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}
	
	.review-item {
		padding: 1.5rem;
		background: #f9fafb;
		border-radius: 8px;
	}
	
	.review-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.75rem;
	}
	
	.reviewer-name {
		font-weight: 600;
		color: #1f2937;
	}
	
	.review-rating {
		display: flex;
		gap: 0.125rem;
	}
	
	.review-text {
		color: #374151;
		line-height: 1.5;
		margin-bottom: 0.5rem;
	}
	
	.review-date {
		color: #6b7280;
		font-size: 0.8rem;
	}
	
	@media (max-width: 768px) {
		.product-content {
			grid-template-columns: 1fr;
			gap: 2rem;
		}
		
		.product-images {
			position: static;
		}
		
		.main-image {
			height: 300px;
		}
		
		.product-title {
			font-size: 1.5rem;
		}
		
		.product-price {
			font-size: 2rem;
		}
		
		.specs-grid {
			grid-template-columns: 1fr;
		}
		
		.action-buttons {
			flex-direction: column;
		}
		
		.quantity-selector {
			flex-direction: column;
			align-items: flex-start;
		}
		
		.image-gallery {
			justify-content: center;
		}
		
		.gallery-thumb {
			width: 60px;
			height: 60px;
		}
	}
</style>

<script>
	import { createEventDispatcher } from 'svelte';
	import { apiService } from '../../services/api.js';
	
	const dispatch = createEventDispatcher();
	
	export let product = null;
	export let quantity = 1;
	export let cartItems = []; // For cart checkout
	
	let customerInfo = {
		fullName: '',
		email: '',
		phone: '',
		houseNumber: '',
		street: '',
		ward: '',
		city: '',
		notes: ''
	};
	
	let paymentMethod = 'cod'; // cod = cash on delivery
	let isProcessing = false;
	
	async function handleSubmit() {
		if (!validateForm()) return;
		
		isProcessing = true;
		try {
			console.log('Processing checkout...');
			
			// Determine if this is single product or cart checkout
			const isCartCheckout = cartItems && cartItems.length > 0;
			
			let orderData;
			
			if (isCartCheckout) {
				// Cart checkout - calculate from cart items
				console.log('Cart checkout with items:', cartItems);
				
				const items = cartItems.map(item => ({
					productId: parseInt(item.productId, 10),
					productName: item.name,
					productPrice: parseFloat(item.price),
					quantity: parseInt(item.quantity, 10)
				}));
				
				const subtotal = items.reduce((sum, item) => sum + (item.productPrice * item.quantity), 0);
				const shippingFee = 30000; // 30k VND
				const taxAmount = 0;
				const totalAmount = subtotal + shippingFee + taxAmount;
				
				orderData = {
					customerName: customerInfo.fullName,
					customerEmail: customerInfo.email,
					customerPhone: customerInfo.phone,
					shippingAddress: {
						fullName: customerInfo.fullName,
						phone: customerInfo.phone,
						address: `${customerInfo.houseNumber} ${customerInfo.street}, ${customerInfo.ward}`,
						city: customerInfo.city,
						district: customerInfo.ward
					},
					items: items,
					subtotal: subtotal,
					shippingFee: shippingFee,
					taxAmount: taxAmount,
					totalAmount: totalAmount,
					paymentMethod: paymentMethod,
					notes: customerInfo.notes
				};
			} else {
				// Single product checkout
				console.log('Single product checkout:', product, quantity);
				
				const subtotal = parseFloat(product.price) * parseInt(quantity, 10);
				const shippingFee = 30000; // 30k VND
				const taxAmount = 0;
				const totalAmount = subtotal + shippingFee + taxAmount;
				
				orderData = {
					customerName: customerInfo.fullName,
					customerEmail: customerInfo.email,
					customerPhone: customerInfo.phone,
					shippingAddress: {
						fullName: customerInfo.fullName,
						phone: customerInfo.phone,
						address: `${customerInfo.houseNumber} ${customerInfo.street}, ${customerInfo.ward}`,
						city: customerInfo.city,
						district: customerInfo.ward
					},
					items: [{
						productId: parseInt(product.id, 10),
						productName: product.name,
						productPrice: parseFloat(product.price),
						quantity: parseInt(quantity, 10)
					}],
					subtotal: subtotal,
					shippingFee: shippingFee,
					taxAmount: taxAmount,
					totalAmount: totalAmount,
					paymentMethod: paymentMethod,
					notes: customerInfo.notes
				};
			}
			
			console.log('Order data:', orderData);
			const response = await apiService.createOrder(orderData);
			console.log('Order created:', response);
			
			alert('Đặt hàng thành công! Đơn hàng đã được tạo.');
			
			// Dispatch success event
			dispatch('orderPlaced', {
				order: response,
				isCartCheckout: isCartCheckout,
				customerInfo: customerInfo,
				paymentMethod: paymentMethod
			});
			
		} catch (error) {
			console.error('Failed to create order:', error);
			alert('Không thể tạo đơn hàng. Vui lòng thử lại sau.');
		} finally {
			isProcessing = false;
		}
	}
	
	function validateForm() {
		const required = ['fullName', 'email', 'phone', 'houseNumber', 'street', 'ward', 'city'];
		for (let field of required) {
			if (!customerInfo[field].trim()) {
				alert(`Vui lòng điền ${getFieldLabel(field)}`);
				return false;
			}
		}
		return true;
	}
	
	function getFieldLabel(field) {
		const labels = {
			fullName: 'Họ và tên',
			email: 'Email',
			phone: 'Số điện thoại',
			houseNumber: 'Số nhà',
			street: 'Ngõ, đường/thôn',
			ward: 'Phường/xã',
			city: 'Thành phố'
		};
		return labels[field] || field;
	}
	
	function goBack() {
		dispatch('back');
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
</script>

<div class="checkout">
	<div class="checkout-header">
		<button class="back-btn" on:click={goBack}>
			← Quay lại
		</button>
		<h1>Thanh toán</h1>
	</div>
	
	<div class="checkout-content">
		<div class="checkout-form">
			<div class="form-section">
				<h2>Thông tin giao hàng</h2>
				<div class="form-grid">
					<div class="form-group">
						<label for="fullName">Họ và tên *</label>
						<input 
							type="text" 
							id="fullName"
							bind:value={customerInfo.fullName}
							class="form-input"
							placeholder="Nhập họ và tên"
						/>
					</div>
					
					<div class="form-group">
						<label for="email">Email *</label>
						<input 
							type="email" 
							id="email"
							bind:value={customerInfo.email}
							class="form-input"
							placeholder="Nhập email"
						/>
					</div>
					
					<div class="form-group">
						<label for="phone">Số điện thoại *</label>
						<input 
							type="tel" 
							id="phone"
							bind:value={customerInfo.phone}
							class="form-input"
							placeholder="Nhập số điện thoại"
						/>
					</div>
					
					<div class="form-group">
						<label for="city">Thành phố *</label>
						<select id="city" bind:value={customerInfo.city} class="form-input">
							<option value="">Chọn thành phố</option>
							<option value="hanoi">Hà Nội</option>
							<option value="hcm">TP. Hồ Chí Minh</option>
							<option value="danang">Đà Nẵng</option>
							<option value="haiphong">Hải Phòng</option>
							<option value="cantho">Cần Thơ</option>
						</select>
					</div>
					
					<div class="form-group">
						<label for="ward">Phường/xã *</label>
						<input 
							type="text" 
							id="ward"
							bind:value={customerInfo.ward}
							class="form-input"
							placeholder="Nhập phường/xã"
						/>
					</div>
					
					<div class="form-group">
						<label for="street">Ngõ, đường/thôn *</label>
						<input 
							type="text" 
							id="street"
							bind:value={customerInfo.street}
							class="form-input"
							placeholder="Nhập ngõ, đường/thôn"
						/>
					</div>
					
					<div class="form-group">
						<label for="houseNumber">Số nhà *</label>
						<input 
							type="text" 
							id="houseNumber"
							bind:value={customerInfo.houseNumber}
							class="form-input"
							placeholder="Nhập số nhà"
						/>
					</div>
					
					<div class="form-group full-width">
						<label for="notes">Ghi chú</label>
						<textarea 
							id="notes"
							bind:value={customerInfo.notes}
							class="form-textarea"
							placeholder="Ghi chú thêm cho đơn hàng"
							rows="3"
						></textarea>
					</div>
				</div>
			</div>
			
			<div class="form-section">
				<h2>Phương thức thanh toán</h2>
				<div class="payment-methods">
					<label class="payment-option">
						<input 
							type="radio" 
							bind:group={paymentMethod} 
							value="cod"
						/>
						<span class="payment-info">
							<span class="payment-name">Thanh toán khi nhận hàng (COD)</span>
							<span class="payment-desc">Thanh toán bằng tiền mặt khi nhận hàng</span>
						</span>
					</label>
					
					<label class="payment-option">
						<input 
							type="radio" 
							bind:group={paymentMethod} 
							value="bank"
						/>
						<span class="payment-info">
							<span class="payment-name">Chuyển khoản ngân hàng</span>
							<span class="payment-desc">Chuyển khoản trước khi giao hàng</span>
						</span>
					</label>
					
					<label class="payment-option">
						<input 
							type="radio" 
							bind:group={paymentMethod} 
							value="momo"
						/>
						<span class="payment-info">
							<span class="payment-name">Ví MoMo</span>
							<span class="payment-desc">Thanh toán qua ứng dụng MoMo</span>
						</span>
					</label>
				</div>
			</div>
		</div>
		
		<div class="order-summary">
			<div class="summary-card">
				<h3>Đơn hàng của bạn</h3>
				
				{#if product}
					<div class="order-item">
						<div class="item-image">
							{#if product.image}
								<img src={product.image} alt={product.name} />
							{:else}
								<div class="placeholder-image">📱</div>
							{/if}
						</div>
						<div class="item-details">
							<h4>{product.name}</h4>
							<p>Số lượng: {quantity}</p>
							<div class="item-price">{formatCurrency(product.price)}</div>
						</div>
					</div>
					
					<div class="summary-totals">
						<div class="total-row">
							<span>Tạm tính:</span>
							<span>{formatCurrency(product.price * quantity)}</span>
						</div>
						<div class="total-row">
							<span>Phí vận chuyển:</span>
							<span>Miễn phí</span>
						</div>
						<div class="total-row final">
							<span>Tổng cộng:</span>
							<span>{formatCurrency(product.price * quantity)}</span>
						</div>
					</div>
				{/if}
				
				<button 
					class="btn btn-primary btn-large" 
					on:click={handleSubmit}
					disabled={isProcessing}
				>
					{isProcessing ? 'Đang xử lý...' : 'Đặt hàng ngay'}
				</button>
			</div>
		</div>
	</div>
</div>

<style>
	.checkout {
		max-width: 1200px;
		margin: 0 auto;
	}
	
	.checkout-header {
		display: flex;
		align-items: center;
		gap: 1rem;
		margin-bottom: 2rem;
	}
	
	.back-btn {
		background: #f3f4f6;
		border: 1px solid #d1d5db;
		padding: 0.5rem 1rem;
		border-radius: 6px;
		cursor: pointer;
		transition: all 0.3s ease;
	}
	
	.back-btn:hover {
		background: #e5e7eb;
	}
	
	.checkout-header h1 {
		font-size: 2rem;
		color: #1f2937;
		margin: 0;
	}
	
	.checkout-content {
		display: grid;
		grid-template-columns: 1fr 400px;
		gap: 2rem;
	}
	
	.form-section {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
		margin-bottom: 1.5rem;
	}
	
	.form-section h2 {
		margin: 0 0 1.5rem 0;
		color: #1f2937;
		font-size: 1.25rem;
	}
	
	.form-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}
	
	.form-group {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}
	
	.form-group.full-width {
		grid-column: 1 / -1;
	}
	
	.form-group label {
		font-weight: 500;
		color: #374151;
		font-size: 0.9rem;
	}
	
	.form-input,
	.form-textarea {
		padding: 0.75rem;
		border: 1px solid #d1d5db;
		border-radius: 6px;
		font-size: 0.9rem;
		transition: border-color 0.3s ease;
	}
	
	.form-input:focus,
	.form-textarea:focus {
		outline: none;
		border-color: #2563eb;
		box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
	}
	
	.form-textarea {
		resize: vertical;
		min-height: 80px;
	}
	
	.payment-methods {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}
	
	.payment-option {
		display: flex;
		align-items: center;
		gap: 1rem;
		padding: 1rem;
		border: 2px solid #e5e7eb;
		border-radius: 8px;
		cursor: pointer;
		transition: all 0.3s ease;
	}
	
	.payment-option:hover {
		border-color: #d1d5db;
		background: #f9fafb;
	}
	
	.payment-option input[type="radio"] {
		margin: 0;
	}
	
	.payment-option input[type="radio"]:checked + .payment-info {
		color: #2563eb;
	}
	
	.payment-option:has(input[type="radio"]:checked) {
		border-color: #2563eb;
		background: #eff6ff;
	}
	
	.payment-info {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}
	
	.payment-name {
		font-weight: 500;
		color: #1f2937;
	}
	
	.payment-desc {
		font-size: 0.8rem;
		color: #6b7280;
	}
	
	.order-summary {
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
	
	.order-item {
		display: flex;
		gap: 1rem;
		padding: 1rem 0;
		border-bottom: 1px solid #e5e7eb;
		margin-bottom: 1rem;
	}
	
	.item-image {
		width: 80px;
		height: 80px;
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
		font-size: 1.5rem;
		color: #9ca3af;
	}
	
	.item-details h4 {
		margin: 0 0 0.5rem 0;
		color: #1f2937;
		font-size: 1rem;
	}
	
	.item-details p {
		margin: 0 0 0.5rem 0;
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.item-price {
		font-weight: 600;
		color: #2563eb;
		font-size: 1rem;
	}
	
	.summary-totals {
		margin-bottom: 1.5rem;
	}
	
	.total-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.5rem 0;
		color: #6b7280;
	}
	
	.total-row.final {
		font-size: 1.1rem;
		font-weight: bold;
		color: #1f2937;
		border-top: 2px solid #e5e7eb;
		margin-top: 0.5rem;
		padding-top: 1rem;
	}
	
	.btn {
		width: 100%;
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
	
	.btn-primary {
		background: #2563eb;
		color: white;
	}
	
	.btn-primary:hover:not(:disabled) {
		background: #1d4ed8;
	}
	
	.btn-large {
		padding: 1rem;
		font-size: 1rem;
	}
	
	@media (max-width: 768px) {
		.checkout-content {
			grid-template-columns: 1fr;
		}
		
		.form-grid {
			grid-template-columns: 1fr;
		}
		
		.order-summary {
			position: static;
		}
	}
</style>

<script>
	import { createEventDispatcher, onMount } from 'svelte';
	import UserNavigation from './UserNavigation.svelte';
	import ProductList from './ProductList.svelte';
	import UserProfile from './UserProfile.svelte';
	import ShoppingCart from './ShoppingCart.svelte';
	import OrderList from './OrderList.svelte';
	import ProductDetail from './ProductDetail.svelte';
	import OrderDetail from './OrderDetail.svelte';
	import Checkout from './Checkout.svelte';
	import apiService from '../../services/api.js';
	
	const dispatch = createEventDispatcher();
	
	export let currentUser;
	
	let currentScreen = 'dashboard';
	let selectedProduct = null;
	let selectedOrder = null;
	let checkoutData = null;
	
	let cart = [];
	let isLoadingCart = false;
	
	onMount(() => {
		loadCart();
	});
	
	async function loadCart() {
		try {
			isLoadingCart = true;
			const response = await apiService.getCart();
			console.log('Cart API response:', response);
			
			// Handle the new cart structure from backend
			if (response.success && response.data && response.data.items) {
				// Transform backend cart items to frontend format
				cart = response.data.items.map(item => {
					console.log('Cart item from API:', item);
					console.log('Cart item.id type:', typeof item.id, 'value:', item.id);
					console.log('Cart item.product structure:', item.product);
					console.log('Cart item.product keys:', Object.keys(item.product));
					console.log('Cart item.product.image:', item.product.image);
					console.log('Cart item.product.images:', item.product.images);
					console.log('Cart item.product.imageUrl:', item.product.imageUrl);
					console.log('Cart item.product.photo:', item.product.photo);
					return {
						id: item.id,
						productId: item.product.id,
						name: item.product.name,
						description: item.product.description,
						price: parseFloat(item.product.price),
						image: item.product.image || item.product.images?.[0] || '',
						quantity: item.quantity,
						subtotal: item.subtotal,
						category: item.product.category?.name || 'Không xác định',
						stockQuantity: item.product.stockQuantity,
						reviewsCount: item.product.reviewsCount || 0,
						addedAt: item.addedAt || item.createdAt || new Date().toISOString()
					};
				});
				
				// Sort cart items by addedAt (newest first)
				cart.sort((a, b) => new Date(b.addedAt) - new Date(a.addedAt));
				console.log('Transformed cart:', cart);
			} else {
				cart = [];
			}
		} catch (error) {
			console.error('Failed to load cart:', error);
			// Keep empty cart on error
			cart = [];
		} finally {
			isLoadingCart = false;
		}
	}
	
	function navigateTo(event) {
		const screen = event.detail?.detail || event.detail || event;
		currentScreen = screen;
		selectedProduct = null;
		selectedOrder = null;
	}
	
	function handleLogout() {
		dispatch('logout');
	}
	
	function viewProduct(event) {
		// Extract product data from event
		const product = event.detail || event;
		selectedProduct = product;
		currentScreen = 'product-detail';
	}
	
	function handleBuyNow(event) {
		const { product, quantity } = event.detail;
		checkoutData = { 
			product, 
			quantity, 
			fromScreen: 'product-detail' 
		};
		currentScreen = 'checkout';
	}

	async function handleBuyAgain(event) {
		const order = event.detail;
		console.log('Buy again order:', order);
		
		try {
			// Add all items from the order to cart
			for (const item of order.items) {
				// Find product by name (this is a simplified approach)
				// In a real app, you'd want to store productId in order items
				await apiService.addToCart(item.productId || 1, item.quantity);
			}
			
			// Reload cart to show updated items
			await loadCart();
			
			// Switch to cart screen
			currentScreen = 'cart';
			
			console.log('Items added to cart successfully');
		} catch (error) {
			console.error('Failed to add items to cart:', error);
			alert('Không thể thêm sản phẩm vào giỏ hàng. Vui lòng thử lại sau.');
		}
	}

	function handleOrderCreated(event) {
		const order = event.detail;
		console.log('Order created:', order);
		
		// Navigate to orders page to show the new order
		currentScreen = 'orders';
		
		// Optionally reload orders to show the new one
		// This would require passing a reload function to OrderList
	}

	function handleOrderPlaced(event) {
		const { order, isCartCheckout } = event.detail;
		console.log('Order placed:', order, 'isCartCheckout:', isCartCheckout);
		
		// Clear cart if it was a cart checkout
		if (isCartCheckout) {
			cart = [];
		}
		
		// Navigate to orders page
		currentScreen = 'orders';
	}

	function handleCartCheckout(event) {
		const cartItems = event.detail;
		console.log('Cart checkout with items:', cartItems);
		
		checkoutData = {
			cartItems: cartItems,
			fromScreen: 'cart'
		};
		currentScreen = 'checkout';
	}
	
	function viewOrder(event) {
		// Extract order from CustomEvent
		const order = event.detail || event;
		console.log('UserDashboard viewOrder - event:', event);
		console.log('UserDashboard viewOrder - order:', order);
		selectedOrder = order;
		currentScreen = 'order-detail';
	}
	
	async function addToCart(event) {
		try {
			console.log('=== UserDashboard addToCart DEBUG START ===');
			console.log('UserDashboard addToCart - event:', event);
			console.log('UserDashboard addToCart - event.detail:', event.detail);
			
			// Extract product data from CustomEvent
			const product = event.detail;
			console.log('UserDashboard addToCart - product:', product);
			console.log('UserDashboard addToCart - product.id:', product.id, 'type:', typeof product.id);
			console.log('UserDashboard addToCart - product keys:', Object.keys(product));
			
			// ProductList should have already validated the ID, but double-check
			const productId = parseInt(product.id, 10);
			console.log('UserDashboard addToCart - productId:', productId, 'isNaN:', isNaN(productId));
			
			if (isNaN(productId) || productId <= 0) {
				throw new Error(`Invalid productId: ${product.id}`);
			}
			
			console.log('✅ UserDashboard addToCart - calling API with productId:', productId);
			await apiService.addToCart(productId, 1);
			// Reload cart from API
			await loadCart();
			console.log('=== UserDashboard addToCart DEBUG END (SUCCESS) ===');
		} catch (error) {
			console.error('❌ Failed to add to cart:', error);
			console.log('=== UserDashboard addToCart DEBUG END (ERROR) ===');
			// Fallback to local cart for offline mode
			const product = event.detail;
			const productId = parseInt(product.id, 10);
			const existingItem = cart.find(item => item.productId === productId);
			if (existingItem) {
				existingItem.quantity += 1;
			} else {
				// Ensure product has all required fields
				const cartItem = {
					id: Date.now(), // Temporary ID for local cart
					productId: isNaN(productId) ? 0 : productId,
					name: product.name || 'Tên sản phẩm không xác định',
					description: product.description || 'Mô tả không có',
					price: parseFloat(product.price) || 0,
					image: product.images?.[0] || product.image || '',
					quantity: 1
				};
				console.log('Adding to local cart:', cartItem);
				cart = [...cart, cartItem];
			}
		}
	}
	
	async function removeFromCart(event) {
		// Extract cartItemId from CustomEvent
		// ShoppingCart dispatches: cartItemId directly
		const cartItemId = event.detail || event;
		console.log('UserDashboard removeFromCart - event:', event);
		console.log('UserDashboard removeFromCart - event.detail:', event.detail);
		console.log('UserDashboard removeFromCart - cartItemId:', cartItemId);
		console.log('UserDashboard removeFromCart - cartItemId type:', typeof cartItemId);
		
		try {
			await apiService.removeFromCart(cartItemId);
			console.log('Successfully removed from cart via API');
			// Reload cart from API
			await loadCart();
		} catch (error) {
			console.error('Failed to remove from cart:', error);
			// Fallback to local cart for offline mode
			cart = cart.filter(item => item.id !== cartItemId);
			console.log('Removed from local cart as fallback');
		}
	}
	
	async function updateCartQuantity(event) {
		// Extract cartItemId and quantity from CustomEvent
		// ShoppingCart dispatches: { productId, quantity }
		const cartItemId = event.detail?.productId;
		const quantity = event.detail?.quantity;
		
		console.log('UserDashboard updateCartQuantity - event:', event);
		console.log('UserDashboard updateCartQuantity - cartItemId:', cartItemId, 'quantity:', quantity);
		
		try {
			const parsedQuantity = parseInt(quantity, 10);
			console.log('Updating cart quantity - cartItemId:', cartItemId, 'quantity:', parsedQuantity);
			
			if (parsedQuantity <= 0) {
				await removeFromCart(cartItemId);
			} else {
				await apiService.updateCartItem(cartItemId, parsedQuantity);
				// Reload cart from API
				await loadCart();
			}
		} catch (error) {
			console.error('Failed to update cart quantity:', error);
			// Fallback to local cart for offline mode
			const parsedQuantity = parseInt(quantity, 10);
			if (parsedQuantity <= 0) {
				cart = cart.filter(item => item.id !== cartItemId);
			} else {
				const item = cart.find(item => item.id === cartItemId);
				if (item) {
					item.quantity = parsedQuantity;
					cart = [...cart];
				}
			}
		}
	}
	
	async function clearCart() {
		try {
			await apiService.clearCart();
			cart = [];
		} catch (error) {
			console.error('Failed to clear cart:', error);
			// Fallback to local cart for offline mode
			cart = [];
		}
	}
	
	function getCartItemCount() {
		return cart.reduce((total, item) => total + item.quantity, 0);
	}
</script>

<div class="user-layout">
	<UserNavigation 
		{currentUser} 
		{currentScreen} 
		cartItemCount={getCartItemCount()}
		on:navigate={navigateTo}
		on:logout={handleLogout}
	/>
	
	<main class="user-main">
		{#if currentScreen === 'dashboard'}
			<ProductList on:viewProduct={viewProduct} on:addToCart={addToCart} />
		{:else if currentScreen === 'profile'}
			<UserProfile {currentUser} />
		{:else if currentScreen === 'cart'}
			<ShoppingCart 
				{cart}
				on:updateQuantity={updateCartQuantity}
				on:removeItem={removeFromCart}
				on:clearCart={clearCart}
				on:checkout={handleCartCheckout}
			/>
		{:else if currentScreen === 'orders'}
			<OrderList on:viewOrder={viewOrder} on:buyAgain={handleBuyAgain} />
		{:else if currentScreen === 'product-detail' && selectedProduct}
			<ProductDetail 
				product={selectedProduct} 
				on:addToCart={addToCart}
				on:buyNow={handleBuyNow}
				on:orderCreated={handleOrderCreated}
				on:back={() => navigateTo('dashboard')}
			/>
		{:else if currentScreen === 'order-detail' && selectedOrder}
			<OrderDetail 
				order={selectedOrder} 
				on:back={() => navigateTo('orders')}
			/>
		{:else if currentScreen === 'checkout' && checkoutData}
			<Checkout 
				product={checkoutData.product}
				quantity={checkoutData.quantity}
				cartItems={checkoutData.cartItems || []}
				on:back={() => navigateTo(checkoutData.fromScreen || 'product-detail')}
				on:orderPlaced={handleOrderPlaced}
			/>
		{:else if currentScreen === 'order-detail' && !selectedOrder}
			<div class="error-message">
				<h2>Lỗi: Không có dữ liệu đơn hàng</h2>
				<p>selectedOrder: {JSON.stringify(selectedOrder)}</p>
				<button on:click={() => navigateTo('orders')}>Quay lại danh sách đơn hàng</button>
			</div>
		{:else}
			<div class="error-message">
				<h2>Lỗi: Không tìm thấy màn hình</h2>
				<p>Màn hình: {currentScreen}</p>
			</div>
		{/if}
	</main>
</div>

<style>
	.user-layout {
		display: flex;
		min-height: 100vh;
		background: #f8fafc;
	}
	
	.user-main {
		flex: 1;
		padding: 2rem;
		overflow-y: auto;
		margin-left: 0; /* Default for mobile */
		transition: margin-left 0.3s ease;
	}
	
	@media (min-width: 769px) {
		.user-main {
			margin-left: 250px; /* For desktop */
		}
	}
</style>

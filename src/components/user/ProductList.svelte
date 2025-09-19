<script>
	import { onMount, createEventDispatcher } from 'svelte';
	import apiService from '../../services/api.js';
	
	const dispatch = createEventDispatcher();
	
	let products = [];
	let categories = [];
	let filteredProducts = [];
	let isLoading = true;
	let searchTerm = '';
	let selectedCategory = 'all';
	let sortBy = 'name';
	let error = null;
	
	onMount(() => {
		loadData();
	});
	
	async function loadData() {
		try {
			isLoading = true;
			error = null;
			
			// Load products and categories in parallel
			const [productsResponse, categoriesResponse] = await Promise.all([
				apiService.getProducts(),
				apiService.getCategories()
			]);
			
			// Handle API response structure
			console.log('Raw productsResponse:', productsResponse);
			console.log('Raw categoriesResponse:', categoriesResponse);
			
			// Extract products array from response - handle different response structures
			if (Array.isArray(productsResponse)) {
				// Backend returns array directly
				products = productsResponse;
			} else if (productsResponse.data) {
				// Backend returns { data: array } or { data: { products: array } }
				products = productsResponse.data.products || productsResponse.data;
			} else {
				products = [];
			}
			
			// Handle categories similarly
			if (Array.isArray(categoriesResponse)) {
				categories = categoriesResponse;
			} else if (categoriesResponse.data) {
				categories = categoriesResponse.data;
			} else {
				categories = [];
			}
			
			// Ensure products is an array
			if (!Array.isArray(products)) {
				console.error('Products is not an array:', products);
				products = [];
			}
			
			// Debug: Log product structure to verify data
			console.log('Products from API:', products);
			console.log('Products type:', typeof products, 'isArray:', Array.isArray(products));
			if (products.length > 0) {
				console.log('First product structure:', products[0]);
				console.log('First product ID:', products[0].id, 'type:', typeof products[0].id);
				console.log('First product keys:', Object.keys(products[0]));
				
				// Check for alternative ID fields
				const firstProduct = products[0];
				console.log('Alternative ID fields:', {
					id: firstProduct.id,
					_id: firstProduct._id,
					productId: firstProduct.productId,
					data_id: firstProduct.data?.id,
					data__id: firstProduct.data?._id
				});
			}
			
			// If API fails, fallback to mock data
			if (products.length === 0) {
				console.warn('API returned no products, using mock data');
				products = [
					{
						id: 1,
						name: "iPhone 15 Pro",
						price: 25000000,
						image: "/images/products/p_img1.png",
						category: { name: "Điện thoại" },
						reviewsCount: 12,
						stockQuantity: 10
					}
				];
				categories = [
					{ id: 1, name: "Điện thoại" },
					{ id: 2, name: "Laptop" }
				];
			}
			
			filteredProducts = products;
		} catch (err) {
			console.error('Failed to load data from API, using mock data:', err);
			error = 'Không thể tải dữ liệu từ server, đang sử dụng dữ liệu mẫu';
			
			// Fallback to mock data
			products = [
				{
					id: 1,
					name: "iPhone 15 Pro",
					price: 25000000,
					image: "/images/products/p_img1.png",
					category: { name: "Điện thoại" },
					reviewsCount: 12,
					stockQuantity: 10
				}
			];
			categories = [
				{ id: 1, name: "Điện thoại" },
				{ id: 2, name: "Laptop" }
			];
			filteredProducts = products;
		} finally {
			isLoading = false;
		}
	}
	
	$: filteredProducts = (() => {
		let filtered = products.filter(product => {
			const matchesSearch = product.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
								product.description.toLowerCase().includes(searchTerm.toLowerCase());
			const matchesCategory = selectedCategory === 'all' || 
			product.category?.name === selectedCategory || 
			product.category === selectedCategory;
			return matchesSearch && matchesCategory;
		});
		
		// Sort products
		filtered.sort((a, b) => {
			switch (sortBy) {
				case 'name':
					return a.name.localeCompare(b.name);
				case 'price-low':
					return a.price - b.price;
				case 'price-high':
					return b.price - a.price;
				case 'rating':
					return b.rating - a.rating;
				default:
					return 0;
			}
		});
		
		return filtered;
	})();
	
	function viewProduct(product) {
		console.log('viewProduct - product data:', product);
		console.log('viewProduct - product.id type:', typeof product.id, 'value:', product.id);
		console.log('viewProduct - product keys:', Object.keys(product));
		
		// Try to find valid ID in different possible fields
		const possibleId = product.id || product._id || product.productId;
		console.log('viewProduct - possibleId:', possibleId);
		
		// Ensure product has valid ID before dispatching
		if (!possibleId || isNaN(parseInt(possibleId, 10))) {
			console.error('Invalid product ID for viewProduct:', possibleId);
			console.error('Product structure:', product);
			return;
		}
		
		// Create a clean product object with valid ID
		const cleanProduct = {
			...product,
			id: parseInt(possibleId, 10)
		};
		
		console.log('viewProduct - cleanProduct:', cleanProduct);
		dispatch('viewProduct', cleanProduct);
	}
	
	function addToCart(product) {
		console.log('=== addToCart DEBUG START ===');
		console.log('addToCart - product data:', product);
		console.log('addToCart - product.id type:', typeof product.id, 'value:', product.id);
		console.log('addToCart - product keys:', Object.keys(product));
		
		// Try to find valid ID in different possible fields
		const possibleId = product.id || product._id || product.productId;
		console.log('addToCart - possibleId:', possibleId);
		console.log('addToCart - possibleId type:', typeof possibleId);
		
		// Check if possibleId is valid
		const parsedId = parseInt(possibleId, 10);
		console.log('addToCart - parsedId:', parsedId);
		console.log('addToCart - isNaN(parsedId):', isNaN(parsedId));
		console.log('addToCart - parsedId > 0:', parsedId > 0);
		
		// Ensure product has valid ID before dispatching
		if (!possibleId || isNaN(parsedId) || parsedId <= 0) {
			console.error('❌ Invalid product ID for addToCart:', possibleId);
			console.error('❌ Product structure:', product);
			console.error('❌ All possible ID fields:', {
				id: product.id,
				_id: product._id,
				productId: product.productId,
				data_id: product.data?.id,
				data__id: product.data?._id
			});
			console.log('=== addToCart DEBUG END (ERROR) ===');
			return;
		}
		
		// Create a clean product object with valid ID
		const cleanProduct = {
			...product,
			id: parsedId
		};
		
		console.log('✅ addToCart - cleanProduct:', cleanProduct);
		console.log('✅ addToCart - cleanProduct.id:', cleanProduct.id, 'type:', typeof cleanProduct.id);
		console.log('=== addToCart DEBUG END (SUCCESS) ===');
		dispatch('addToCart', cleanProduct);
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
</script>

<div class="product-list">
	<header class="page-header">
		<h1>Danh sách sản phẩm</h1>
		<p>Khám phá các sản phẩm tuyệt vời</p>
	</header>
	
	<div class="filters-toolbar">
		<div class="search-box">
			<input
				type="text"
				placeholder="Tìm kiếm sản phẩm..."
				bind:value={searchTerm}
				class="form-input"
			/>
		</div>
		
		<div class="filters">
			<select bind:value={selectedCategory} class="form-input">
				<option value="all">Tất cả danh mục</option>
				{#each categories as category}
					<option value={category.name}>{category.name}</option>
				{/each}
			</select>
			
			<select bind:value={sortBy} class="form-input">
				<option value="name">Sắp xếp theo tên</option>
				<option value="price-low">Giá thấp đến cao</option>
				<option value="price-high">Giá cao đến thấp</option>
				<option value="rating">Đánh giá cao nhất</option>
			</select>
		</div>
	</div>
	
	{#if error}
		<div class="error-message">
			<div class="error-icon">⚠️</div>
			<h3>Lỗi tải dữ liệu</h3>
			<p>{error}</p>
			<button class="btn btn-primary" on:click={loadData}>Thử lại</button>
		</div>
	{:else if isLoading}
		<div class="loading">
			<div class="loading-spinner"></div>
			<p>Đang tải sản phẩm...</p>
		</div>
	{:else}
		<div class="products-grid">
			{#each filteredProducts as product}
				<div class="product-card" on:click={() => viewProduct(product)} on:keydown={(e) => e.key === 'Enter' && viewProduct(product)} tabindex="0" role="button">
					<div class="product-image">
						{#if product.images && product.images.length > 0}
							<img src={product.images[0]} alt={product.name} />
						{:else if product.image}
							<img src={product.image} alt={product.name} />
						{:else}
							<div class="placeholder-image">
								<span>👕</span>
							</div>
						{/if}
						<div class="product-badge">
							<span class="category-badge">{product.category?.name || product.category || 'Không xác định'}</span>
						</div>
					</div>
					
					<div class="product-content">
						<h3 class="product-title">{product.name}</h3>
						<p class="product-description">{product.description}</p>
						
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
						
						<div class="product-stock">
							{#if (product.stockQuantity || product.stock) > 0}
								<span class="stock-available">Còn {product.stockQuantity || product.stock} sản phẩm</span>
							{:else}
								<span class="stock-out">Hết hàng</span>
							{/if}
						</div>
					</div>
					
					<div class="product-actions">
						<button 
							class="btn btn-primary" 
							on:click|stopPropagation={() => addToCart(product)}
							disabled={(product.stockQuantity || product.stock) === 0}
						>
							{(product.stockQuantity || product.stock) === 0 ? 'Hết hàng' : 'Thêm vào giỏ'}
						</button>
					</div>
				</div>
			{/each}
		</div>
		
		{#if filteredProducts.length === 0}
			<div class="empty-state">
				<div class="empty-icon">🔍</div>
				<h3>Không tìm thấy sản phẩm</h3>
				<p>Hãy thử thay đổi từ khóa tìm kiếm hoặc bộ lọc</p>
			</div>
		{/if}
	{/if}
</div>

<style>
	.product-list {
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
	
	.filters-toolbar {
		display: flex;
		gap: 1rem;
		margin-bottom: 2rem;
		align-items: center;
		flex-wrap: wrap;
	}
	
	.search-box {
		flex: 1;
		min-width: 300px;
	}
	
	.filters {
		display: flex;
		gap: 1rem;
	}
	
	.products-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
		gap: 1.5rem;
		padding-left: 0; /* Default for mobile */
		transition: padding-left 0.3s ease;
	}
	
	@media (min-width: 769px) {
		.products-grid {
			padding-left: 0; /* No extra padding needed on desktop */
		}
	}
	
	.product-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		overflow: hidden;
		border: 1px solid #e5e7eb;
		transition: all 0.3s ease;
		cursor: pointer;
		outline: none;
		display: flex;
		flex-direction: column;
		height: 100%;
	}
	
	.product-card:hover,
	.product-card:focus {
		transform: translateY(-4px);
		box-shadow: 0 8px 25px rgba(0,0,0,0.1);
	}
	
	.product-image {
		height: 200px;
		background: #f3f4f6;
		display: flex;
		align-items: center;
		justify-content: center;
		position: relative;
		overflow: hidden;
	}
	
	.product-image img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}
	
	.placeholder-image {
		font-size: 3rem;
		color: #9ca3af;
	}
	
	.product-badge {
		position: absolute;
		top: 0.5rem;
		left: 0.5rem;
	}
	
	.category-badge {
		background: #2563eb;
		color: white;
		padding: 0.25rem 0.75rem;
		border-radius: 12px;
		font-size: 0.8rem;
		font-weight: 500;
	}
	
	.product-content {
		padding: 1.5rem;
		flex: 1;
		display: flex;
		flex-direction: column;
	}
	
	.product-title {
		margin: 0 0 0.5rem 0;
		color: #1f2937;
		font-size: 1.1rem;
		font-weight: 600;
		line-height: 1.4;
	}
	
	.product-description {
		color: #6b7280;
		font-size: 0.9rem;
		line-height: 1.5;
		margin-bottom: 1rem;
		display: -webkit-box;
		-webkit-line-clamp: 2;
		-webkit-box-orient: vertical;
		line-clamp: 2;
		overflow: hidden;
		flex: 1;
		min-height: 2.5rem; /* Đảm bảo chiều cao tối thiểu cho 2 dòng */
	}
	
	.product-rating {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 1rem;
	}
	
	.stars {
		display: flex;
		gap: 0.125rem;
	}
	
	.star {
		color: #d1d5db;
		font-size: 1rem;
	}
	
	.star.filled {
		color: #fbbf24;
	}
	
	.rating-text {
		color: #6b7280;
		font-size: 0.8rem;
	}
	
	.product-price {
		margin-bottom: 0.5rem;
	}
	
	.price-compare {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.25rem;
	}
	
	.original-price {
		font-size: 1rem;
		color: #9ca3af;
		text-decoration: line-through;
	}
	
	.discount-badge {
		background: #ef4444;
		color: white;
		padding: 0.125rem 0.375rem;
		border-radius: 4px;
		font-size: 0.7rem;
		font-weight: bold;
	}
	
	.current-price {
		font-size: 1.25rem;
		font-weight: bold;
		color: #2563eb;
	}
	
	.product-stock {
		margin-bottom: 1rem;
	}
	
	.stock-available {
		color: #059669;
		font-size: 0.9rem;
		font-weight: 500;
	}
	
	.stock-out {
		color: #dc2626;
		font-size: 0.9rem;
		font-weight: 500;
	}
	
	.product-actions {
		padding: 0 1.5rem 1.5rem;
		margin-top: auto; /* Đẩy nút xuống dưới cùng */
	}
	
	.btn {
		width: 100%;
		padding: 0.75rem;
		border: none;
		border-radius: 6px;
		font-weight: 500;
		cursor: pointer;
		transition: all 0.3s ease;
	}
	
	.btn:disabled {
		background: #e5e7eb;
		color: #9ca3af;
		cursor: not-allowed;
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
	}
	
	.empty-icon {
		font-size: 4rem;
		margin-bottom: 1rem;
	}
	
	.empty-state h3 {
		color: #1f2937;
		margin-bottom: 0.5rem;
	}
	
	.empty-state p {
		color: #6b7280;
	}
	
	.error-message {
		text-align: center;
		padding: 4rem 2rem;
		background: #fef2f2;
		border: 1px solid #fecaca;
		border-radius: 12px;
		margin: 2rem 0;
	}
	
	.error-icon {
		font-size: 3rem;
		margin-bottom: 1rem;
	}
	
	.error-message h3 {
		color: #dc2626;
		margin-bottom: 0.5rem;
		font-size: 1.25rem;
	}
	
	.error-message p {
		color: #7f1d1d;
		margin-bottom: 1.5rem;
	}
	
	@media (max-width: 768px) {
		.filters-toolbar {
			flex-direction: column;
			align-items: stretch;
		}
		
		.search-box {
			min-width: auto;
		}
		
		.filters {
			flex-direction: column;
		}
		
		.products-grid {
			grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
		}
	}
</style>

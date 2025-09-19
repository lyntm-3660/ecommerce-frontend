<script>
	import { onMount } from 'svelte';
	import adminApiService from '../../services/adminApi.js';
	
	let products = [];
	let categories = [];
	let isLoading = true;
	let searchTerm = '';
	let selectedCategory = 'all';
	let selectedStatus = 'all';
	let showAddModal = false;
	let editingProduct = null;
	let error = '';
	
	let newProduct = {
		name: '',
		description: '',
		price: 0,
		categoryId: '',
		image: '',
		stock: 0,
		status: 'active'
	};
	
	onMount(() => {
		loadData();
	});
	
	async function loadData() {
		try {
			isLoading = true;
			error = '';
			
			// Load categories and products in parallel
			const [categoriesResponse, productsResponse] = await Promise.all([
				adminApiService.getCategories(),
				adminApiService.getProducts({
					...(searchTerm && { search: searchTerm }),
					...(selectedCategory !== 'all' && { categoryId: selectedCategory }),
					...(selectedStatus !== 'all' && { status: selectedStatus })
				})
			]);
			
			console.log('Categories API response:', categoriesResponse);
			console.log('Products API response:', productsResponse);
			console.log('Products API response type:', typeof productsResponse);
			console.log('Products API response keys:', Object.keys(productsResponse || {}));
			
			// Handle categories response
			if (categoriesResponse.success && categoriesResponse.data) {
				categories = Array.isArray(categoriesResponse.data) ? categoriesResponse.data : categoriesResponse.data.categories || [];
			} else if (Array.isArray(categoriesResponse)) {
				categories = categoriesResponse;
			} else if (categoriesResponse.categories) {
				categories = categoriesResponse.categories;
			} else {
				categories = [];
			}
			
			// Handle products response
			if (productsResponse.success && productsResponse.data) {
				// Handle nested data structure: response.data.data
				if (productsResponse.data.data && Array.isArray(productsResponse.data.data)) {
					products = productsResponse.data.data;
				} else if (Array.isArray(productsResponse.data)) {
					products = productsResponse.data;
				} else if (productsResponse.data.products) {
					products = productsResponse.data.products;
				} else {
					products = [];
				}
			} else if (Array.isArray(productsResponse)) {
				products = productsResponse;
			} else if (productsResponse.products) {
				products = productsResponse.products;
			} else {
				products = [];
			}
			
			console.log('Loaded categories:', categories);
			console.log('Loaded products:', products);
		} catch (err) {
			console.error('Failed to load data:', err);
			error = 'Không thể tải dữ liệu. Vui lòng thử lại sau.';
			
			// Fallback to mock data for development
			categories = [
				{ id: 1, name: 'Nam' },
				{ id: 2, name: 'Nữ' },
				{ id: 3, name: 'Trẻ em' }
			];
			
			products = [
				{
					id: 1,
					name: 'Áo thun nam cổ tròn cotton',
					description: 'Áo thun nam chất liệu cotton 100% thoáng mát, thiết kế đơn giản dễ phối đồ',
					price: 250000,
					categoryId: 1,
					categoryName: 'Nam',
					image: '/images/products/p_img1.png',
					stock: 50,
					status: 'active',
					createdAt: '2024-01-15',
					rating: 4.5,
					reviews: 128
				},
				{
					id: 2,
					name: 'Áo thun nam cổ tròn cotton',
					description: 'Áo thun nam chất liệu cotton 100% thoáng mát, thiết kế đơn giản dễ phối đồ',
					price: 250000,
					categoryId: 1,
					categoryName: 'Nam',
					image: '/images/products/p_img2.png',
					stock: 35,
					status: 'active',
					createdAt: '2024-01-14',
					rating: 4.3,
					reviews: 95,
					images: [
						'/images/products/p_img2.png',
						'/images/products/p_img2_1.png',
						'/images/products/p_img2_2.png',
						'/images/products/p_img2_3.png',
						'/images/products/p_img2_4.png'
					]
				},
				{
					id: 3,
					name: 'Quần jean nam ống thẳng',
					description: 'Quần jean nam ống thẳng chất liệu denim cao cấp, form dáng chuẩn',
					price: 450000,
					categoryId: 1,
					categoryName: 'Nam',
					image: '/images/products/p_img3.png',
					stock: 25,
					status: 'active',
					createdAt: '2024-01-13',
					rating: 4.7,
					reviews: 156
				},
				{
					id: 4,
					name: 'Váy nữ dài tay cổ chữ V',
					description: 'Váy nữ dài tay cổ chữ V thiết kế thanh lịch, phù hợp cho công sở',
					price: 380000,
					categoryId: 2,
					categoryName: 'Nữ',
					image: '/images/products/p_img4.png',
					stock: 0,
					status: 'inactive',
					createdAt: '2024-01-12',
					rating: 4.2,
					reviews: 87
				},
				{
					id: 5,
					name: 'Áo sơ mi nam dài tay',
					description: 'Áo sơ mi nam dài tay chất liệu cotton cao cấp, form dáng chuẩn',
					price: 320000,
					categoryId: 1,
					categoryName: 'Nam',
					image: '/images/products/p_img5.png',
					stock: 40,
					status: 'active',
					createdAt: '2024-01-11',
					rating: 4.6,
					reviews: 203
				},
				{
					id: 6,
					name: 'Đầm nữ ngắn tay cổ tròn',
					description: 'Đầm nữ ngắn tay cổ tròn thiết kế trẻ trung, phù hợp cho mùa hè',
					price: 280000,
					categoryId: 2,
					categoryName: 'Nữ',
					image: '/images/products/p_img6.png',
					stock: 30,
					status: 'active',
					createdAt: '2024-01-10',
					rating: 4.4,
					reviews: 142
				}
			];
		} finally {
			isLoading = false;
		}
	}
	
	$: filteredProducts = products.filter(product => {
		const matchesSearch = !searchTerm || product.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
							product.description.toLowerCase().includes(searchTerm.toLowerCase());
		const matchesCategory = selectedCategory === 'all' || product.categoryId == selectedCategory;
		const matchesStatus = selectedStatus === 'all' || product.status === selectedStatus;
		return matchesSearch && matchesCategory && matchesStatus;
	});

	// Function to handle category selection
	function selectCategory(categoryId) {
		selectedCategory = categoryId;
		loadData(); // Reload data with new category filter
	}
	
	function openAddModal() {
		editingProduct = null;
		newProduct = {
			name: '',
			description: '',
			price: 0,
			categoryId: '',
			image: '',
			stock: 0,
			status: 'active'
		};
		showAddModal = true;
	}
	
	function openEditModal(product) {
		editingProduct = product;
		newProduct = { ...product };
		showAddModal = true;
	}
	
	function closeModal() {
		showAddModal = false;
		editingProduct = null;
	}
	
	async function saveProduct() {
		try {
			if (editingProduct) {
				// Update existing product
				await adminApiService.updateProduct(editingProduct.id, newProduct);
				const index = products.findIndex(p => p.id === editingProduct.id);
				const category = categories.find(c => c.id == newProduct.categoryId);
				products[index] = { 
					...newProduct, 
					categoryName: category ? category.name : 'Unknown'
				};
				console.log('Product updated successfully');
			} else {
				// Add new product
				const response = await adminApiService.createProduct(newProduct);
				console.log('Product created response:', response);
				
				// Add to local array with response data
				const category = categories.find(c => c.id == newProduct.categoryId);
				const createdProduct = {
					...newProduct,
					id: response.data?.id || response.id || Date.now(),
					createdAt: new Date().toISOString().split('T')[0],
					rating: 0,
					reviews: 0,
					categoryName: category ? category.name : 'Unknown'
				};
				products = [...products, createdProduct];
				console.log('Product created successfully');
			}
			closeModal();
		} catch (err) {
			console.error('Failed to save product:', err);
			alert('Không thể lưu sản phẩm. Vui lòng thử lại sau.');
		}
	}
	
	async function deleteProduct(productId) {
		if (confirm('Bạn có chắc chắn muốn xóa sản phẩm này?')) {
			try {
				await adminApiService.deleteProduct(productId);
				products = products.filter(p => p.id !== productId);
				console.log('Product deleted successfully');
			} catch (err) {
				console.error('Failed to delete product:', err);
				alert('Không thể xóa sản phẩm. Vui lòng thử lại sau.');
			}
		}
	}
	
	function toggleProductStatus(productId) {
		const product = products.find(p => p.id === productId);
		if (product) {
			product.status = product.status === 'active' ? 'inactive' : 'active';
			products = [...products];
		}
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
</script>

<div class="product-management">
	<header class="page-header">
		<h1>Quản lý sản phẩm</h1>
		<p>Thêm, sửa, xóa sản phẩm</p>
		<button class="refresh-btn" on:click={loadData} disabled={isLoading}>
			{isLoading ? '⏳' : '🔄'} {isLoading ? 'Đang tải...' : 'Làm mới'}
		</button>
	</header>
	
	{#if error}
		<div class="error-message">
			<p>⚠️ {error}</p>
		</div>
	{/if}
	
	<div class="management-toolbar">
		<div class="search-filters">
			<div class="search-box">
				<input
					type="text"
					placeholder="Tìm kiếm sản phẩm..."
					bind:value={searchTerm}
					class="form-input"
				/>
			</div>
			
			<!-- Category filter buttons -->
			<div class="category-filters">
				<button 
					class="category-btn" 
					class:active={selectedCategory === 'all'}
					on:click={() => selectCategory('all')}
				>
					Tất cả
				</button>
				{#each categories as category}
					<button 
						class="category-btn" 
						class:active={selectedCategory == category.id}
						on:click={() => selectCategory(category.id)}
					>
						{category.name}
					</button>
				{/each}
			</div>
			
			<select bind:value={selectedCategory} class="form-input">
				<option value="all">Tất cả danh mục</option>
				{#each categories as category}
					<option value={category.id}>{category.name}</option>
				{/each}
			</select>
			
			<select bind:value={selectedStatus} class="form-input">
				<option value="all">Tất cả trạng thái</option>
				<option value="active">Hoạt động</option>
				<option value="inactive">Không hoạt động</option>
			</select>
		</div>
		
		<button class="btn btn-primary" on:click={openAddModal}>
			+ Thêm sản phẩm
		</button>
	</div>
	
	{#if isLoading}
		<div class="loading">
			<div class="loading-spinner"></div>
			<p>Đang tải danh sách sản phẩm...</p>
		</div>
	{:else}
		<div class="products-grid">
			{#each filteredProducts as product}
				<div class="product-card">
					<div class="product-image">
						{#if product.images && product.images.length > 0}
							<img src={product.images[0]} alt={product.name} />
						{:else if product.image}
							<img src={product.image} alt={product.name} />
						{:else}
							<div class="placeholder-image">
								<span>📱</span>
							</div>
						{/if}
						<div class="product-status">
							<span class="status-badge" class:active={product.isActive === true || product.isActive === 1}>
								{product.isActive === true || product.isActive === 1 ? 'Hoạt động' : 'Không hoạt động'}
							</span>
						</div>
					</div>
					
					<div class="product-content">
						<div class="product-header">
							<h3>{product.name}</h3>
							<span class="product-category">{product.categoryName}</span>
						</div>
						
						<p class="product-description">{product.description}</p>
						
						<div class="product-price">
							{formatCurrency(product.price)}
						</div>
						
						<div class="product-stock">
							<span class="stock-label">Tồn kho:</span>
							<span class="stock-value" class:out-of-stock={(product.stockQuantity || product.stock) === 0}>
								{product.stockQuantity || product.stock} sản phẩm
							</span>
						</div>
						
						<div class="product-rating">
							<span class="rating-stars">⭐ {product.rating || 0}</span>
							<span class="rating-reviews">({product.reviews || 0} đánh giá)</span>
						</div>
					</div>
					
					<div class="product-actions">
						<button class="btn btn-secondary btn-sm" on:click={() => openEditModal(product)}>
							Chỉnh sửa
						</button>
						<button 
							class="btn btn-sm" 
							class:btn-primary={product.isActive === false || product.isActive === 0}
							class:btn-secondary={product.isActive === true || product.isActive === 1}
							on:click={() => toggleProductStatus(product.id)}
						>
							{product.isActive === true || product.isActive === 1 ? 'Vô hiệu hóa' : 'Kích hoạt'}
						</button>
						<button class="btn btn-danger btn-sm" on:click={() => deleteProduct(product.id)}>
							Xóa
						</button>
					</div>
				</div>
			{/each}
		</div>
	{/if}
	
	{#if showAddModal}
		<div class="modal-overlay" on:click={closeModal}>
			<div class="modal" on:click|stopPropagation>
				<div class="modal-header">
					<h3>{editingProduct ? 'Chỉnh sửa sản phẩm' : 'Thêm sản phẩm mới'}</h3>
					<button class="close-btn" on:click={closeModal}>×</button>
				</div>
				
				<div class="modal-body">
					<form on:submit|preventDefault={saveProduct}>
						<div class="form-group">
							<label class="form-label">Tên sản phẩm</label>
							<input type="text" class="form-input" bind:value={newProduct.name} required />
						</div>
						
						<div class="form-group">
							<label class="form-label">Mô tả</label>
							<textarea 
								class="form-input" 
								bind:value={newProduct.description} 
								rows="3"
								placeholder="Nhập mô tả sản phẩm"
							></textarea>
						</div>
						
						<div class="form-row">
							<div class="form-group">
								<label class="form-label">Giá (VNĐ)</label>
								<input 
									type="number" 
									class="form-input" 
									bind:value={newProduct.price} 
									min="0"
									required
								/>
							</div>
							
							<div class="form-group">
								<label class="form-label">Số lượng tồn kho</label>
								<input 
									type="number" 
									class="form-input" 
									bind:value={newProduct.stock} 
									min="0"
									required
								/>
							</div>
						</div>
						
						<div class="form-row">
							<div class="form-group">
								<label class="form-label">Danh mục</label>
								<select class="form-input" bind:value={newProduct.categoryId} required>
									<option value="">Chọn danh mục</option>
									{#each categories as category}
										<option value={category.id}>{category.name}</option>
									{/each}
								</select>
							</div>
							
							<div class="form-group">
								<label class="form-label">Trạng thái</label>
								<select class="form-input" bind:value={newProduct.status}>
									<option value="active">Hoạt động</option>
									<option value="inactive">Không hoạt động</option>
								</select>
							</div>
						</div>
						
						<div class="form-group">
							<label class="form-label">Hình ảnh (URL)</label>
							<input type="url" class="form-input" bind:value={newProduct.image} placeholder="https://example.com/image.jpg" />
						</div>
						
						<div class="modal-actions">
							<button type="button" class="btn btn-secondary" on:click={closeModal}>
								Hủy
							</button>
							<button type="submit" class="btn btn-primary">
								{editingProduct ? 'Cập nhật' : 'Thêm mới'}
							</button>
						</div>
					</form>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.product-management {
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
	
	.refresh-btn {
		background: #3b82f6;
		color: white;
		border: none;
		padding: 0.5rem 1rem;
		border-radius: 0.375rem;
		cursor: pointer;
		font-size: 0.875rem;
		margin-top: 1rem;
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}
	
	.refresh-btn:hover:not(:disabled) {
		background: #2563eb;
	}
	
	.refresh-btn:disabled {
		background: #9ca3af;
		cursor: not-allowed;
	}
	
	.error-message {
		background: #fef2f2;
		border: 1px solid #fecaca;
		color: #dc2626;
		padding: 1rem;
		border-radius: 0.375rem;
		margin: 1rem 0;
	}
	
	.management-toolbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 2rem;
		gap: 1rem;
	}
	
	.search-filters {
		display: flex;
		gap: 1rem;
		align-items: center;
		flex-wrap: wrap;
	}

	.category-filters {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.category-btn {
		padding: 0.5rem 1rem;
		border: 1px solid #d1d5db;
		background: white;
		border-radius: 0.375rem;
		cursor: pointer;
		transition: all 0.2s;
		font-size: 0.875rem;
	}

	.category-btn:hover {
		background: #f3f4f6;
		border-color: #9ca3af;
	}

	.category-btn.active {
		background: #3b82f6;
		color: white;
		border-color: #3b82f6;
	}
	
	.search-box {
		flex: 1;
		min-width: 250px;
	}
	
	.products-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
		gap: 1.5rem;
	}
	
	.product-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		overflow: hidden;
		border: 1px solid #e5e7eb;
		transition: transform 0.3s ease;
	}
	
	.product-card:hover {
		transform: translateY(-2px);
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
	
	.product-status {
		position: absolute;
		top: 0.5rem;
		right: 0.5rem;
	}
	
	.status-badge {
		padding: 0.25rem 0.75rem;
		border-radius: 12px;
		font-size: 0.8rem;
		font-weight: 500;
		background: #fee2e2;
		color: #dc2626;
	}
	
	.status-badge.active {
		background: #d1fae5;
		color: #065f46;
	}
	
	.product-content {
		padding: 1.5rem;
	}
	
	.product-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1rem;
	}
	
	.product-header h3 {
		margin: 0;
		color: #1f2937;
		font-size: 1.1rem;
		flex: 1;
	}
	
	.product-category {
		background: #e5e7eb;
		color: #374151;
		padding: 0.25rem 0.5rem;
		border-radius: 4px;
		font-size: 0.8rem;
		margin-left: 0.5rem;
	}
	
	.product-description {
		color: #6b7280;
		margin-bottom: 1rem;
		line-height: 1.5;
		font-size: 0.9rem;
	}
	
	.product-price {
		font-size: 1.25rem;
		font-weight: bold;
		color: #2563eb;
		margin-bottom: 1rem;
	}
	
	.product-stock {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		padding: 0.75rem;
		background: #f9fafb;
		border-radius: 6px;
	}
	
	.stock-label {
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.stock-value {
		font-weight: 600;
		color: #1f2937;
	}
	
	.stock-value.out-of-stock {
		color: #dc2626;
	}
	
	.product-rating {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		padding: 0.75rem;
		background: #f9fafb;
		border-radius: 6px;
	}
	
	.rating-stars {
		color: #f59e0b;
		font-weight: 600;
		font-size: 0.9rem;
	}
	
	.rating-reviews {
		color: #6b7280;
		font-size: 0.8rem;
	}
	
	.product-actions {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}
	
	.btn-sm {
		padding: 0.375rem 0.75rem;
		font-size: 0.8rem;
		flex: 1;
		min-width: 80px;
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
	
	.modal-overlay {
		position: fixed;
		top: 0;
		left: 0;
		right: 0;
		bottom: 0;
		background: rgba(0,0,0,0.5);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 1000;
	}
	
	.modal {
		background: white;
		border-radius: 12px;
		width: 90%;
		max-width: 600px;
		max-height: 90vh;
		overflow-y: auto;
	}
	
	.modal-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 1.5rem;
		border-bottom: 1px solid #e5e7eb;
	}
	
	.modal-header h3 {
		margin: 0;
		color: #1f2937;
	}
	
	.close-btn {
		background: none;
		border: none;
		font-size: 1.5rem;
		cursor: pointer;
		color: #6b7280;
		padding: 0;
		width: 30px;
		height: 30px;
		display: flex;
		align-items: center;
		justify-content: center;
	}
	
	.modal-body {
		padding: 1.5rem;
	}
	
	.form-group {
		margin-bottom: 1rem;
	}
	
	.form-row {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}
	
	.modal-actions {
		display: flex;
		gap: 1rem;
		justify-content: flex-end;
		margin-top: 2rem;
	}
	
	@media (max-width: 768px) {
		.management-toolbar {
			flex-direction: column;
			align-items: stretch;
		}
		
		.search-filters {
			flex-direction: column;
		}
		
		.search-box {
			min-width: auto;
		}
		
		.products-grid {
			grid-template-columns: 1fr;
		}
		
		.product-actions {
			flex-direction: column;
		}
		
		.btn-sm {
			flex: none;
		}
		
		.form-row {
			grid-template-columns: 1fr;
		}
	}
</style>

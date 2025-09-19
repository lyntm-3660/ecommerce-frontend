<script>
	import { onMount } from 'svelte';
	import adminApiService from '../../services/adminApi.js';
	
	let categories = [];
	let isLoading = true;
	let searchTerm = '';
	let showAddModal = false;
	let editingCategory = null;
	let selectedCategory = null;
	let showProductsModal = false;
	let categoryProducts = [];
	let error = '';
	
	let newCategory = {
		name: '',
		description: '',
		image: '',
		status: 'active'
	};
	
	onMount(() => {
		loadCategories();
	});
	
	async function loadCategories() {
		try {
			isLoading = true;
			error = '';
			
			const response = await adminApiService.getCategories();
			console.log('Categories API response:', response);
			
			// Handle API response structure
			if (Array.isArray(response)) {
				categories = response;
			} else if (response.success && response.data) {
				categories = Array.isArray(response.data) ? response.data : response.data.categories || [];
			} else {
				categories = [];
			}
			
			console.log('Loaded categories:', categories);
		} catch (err) {
			console.error('Failed to load categories:', err);
			error = 'Không thể tải danh sách danh mục. Vui lòng thử lại sau.';
			
			// Fallback to mock data for development
			categories = [
				{
					id: 1,
					name: 'Nam',
					description: 'Thời trang nam giới - áo thun, quần jean, áo sơ mi',
					image: '/images/products/p_img2.png',
					status: 'active',
					productCount: 0,
					createdAt: '2024-01-01',
					subcategories: ['Topwear', 'Bottomwear', 'Winterwear']
				},
				{
					id: 2,
					name: 'Nữ',
					description: 'Thời trang nữ giới - váy, đầm, áo thun, quần short',
					image: '/images/products/p_img1.png',
					status: 'active',
					productCount: 0,
					createdAt: '2024-01-02',
					subcategories: ['Topwear', 'Bottomwear', 'Winterwear']
				},
				{
					id: 3,
					name: 'Trẻ em',
					description: 'Thời trang trẻ em - quần áo cho bé trai và bé gái',
					image: '/images/products/p_img6.png',
					status: 'active',
					productCount: 0,
					createdAt: '2024-01-03',
					subcategories: ['Topwear', 'Bottomwear']
				}
			];
		} finally {
			isLoading = false;
		}
	}
	
	$: filteredCategories = categories.filter(category => 
		category.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
		category.description.toLowerCase().includes(searchTerm.toLowerCase())
	);
	
	function openAddModal() {
		editingCategory = null;
		newCategory = {
			name: '',
			description: '',
			image: '',
			status: 'active'
		};
		showAddModal = true;
	}
	
	function openEditModal(category) {
		editingCategory = category;
		newCategory = { ...category };
		showAddModal = true;
	}
	
	function closeModal() {
		showAddModal = false;
		editingCategory = null;
	}
	
	async function saveCategory() {
		try {
			if (editingCategory) {
				// Update existing category
				await adminApiService.updateCategory(editingCategory.id, newCategory);
				const index = categories.findIndex(c => c.id === editingCategory.id);
				categories[index] = { ...categories[index], ...newCategory };
				console.log('Category updated successfully');
			} else {
				// Add new category
				const response = await adminApiService.createCategory(newCategory);
				console.log('Category created:', response);
				// Reload categories to get the new one with proper ID
				await loadCategories();
			}
			closeModal();
			resetForm();
		} catch (err) {
			console.error('Failed to save category:', err);
			alert('Không thể lưu danh mục. Vui lòng thử lại sau.');
		}
	}
	
	async function deleteCategory(categoryId) {
		if (confirm('Bạn có chắc chắn muốn xóa danh mục này?')) {
			try {
				await adminApiService.deleteCategory(categoryId);
				categories = categories.filter(c => c.id !== categoryId);
				console.log('Category deleted successfully');
			} catch (err) {
				console.error('Failed to delete category:', err);
				alert('Không thể xóa danh mục. Vui lòng thử lại sau.');
			}
		}
	}
	
	function toggleCategoryStatus(categoryId) {
		const category = categories.find(c => c.id === categoryId);
		if (category) {
			category.status = category.status === 'active' ? 'inactive' : 'active';
			categories = [...categories];
		}
	}
	
	async function viewCategoryProducts(category) {
		selectedCategory = category;
		showProductsModal = true;
		
		try {
			// Load products by category from API
			const response = await adminApiService.getProducts({
				categoryId: category.id
			});
			
			console.log('Products by category API response:', response);
			
			// Handle API response structure
			if (response.success && response.data) {
				if (response.data.data && Array.isArray(response.data.data)) {
					categoryProducts = response.data.data;
				} else if (Array.isArray(response.data)) {
					categoryProducts = response.data;
				} else if (response.data.products) {
					categoryProducts = response.data.products;
				} else {
					categoryProducts = [];
				}
			} else if (Array.isArray(response)) {
				categoryProducts = response;
			} else {
				categoryProducts = [];
			}
			
			console.log('Loaded category products:', categoryProducts);
		} catch (err) {
			console.error('Failed to load category products:', err);
			categoryProducts = [];
		}
	}
	
	function closeProductsModal() {
		showProductsModal = false;
		selectedCategory = null;
		categoryProducts = [];
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
</script>

<div class="category-management">
	<header class="page-header">
		<h1>Quản lý danh mục</h1>
		<p>Quản lý các danh mục sản phẩm</p>
	</header>
	
	<div class="management-toolbar">
		<div class="search-box">
			<input
				type="text"
				placeholder="Tìm kiếm danh mục..."
				bind:value={searchTerm}
				class="form-input"
			/>
		</div>
		
		<button class="btn btn-primary" on:click={openAddModal}>
			+ Thêm danh mục
		</button>
	</div>
	
	{#if error}
		<div class="error-message">
			<p>⚠️ {error}</p>
			<button class="btn btn-primary" on:click={loadCategories}>Thử lại</button>
		</div>
	{/if}
	
	{#if isLoading}
		<div class="loading">
			<div class="loading-spinner"></div>
			<p>Đang tải danh sách danh mục...</p>
		</div>
	{:else}
		<div class="categories-grid">
			{#each filteredCategories as category}
				<div class="category-card" on:click={() => viewCategoryProducts(category)} on:keydown={(e) => e.key === 'Enter' && viewCategoryProducts(category)} tabindex="0" role="button">
					<div class="category-image">
						{#if category.image}
							<img src={category.image} alt={category.name} />
						{:else}
							<div class="placeholder-image">
								<span>📁</span>
							</div>
						{/if}
						<div class="category-overlay">
							<span class="view-products-text">Xem sản phẩm</span>
						</div>
					</div>
					
					<div class="category-content">
						<div class="category-header">
							<h3>{category.name}</h3>
							<span class="status-badge" class:active={category.status === 'active'}>
								{category.status === 'active' ? 'Hoạt động' : 'Không hoạt động'}
							</span>
						</div>
						
						<p class="category-description">{category.description}</p>
						
						<div class="category-stats">
							<div class="stat">
								<span class="stat-label">Sản phẩm:</span>
								<span class="stat-value">{category.productCount}</span>
							</div>
							<div class="stat">
								<span class="stat-label">Ngày tạo:</span>
								<span class="stat-value">{category.createdAt}</span>
							</div>
						</div>
					</div>
					
					<div class="category-actions">
						<button class="btn btn-secondary btn-sm" on:click={() => openEditModal(category)}>
							Chỉnh sửa
						</button>
						<button 
							class="btn btn-sm" 
							class:btn-primary={category.status === 'inactive'}
							class:btn-secondary={category.status === 'active'}
							on:click={() => toggleCategoryStatus(category.id)}
						>
							{category.status === 'active' ? 'Vô hiệu hóa' : 'Kích hoạt'}
						</button>
						<button class="btn btn-danger btn-sm" on:click={() => deleteCategory(category.id)}>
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
					<h3>{editingCategory ? 'Chỉnh sửa danh mục' : 'Thêm danh mục mới'}</h3>
					<button class="close-btn" on:click={closeModal}>×</button>
				</div>
				
				<div class="modal-body">
					<form on:submit|preventDefault={saveCategory}>
						<div class="form-group">
							<label class="form-label">Tên danh mục</label>
							<input type="text" class="form-input" bind:value={newCategory.name} required />
						</div>
						
						<div class="form-group">
							<label class="form-label">Mô tả</label>
							<textarea 
								class="form-input" 
								bind:value={newCategory.description} 
								rows="3"
								placeholder="Nhập mô tả danh mục"
							></textarea>
						</div>
						
						<div class="form-group">
							<label class="form-label">Hình ảnh (URL)</label>
							<input type="url" class="form-input" bind:value={newCategory.image} placeholder="https://example.com/image.jpg" />
						</div>
						
						<div class="form-group">
							<label class="form-label">Trạng thái</label>
							<select class="form-input" bind:value={newCategory.status}>
								<option value="active">Hoạt động</option>
								<option value="inactive">Không hoạt động</option>
							</select>
						</div>
						
						<div class="modal-actions">
							<button type="button" class="btn btn-secondary" on:click={closeModal}>
								Hủy
							</button>
							<button type="submit" class="btn btn-primary">
								{editingCategory ? 'Cập nhật' : 'Thêm mới'}
							</button>
						</div>
					</form>
				</div>
			</div>
		</div>
	{/if}
	
	{#if showProductsModal}
		<div class="modal-overlay" on:click={closeProductsModal}>
			<div class="modal products-modal" on:click|stopPropagation>
				<div class="modal-header">
					<h3>Sản phẩm trong danh mục: {selectedCategory?.name}</h3>
					<button class="close-btn" on:click={closeProductsModal}>×</button>
				</div>
				
				<div class="modal-body">
					<div class="products-grid">
						{#each categoryProducts as product}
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
									<h4>{product.name}</h4>
									<div class="product-price">{formatCurrency(product.price)}</div>
									<div class="product-stock">
										<span>Tồn kho: {product.stockQuantity || product.stock || 0}</span>
									</div>
									<div class="product-rating">
										<span>⭐ {product.rating || 0}</span>
										<span>({product.reviewsCount || product.reviews || 0} đánh giá)</span>
									</div>
								</div>
							</div>
						{/each}
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.category-management {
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
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 2rem;
		gap: 1rem;
	}
	
	.search-box {
		flex: 1;
		max-width: 400px;
	}
	
	.categories-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
		gap: 1.5rem;
	}
	
	.category-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		overflow: hidden;
		border: 1px solid #e5e7eb;
		transition: all 0.3s ease;
		cursor: pointer;
		position: relative;
	}
	
	.category-card:hover {
		transform: translateY(-4px);
		box-shadow: 0 8px 25px rgba(0,0,0,0.15);
		border-color: #3b82f6;
	}
	
	.category-card:focus {
		outline: 2px solid #3b82f6;
		outline-offset: 2px;
	}
	
	.category-image {
		height: 200px;
		background: #f3f4f6;
		display: flex;
		align-items: center;
		justify-content: center;
		overflow: hidden;
	}
	
	.category-image img {
		width: 100%;
		height: 100%;
		object-fit: cover;
		transition: transform 0.3s ease;
	}
	
	.category-overlay {
		position: absolute;
		top: 0;
		left: 0;
		right: 0;
		bottom: 0;
		background: rgba(59, 130, 246, 0.9);
		display: flex;
		align-items: center;
		justify-content: center;
		opacity: 0;
		transition: opacity 0.3s ease;
	}
	
	.category-card:hover .category-overlay {
		opacity: 1;
	}
	
	.category-card:hover .category-image img {
		transform: scale(1.1);
	}
	
	.view-products-text {
		color: white;
		font-weight: 600;
		font-size: 1.1rem;
		text-shadow: 0 2px 4px rgba(0,0,0,0.3);
	}
	
	.placeholder-image {
		font-size: 3rem;
		color: #9ca3af;
	}
	
	.category-content {
		padding: 1.5rem;
	}
	
	.category-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1rem;
	}
	
	.category-header h3 {
		margin: 0;
		color: #1f2937;
		font-size: 1.25rem;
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
	
	.category-description {
		color: #6b7280;
		margin-bottom: 1rem;
		line-height: 1.5;
	}
	
	.category-stats {
		display: flex;
		justify-content: space-between;
		margin-bottom: 1.5rem;
		padding: 1rem;
		background: #f9fafb;
		border-radius: 8px;
	}
	
	.stat {
		display: flex;
		flex-direction: column;
		align-items: center;
	}
	
	.stat-label {
		font-size: 0.8rem;
		color: #6b7280;
		margin-bottom: 0.25rem;
	}
	
	.stat-value {
		font-weight: 600;
		color: #1f2937;
		font-size: 0.9rem;
	}
	
	.category-actions {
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
		max-width: 500px;
		max-height: 90vh;
		overflow-y: auto;
	}
	
	.products-modal {
		max-width: 1000px;
		width: 95%;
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
	
	.modal-actions {
		display: flex;
		gap: 1rem;
		justify-content: flex-end;
		margin-top: 2rem;
	}
	
	.products-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
		gap: 1rem;
		margin-top: 1rem;
	}

	.placeholder-image {
		width: 100%;
		height: 150px;
		background: #f3f4f6;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 2rem;
		color: #9ca3af;
	}
	
	.product-card {
		background: white;
		border-radius: 8px;
		box-shadow: 0 2px 4px rgba(0,0,0,0.1);
		overflow: hidden;
		border: 1px solid #e5e7eb;
		transition: transform 0.2s ease;
	}
	
	.product-card:hover {
		transform: translateY(-2px);
	}
	
	.product-image {
		height: 120px;
		position: relative;
		overflow: hidden;
	}
	
	.product-image img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}
	
	.product-status {
		position: absolute;
		top: 0.5rem;
		right: 0.5rem;
	}
	
	.status-badge {
		padding: 0.25rem 0.5rem;
		border-radius: 12px;
		font-size: 0.7rem;
		font-weight: 500;
		background: #fee2e2;
		color: #dc2626;
	}
	
	.status-badge.active {
		background: #d1fae5;
		color: #065f46;
	}
	
	.product-content {
		padding: 0.75rem;
	}
	
	.product-content h4 {
		margin: 0 0 0.5rem 0;
		font-size: 0.9rem;
		color: #1f2937;
		line-height: 1.3;
	}
	
	.product-price {
		font-weight: 700;
		color: #2563eb;
		font-size: 0.9rem;
		margin-bottom: 0.5rem;
	}
	
	.product-stock {
		font-size: 0.8rem;
		color: #6b7280;
		margin-bottom: 0.5rem;
	}
	
	.product-rating {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.8rem;
		color: #6b7280;
	}
	
	@media (max-width: 768px) {
		.management-toolbar {
			flex-direction: column;
			align-items: stretch;
		}
		
		.search-box {
			max-width: none;
		}
		
		.categories-grid {
			grid-template-columns: 1fr;
		}
		
		.category-actions {
			flex-direction: column;
		}
		
		.btn-sm {
			flex: none;
		}
	}
</style>

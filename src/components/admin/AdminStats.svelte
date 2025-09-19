<script>
	import { onMount } from 'svelte';
	import adminApiService from '../../services/adminApi.js';
	
	let stats = {
		totalUsers: 0,
		totalOrders: 0,
		totalProducts: 0,
		totalRevenue: 0,
		ordersByStatus: {},
		recentOrders: [],
		topSellingProducts: []
	};
	
	let isLoading = true;
	let error = '';
	
	onMount(() => {
		loadStats();
	});
	
	async function loadStats() {
		try {
			isLoading = true;
			error = '';
			
			console.log('🔄 Loading admin stats...');
			const response = await adminApiService.getStats();
			console.log('📊 Admin stats API response:', response);
			console.log('📊 Response type:', typeof response);
			console.log('📊 Response keys:', Object.keys(response || {}));
			if (response && response.data) {
				console.log('📊 Response.data keys:', Object.keys(response.data));
				console.log('📊 Response.data.totalCustomers:', response.data.totalCustomers);
				console.log('📊 Response.data.totalUsers:', response.data.totalUsers);
			}
			
			// Handle different response structures
			if (response && response.success && response.data) {
				console.log('✅ Using response.data structure');
				stats = {
					totalUsers: response.data.totalUsers || response.data.totalCustomers || 0,
					totalOrders: response.data.totalOrders || 0,
					totalProducts: response.data.totalProducts || 0,
					totalRevenue: response.data.totalRevenue || 0,
					ordersByStatus: response.data.ordersByStatus || {},
					recentOrders: response.data.recentOrders || [],
					topSellingProducts: response.data.topSellingProducts || []
				};
			} else if (response && (response.totalUsers !== undefined || response.totalCustomers !== undefined)) {
				console.log('✅ Using direct response structure');
				stats = {
					totalUsers: response.totalUsers || response.totalCustomers || 0,
					totalOrders: response.totalOrders || 0,
					totalProducts: response.totalProducts || 0,
					totalRevenue: response.totalRevenue || 0,
					ordersByStatus: response.ordersByStatus || {},
					recentOrders: response.recentOrders || [],
					topSellingProducts: response.topSellingProducts || []
				};
			} else {
				console.log('⚠️ Unknown response structure, using fallback data');
				throw new Error('Unknown response structure');
			}
			
			console.log('✅ Final admin stats loaded:', stats);
		} catch (err) {
			console.error('❌ Failed to load admin stats:', err);
			console.log('🔄 Using fallback mock data...');
			error = 'Không thể tải thống kê từ API. Đang hiển thị dữ liệu mẫu.';
			
			// Fallback to mock data for development
			stats = {
				totalUsers: 1247,
				totalOrders: 3421,
				totalProducts: 156,
				totalRevenue: 1250000000,
				ordersByStatus: {
					pending: 45,
					processing: 23,
					shipped: 67,
					delivered: 234,
					cancelled: 12
				},
				recentOrders: [],
				topSellingProducts: []
			};
		} finally {
			isLoading = false;
		}
	}
	
	function formatCurrency(amount) {
		return adminApiService.formatCurrency(amount);
	}
</script>

<div class="admin-dashboard">
	<header class="dashboard-header">
		<h1>Dashboard</h1>
		<p>Tổng quan về hoạt động của hệ thống</p>
		<button class="refresh-btn" on:click={loadStats} disabled={isLoading}>
			{isLoading ? '⏳' : '🔄'} {isLoading ? 'Đang tải...' : 'Làm mới'}
		</button>
	</header>
	
	{#if error}
		<div class="error-message">
			<p>⚠️ {error}</p>
		</div>
	{/if}
	
	{#if isLoading}
		<div class="loading">
			<div class="loading-spinner"></div>
			<p>Đang tải dữ liệu...</p>
		</div>
	{:else}
		<div class="stats-grid">
			<div class="stat-card">
				<div class="stat-icon">👥</div>
				<div class="stat-content">
					<div class="stat-number">{stats.totalUsers.toLocaleString()}</div>
                            <div class="stat-label">Tổng số người dùng</div>
				</div>
			</div>
			
			<div class="stat-card">
				<div class="stat-icon">📦</div>
				<div class="stat-content">
					<div class="stat-number">{stats.totalOrders.toLocaleString()}</div>
					<div class="stat-label">Tổng số đơn hàng</div>
				</div>
			</div>
			
			<div class="stat-card">
				<div class="stat-icon">🛍️</div>
				<div class="stat-content">
					<div class="stat-number">{stats.totalProducts.toLocaleString()}</div>
					<div class="stat-label">Tổng số sản phẩm</div>
				</div>
			</div>
			
			<div class="stat-card">
				<div class="stat-icon">💰</div>
				<div class="stat-content">
					<div class="stat-number">{formatCurrency(stats.totalRevenue)}</div>
					<div class="stat-label">Tổng doanh thu</div>
				</div>
			</div>
		</div>
		
		<div class="dashboard-content">
			<div class="content-grid">
				<div class="content-card">
					<h3>Hoạt động gần đây</h3>
					<div class="activity-list">
						<div class="activity-item">
							<span class="activity-icon">🛒</span>
							<div class="activity-content">
								<p>Đơn hàng mới #3421</p>
								<small>2 phút trước</small>
							</div>
						</div>
						<div class="activity-item">
							<span class="activity-icon">👤</span>
							<div class="activity-content">
								<p>Người dùng mới đăng ký</p>
								<small>15 phút trước</small>
							</div>
						</div>
						<div class="activity-item">
							<span class="activity-icon">📦</span>
							<div class="activity-content">
								<p>Sản phẩm mới được thêm</p>
								<small>1 giờ trước</small>
							</div>
						</div>
					</div>
				</div>
				
				<div class="content-card">
					<h3>Thống kê nhanh</h3>
					<div class="quick-stats">
						<div class="quick-stat">
							<span class="quick-stat-label">Đơn hàng hôm nay</span>
							<span class="quick-stat-value">23</span>
						</div>
						<div class="quick-stat">
							<span class="quick-stat-label">Doanh thu hôm nay</span>
							<span class="quick-stat-value">{formatCurrency(2500000)}</span>
						</div>
						<div class="quick-stat">
							<span class="quick-stat-label">Sản phẩm bán chạy</span>
							<span class="quick-stat-value">iPhone 15 Pro</span>
						</div>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.admin-dashboard {
		max-width: 1200px;
		margin: 0 auto;
	}
	
	.dashboard-header {
		margin-bottom: 2rem;
	}
	
	.dashboard-header h1 {
		font-size: 2rem;
		color: #1f2937;
		margin-bottom: 0.5rem;
	}
	
	.dashboard-header p {
		color: #6b7280;
		font-size: 1.1rem;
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
	
	.stats-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
		gap: 1.5rem;
		margin-bottom: 2rem;
	}
	
	.stat-card {
		background: white;
		padding: 1.5rem;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		display: flex;
		align-items: center;
		gap: 1rem;
		transition: transform 0.3s ease;
		min-width: 0;
		overflow: hidden;
	}
	
	.stat-card:hover {
		transform: translateY(-2px);
	}
	
	.stat-icon {
		font-size: 2.5rem;
		width: 60px;
		height: 60px;
		display: flex;
		align-items: center;
		justify-content: center;
		background: #f3f4f6;
		border-radius: 12px;
	}
	
	.stat-content {
		flex: 1;
		min-width: 0;
		overflow: hidden;
	}
	
	.stat-number {
		font-size: 2rem;
		font-weight: bold;
		color: #1f2937;
		margin-bottom: 0.25rem;
		word-wrap: break-word;
		overflow-wrap: break-word;
		hyphens: auto;
		line-height: 1.2;
	}
	
	.stat-label {
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.dashboard-content {
		margin-top: 2rem;
	}
	
	.content-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
		gap: 1.5rem;
	}
	
	.content-card {
		background: white;
		padding: 1.5rem;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
	}
	
	.content-card h3 {
		color: #1f2937;
		margin-bottom: 1rem;
		font-size: 1.25rem;
	}
	
	.activity-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}
	
	.activity-item {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		padding: 0.75rem;
		background: #f9fafb;
		border-radius: 8px;
	}
	
	.activity-icon {
		font-size: 1.25rem;
		width: 32px;
		height: 32px;
		display: flex;
		align-items: center;
		justify-content: center;
		background: white;
		border-radius: 6px;
	}
	
	.activity-content p {
		margin: 0;
		font-weight: 500;
		color: #374151;
	}
	
	.activity-content small {
		color: #6b7280;
		font-size: 0.8rem;
	}
	
	.quick-stats {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}
	
	.quick-stat {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.75rem;
		background: #f9fafb;
		border-radius: 8px;
	}
	
	.quick-stat-label {
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.quick-stat-value {
		font-weight: 600;
		color: #1f2937;
	}
	
	/* Responsive styles */
	@media (max-width: 768px) {
		.stats-grid {
			grid-template-columns: 1fr;
		}
		
		.stat-number {
			font-size: 1.5rem;
		}
		
		.stat-card {
			padding: 1rem;
		}
		
		.content-grid {
			grid-template-columns: 1fr;
		}
	}
	
	@media (max-width: 480px) {
		.stat-number {
			font-size: 1.25rem;
		}
		
		.stat-icon {
			width: 50px;
			height: 50px;
			font-size: 2rem;
		}
	}
</style>

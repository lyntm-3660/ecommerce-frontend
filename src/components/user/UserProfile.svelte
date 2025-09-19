<script>
	import { onMount } from 'svelte';
	import apiService from '../../services/api.js';
	
	export let currentUser;
	
	let profileData = {
		fullname: '',
		email: '',
		phone: '',
		address: '',
		avatar: ''
	};
	
	let isEditing = false;
	let message = '';
	let messageType = '';
	let isLoading = true;
	
	// Statistics data
	let stats = {
		totalOrders: 0,
		averageRating: 0,
		totalSpent: 0
	};
	
	onMount(async () => {
		await loadProfile();
		await loadStats();
	});
	
	async function loadProfile() {
		try {
			isLoading = true;
			const response = await apiService.getProfile();
			// Backend trả về dữ liệu trực tiếp, không có wrapper data
			const userData = response.data || response;
			profileData = {
				fullname: userData.fullname || userData.name || currentUser.name || '',
				email: userData.email || currentUser.email || '',
				phone: userData.phone || '',
				address: userData.address || '',
				avatar: userData.avatar || ''
			};
		} catch (error) {
			console.error('Failed to load profile:', error);
			// Fallback to currentUser data
			profileData = {
				fullname: currentUser.name || '',
				email: currentUser.email || '',
				phone: '',
				address: '',
				avatar: ''
			};
		} finally {
			isLoading = false;
		}
	}
	
	async function loadStats() {
		try {
			// Load orders to calculate statistics
			const ordersResponse = await apiService.getOrders();
			let orders = [];
			
			if (Array.isArray(ordersResponse)) {
				orders = ordersResponse;
			} else if (ordersResponse.data) {
				orders = ordersResponse.data.orders || ordersResponse.data;
			}
			
			// Ensure orders is an array
			if (!Array.isArray(orders)) {
				console.error('UserProfile loadStats - Orders is not an array:', orders);
				orders = [];
			}
			
			// Calculate statistics
			stats.totalOrders = orders.length;
			
			// Calculate total spent - only count completed/confirmed orders
			stats.totalSpent = orders.reduce((total, order) => {
				// Only count orders that are not cancelled
				if (order.status === 'cancelled' || order.status === 'pending') {
					console.log(`Skipping order ${order.id} with status: ${order.status}`);
					return total;
				}
				
				const orderTotal = parseFloat(order.totalAmount || order.total || 0);
				console.log(`Adding order ${order.id}: ${orderTotal} (status: ${order.status})`);
				return total + orderTotal;
			}, 0);
			
			// For now, set average rating to 0 (would need reviews API)
			stats.averageRating = 0;
		} catch (error) {
			console.error('Failed to load stats:', error);
			// Keep default values
		}
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
	
	function formatNumber(num) {
		if (num >= 1000000) {
			return (num / 1000000).toFixed(2) + 'M';
		} else if (num >= 1000) {
			return (num / 1000).toFixed(1) + 'K';
		}
		return num.toString();
	}
	
	function toggleEdit() {
		isEditing = !isEditing;
		if (!isEditing) {
			// Reset to original data
			profileData = {
				fullname: currentUser.name,
				email: currentUser.email,
				phone: '',
				address: '',
				avatar: ''
			};
		}
	}
	
	async function saveProfile() {
		try {
			console.log('Sending profile data:', profileData);
			await apiService.updateProfile(profileData);
			message = 'Thông tin đã được cập nhật thành công!';
			messageType = 'success';
			isEditing = false;
			
			// Update current user data
			currentUser.name = profileData.fullname;
			currentUser.email = profileData.email;
			
			setTimeout(() => {
				message = '';
			}, 3000);
		} catch (error) {
			console.error('Failed to save profile:', error);
			message = 'Có lỗi xảy ra khi cập nhật thông tin!';
			messageType = 'error';
			
			setTimeout(() => {
				message = '';
			}, 3000);
		}
	}
</script>

<div class="user-profile">
	<header class="page-header">
		<h1>Thông tin cá nhân</h1>
		<p>Quản lý thông tin tài khoản khách hàng</p>
	</header>
	
	<div class="profile-content">
		{#if isLoading}
			<div class="loading-state">
				<div class="spinner"></div>
				<p>Đang tải thông tin...</p>
			</div>
		{:else}
		<div class="profile-card">
			<div class="profile-header">
				<div class="avatar-section">
					<div class="avatar">
						{#if profileData.avatar}
							<img src={profileData.avatar} alt="Avatar" />
						{:else}
							<span>{profileData.fullname ? profileData.fullname.charAt(0).toUpperCase() : 'U'}</span>
						{/if}
					</div>
					{#if isEditing}
						<button class="btn btn-secondary btn-sm">Thay đổi ảnh</button>
					{/if}
				</div>
				
				<div class="profile-actions">
					{#if isEditing}
						<button class="btn btn-secondary" on:click={toggleEdit}>Hủy</button>
						<button class="btn btn-primary" on:click={saveProfile}>Lưu thay đổi</button>
					{:else}
						<button class="btn btn-primary" on:click={toggleEdit}>Chỉnh sửa</button>
					{/if}
				</div>
			</div>
			
			{#if message}
				<div class="message" class:success={messageType === 'success'}>
					{message}
				</div>
			{/if}
			
			<form class="profile-form">
				<div class="form-row">
					<div class="form-group">
						<label for="fullname" class="form-label">Họ và tên</label>
						<input
							type="text"
							id="fullname"
							class="form-input"
							bind:value={profileData.fullname}
							disabled={!isEditing}
						/>
					</div>
					
					<div class="form-group">
						<label for="email" class="form-label">Email</label>
						<input
							type="email"
							id="email"
							class="form-input"
							bind:value={profileData.email}
							disabled={!isEditing}
						/>
					</div>
				</div>
				
				<div class="form-row">
					<div class="form-group">
						<label for="phone" class="form-label">Số điện thoại</label>
						<input
							type="tel"
							id="phone"
							class="form-input"
							bind:value={profileData.phone}
							disabled={!isEditing}
							placeholder="Nhập số điện thoại"
						/>
					</div>
					
					<div class="form-group">
						<label for="role" class="form-label">Vai trò</label>
						<input
							type="text"
							id="role"
							class="form-input"
							value="Khách hàng"
							disabled
						/>
					</div>
				</div>
				
				<div class="form-group">
					<label for="address" class="form-label">Địa chỉ</label>
					<textarea
						id="address"
						class="form-input"
						bind:value={profileData.address}
						disabled={!isEditing}
						placeholder="Nhập địa chỉ"
						rows="3"
					></textarea>
				</div>
			</form>
		</div>
		
		<div class="account-stats">
			<div class="stats-grid">
				<div class="stat-card">
					<div class="stat-icon">🛒</div>
					<div class="stat-content">
						<div class="stat-number">{stats.totalOrders}</div>
						<div class="stat-label">Đơn hàng đã mua</div>
					</div>
				</div>
				
				<div class="stat-card">
					<div class="stat-icon">⭐</div>
					<div class="stat-content">
						<div class="stat-number">{stats.averageRating > 0 ? stats.averageRating.toFixed(1) : 'N/A'}</div>
						<div class="stat-label">Đánh giá trung bình</div>
					</div>
				</div>
				
				<div class="stat-card">
					<div class="stat-icon">💰</div>
					<div class="stat-content">
						<div class="stat-number">{formatNumber(stats.totalSpent)}</div>
						<div class="stat-label">Tổng chi tiêu (VNĐ)</div>
					</div>
				</div>
			</div>
		</div>
		
		<div class="security-card">
			<h3>Bảo mật</h3>
			<div class="security-actions">
				<button class="btn btn-secondary">Đổi mật khẩu</button>
			</div>
		</div>
		{/if}
	</div>
</div>

<style>
	.user-profile {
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
	
	.profile-content {
		display: grid;
		gap: 1.5rem;
	}
	
	.loading-state {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		padding: 3rem;
		text-align: center;
	}
	
	.spinner {
		width: 40px;
		height: 40px;
		border: 4px solid #f3f4f6;
		border-top: 4px solid #3b82f6;
		border-radius: 50%;
		animation: spin 1s linear infinite;
		margin-bottom: 1rem;
	}
	
	@keyframes spin {
		0% { transform: rotate(0deg); }
		100% { transform: rotate(360deg); }
	}
	
	.profile-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 2rem;
	}
	
	.profile-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 2rem;
		padding-bottom: 1.5rem;
		border-bottom: 1px solid #e5e7eb;
	}
	
	.avatar-section {
		display: flex;
		align-items: center;
		gap: 1rem;
	}
	
	.avatar {
		width: 80px;
		height: 80px;
		border-radius: 50%;
		background: #f3f4f6;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 2rem;
		font-weight: bold;
		color: #6b7280;
		overflow: hidden;
	}
	
	.avatar img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}
	
	.profile-actions {
		display: flex;
		gap: 0.75rem;
	}
	
	.btn-sm {
		padding: 0.5rem 1rem;
		font-size: 0.875rem;
	}
	
	.message {
		padding: 0.75rem 1rem;
		border-radius: 6px;
		margin-bottom: 1.5rem;
		font-size: 0.9rem;
	}
	
	.message.success {
		background: #d1fae5;
		color: #065f46;
		border: 1px solid #a7f3d0;
	}
	
	.profile-form {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}
	
	.form-row {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}
	
	.form-group {
		display: flex;
		flex-direction: column;
	}
	
	.form-label {
		margin-bottom: 0.5rem;
		font-weight: 500;
		color: #374151;
	}
	
	.form-input {
		padding: 0.75rem;
		border: 1px solid #d1d5db;
		border-radius: 6px;
		font-size: 1rem;
		transition: border-color 0.3s ease;
	}
	
	.form-input:focus {
		outline: none;
		border-color: #2563eb;
		box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
	}
	
	.form-input:disabled {
		background: #f9fafb;
		color: #6b7280;
		cursor: not-allowed;
	}
	
	.account-stats {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
	}
	
	.stats-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
		gap: 1rem;
	}
	
	.stat-card {
		display: flex;
		align-items: center;
		gap: 1rem;
		padding: 1rem;
		background: #f9fafb;
		border-radius: 8px;
	}
	
	.stat-icon {
		font-size: 2rem;
		width: 50px;
		height: 50px;
		display: flex;
		align-items: center;
		justify-content: center;
		background: white;
		border-radius: 8px;
	}
	
	.stat-content {
		flex: 1;
	}
	
	.stat-number {
		font-size: 1.5rem;
		font-weight: bold;
		color: #1f2937;
		margin-bottom: 0.25rem;
	}
	
	.stat-label {
		color: #6b7280;
		font-size: 0.9rem;
	}
	
	.security-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		padding: 1.5rem;
	}
	
	.security-card h3 {
		color: #1f2937;
		margin-bottom: 1rem;
		font-size: 1.25rem;
	}
	
	.security-actions {
		display: flex;
		gap: 1rem;
	}
	
	@media (max-width: 768px) {
		.form-row {
			grid-template-columns: 1fr;
		}
		
		.profile-header {
			flex-direction: column;
			gap: 1rem;
			align-items: flex-start;
		}
		
		.profile-actions {
			width: 100%;
			justify-content: flex-end;
		}
		
		.stats-grid {
			grid-template-columns: 1fr;
		}
		
		.security-actions {
			flex-direction: column;
		}
	}
</style>


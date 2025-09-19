<script>
	import { onMount } from 'svelte';
	import adminApiService from '../../services/adminApi.js';
	
	let users = [];
	let isLoading = true;
	let searchTerm = '';
	let selectedRole = 'all';
	let showAddModal = false;
	let editingUser = null;
	let error = '';
	
	let newUser = {
		name: '',
		email: '',
		phone: '',
		role: 'customer',
		status: 'active'
	};
	
	onMount(() => {
		loadUsers();
	});
	
	async function loadUsers() {
		try {
			isLoading = true;
			error = '';
			
			const params = {};
			if (searchTerm) params.search = searchTerm;
			if (selectedRole !== 'all') params.role = selectedRole;
			
			const response = await adminApiService.getUsers(params);
			console.log('Users API response:', response);
			
			// Handle different response structures
			if (response.success && response.data) {
				users = Array.isArray(response.data) ? response.data : response.data.users || [];
			} else if (Array.isArray(response)) {
				users = response;
			} else if (response.users) {
				users = response.users;
			} else {
				users = [];
			}
			
			console.log('Loaded users:', users);
			if (users.length > 0) {
				console.log('First user structure:', users[0]);
				console.log('First user keys:', Object.keys(users[0]));
			}
		} catch (err) {
			console.error('Failed to load users:', err);
			error = 'Không thể tải danh sách người dùng. Vui lòng thử lại sau.';
			
			// Fallback to mock data for development
			users = [
				{
					id: 1,
					name: 'Nguyễn Văn An',
					email: 'nguyenvanan@email.com',
					phone: '0123456789',
					role: 'customer',
					status: 'active',
					createdAt: '2024-01-15',
					lastLogin: '2024-01-20',
					orders: 12,
					totalSpent: 2500000
				},
				{
					id: 2,
					name: 'Trần Thị Bình',
					email: 'tranthibinh@email.com',
					phone: '0987654321',
					role: 'customer',
					status: 'active',
					createdAt: '2024-01-10',
					lastLogin: '2024-01-19',
					orders: 8,
					totalSpent: 1800000
				},
				{
					id: 3,
					name: 'Lê Văn Cường',
					email: 'levancuong@email.com',
					phone: '0369258147',
					role: 'admin',
					status: 'active',
					createdAt: '2024-01-05',
					lastLogin: '2024-01-20',
					orders: 0,
					totalSpent: 0
				},
				{
					id: 4,
					name: 'Phạm Thị Dung',
					email: 'phamthidung@email.com',
					phone: '0912345678',
					role: 'customer',
					status: 'inactive',
					createdAt: '2024-01-08',
					lastLogin: '2024-01-15',
					orders: 3,
					totalSpent: 450000
				},
				{
					id: 5,
					name: 'Hoàng Văn Em',
					email: 'hoangvanem@email.com',
					phone: '0945678901',
					role: 'customer',
					status: 'active',
					createdAt: '2024-01-12',
					lastLogin: '2024-01-18',
					orders: 15,
					totalSpent: 3200000
				},
				{
					id: 6,
					name: 'Vũ Thị Phương',
					email: 'vuthiphuong@email.com',
					phone: '0978901234',
					role: 'customer',
					status: 'active',
					createdAt: '2024-01-14',
					lastLogin: '2024-01-19',
					orders: 6,
					totalSpent: 1200000
				}
			];
		} finally {
			isLoading = false;
		}
	}
	
	$: filteredUsers = users.filter(user => {
		const name = user.name || user.username || '';
		const matchesSearch = name.toLowerCase().includes(searchTerm.toLowerCase()) ||
							(user.email?.toLowerCase() || '').includes(searchTerm.toLowerCase());
		const matchesRole = selectedRole === 'all' || user.role === selectedRole;
		return matchesSearch && matchesRole;
	});
	
	function openAddModal() {
		editingUser = null;
		newUser = {
			name: '',
			email: '',
			phone: '',
			role: 'customer',
			status: 'active'
		};
		showAddModal = true;
	}
	
	function openEditModal(user) {
		editingUser = user;
		newUser = { ...user };
		showAddModal = true;
	}
	
	function closeModal() {
		showAddModal = false;
		editingUser = null;
	}
	
	async function saveUser() {
		try {
			if (editingUser) {
				// Update existing user
				await adminApiService.updateUser(editingUser.id, newUser);
				const index = users.findIndex(u => u.id === editingUser.id);
				users[index] = { ...newUser };
				console.log('User updated successfully');
			} else {
				// Add new user - Note: This might need a different API endpoint
				// For now, we'll add to local array
				newUser.id = Date.now();
				newUser.createdAt = new Date().toISOString().split('T')[0];
				newUser.lastLogin = '-';
				users = [...users, newUser];
				console.log('User added locally (API endpoint needed)');
			}
			closeModal();
		} catch (err) {
			console.error('Failed to save user:', err);
			alert('Không thể lưu thông tin người dùng. Vui lòng thử lại sau.');
		}
	}
	
	async function deleteUser(userId) {
		if (confirm('Bạn có chắc chắn muốn xóa người dùng này?')) {
			try {
				await adminApiService.deleteUser(userId);
				users = users.filter(u => u.id !== userId);
				console.log('User deleted successfully');
			} catch (err) {
				console.error('Failed to delete user:', err);
				alert('Không thể xóa người dùng. Vui lòng thử lại sau.');
			}
		}
	}
	
	function toggleUserStatus(userId) {
		const user = users.find(u => u.id === userId);
		if (user) {
			user.status = user.status === 'active' ? 'inactive' : 'active';
			users = [...users];
		}
	}
	
	function formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}
</script>

<div class="user-management">
	<header class="page-header">
		<h1>Quản lý người dùng</h1>
		<p>Danh sách và quản lý tài khoản khách hàng</p>
		<button class="refresh-btn" on:click={loadUsers} disabled={isLoading}>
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
					placeholder="Tìm kiếm theo tên hoặc email..."
					bind:value={searchTerm}
					class="form-input"
				/>
			</div>
			
			<select bind:value={selectedRole} class="form-input">
				<option value="all">Tất cả vai trò</option>
				<option value="customer">Khách hàng</option>
				<option value="admin">Quản trị viên</option>
			</select>
		</div>
		
		<button class="btn btn-primary" on:click={openAddModal}>
			+ Thêm người dùng
		</button>
	</div>
	
	{#if isLoading}
		<div class="loading">
			<div class="loading-spinner"></div>
			<p>Đang tải danh sách người dùng...</p>
		</div>
	{:else}
		<div class="table-container">
			<div class="scroll-indicator">
				<span>← Cuộn ngang để xem thêm →</span>
			</div>
			<table class="table">
				<thead>
					<tr>
						<th>ID</th>
						<th>Tên</th>
						<th>Email</th>
						<th>Số điện thoại</th>
						<th>Vai trò</th>
						<th>Trạng thái</th>
						<th>Đơn hàng</th>
						<th>Tổng chi tiêu</th>
						<th>Ngày tạo</th>
						<th>Đăng nhập cuối</th>
						<th>Thao tác</th>
					</tr>
				</thead>
				<tbody>
					{#each filteredUsers as user}
						<tr>
							<td>{user.id}</td>
							<td>{user.name || user.username || 'N/A'}</td>
							<td>{user.email}</td>
							<td>{user.phone}</td>
							<td>
								<span class="role-badge" class:admin={user.role === 'admin'}>
									{user.role === 'admin' ? 'Quản trị viên' : 'Khách hàng'}
								</span>
							</td>
							<td>
								<button 
									class="status-toggle" 
									class:active={user.status === 'active'}
									on:click={() => toggleUserStatus(user.id)}
								>
									{user.status === 'active' ? 'Hoạt động' : 'Không hoạt động'}
								</button>
							</td>
							<td>
								<span class="stat-number">{user.orders || 0}</span>
							</td>
							<td>
								<span class="stat-number">{formatCurrency(user.totalSpent || 0)}</span>
							</td>
							<td>{user.createdAt}</td>
							<td>{user.lastLogin}</td>
							<td>
								<div class="action-buttons">
									<button class="btn btn-secondary btn-sm" on:click={() => openEditModal(user)}>
										Sửa
									</button>
									<button class="btn btn-danger btn-sm" on:click={() => deleteUser(user.id)}>
										Xóa
									</button>
								</div>
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	{/if}
	
	{#if showAddModal}
		<div class="modal-overlay" on:click={closeModal}>
			<div class="modal" on:click|stopPropagation>
				<div class="modal-header">
					<h3>{editingUser ? 'Chỉnh sửa người dùng' : 'Thêm người dùng mới'}</h3>
					<button class="close-btn" on:click={closeModal}>×</button>
				</div>
				
				<div class="modal-body">
					<form on:submit|preventDefault={saveUser}>
						<div class="form-group">
							<label class="form-label">Họ và tên</label>
							<input type="text" class="form-input" bind:value={newUser.name} required />
						</div>
						
						<div class="form-group">
							<label class="form-label">Email</label>
							<input type="email" class="form-input" bind:value={newUser.email} required />
						</div>
						
						<div class="form-group">
							<label class="form-label">Số điện thoại</label>
							<input type="tel" class="form-input" bind:value={newUser.phone} />
						</div>
						
						<div class="form-row">
							<div class="form-group">
								<label class="form-label">Vai trò</label>
								<select class="form-input" bind:value={newUser.role}>
									<option value="customer">Khách hàng</option>
									<option value="admin">Quản trị viên</option>
								</select>
							</div>
							
							<div class="form-group">
								<label class="form-label">Trạng thái</label>
								<select class="form-input" bind:value={newUser.status}>
									<option value="active">Hoạt động</option>
									<option value="inactive">Không hoạt động</option>
								</select>
							</div>
						</div>
						
						<div class="modal-actions">
							<button type="button" class="btn btn-secondary" on:click={closeModal}>
								Hủy
							</button>
							<button type="submit" class="btn btn-primary">
								{editingUser ? 'Cập nhật' : 'Thêm mới'}
							</button>
						</div>
					</form>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.user-management {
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
	}
	
	.search-box {
		width: 300px;
	}
	
	.table-container {
		background: white;
		border-radius: 12px;
		box-shadow: 0 4px 6px rgba(0,0,0,0.05);
		overflow-x: auto;
		overflow-y: visible;
		position: relative;
	}
	
	.table-container::-webkit-scrollbar {
		height: 8px;
	}
	
	.table-container::-webkit-scrollbar-track {
		background: #f1f5f9;
		border-radius: 4px;
	}
	
	.table-container::-webkit-scrollbar-thumb {
		background: #cbd5e1;
		border-radius: 4px;
		transition: background 0.3s ease;
	}
	
	.table-container::-webkit-scrollbar-thumb:hover {
		background: #94a3b8;
	}
	
	.scroll-indicator {
		position: sticky;
		top: 0;
		left: 0;
		right: 0;
		background: linear-gradient(90deg, #3b82f6 0%, #1d4ed8 100%);
		color: white;
		text-align: center;
		padding: 0.5rem;
		font-size: 0.75rem;
		font-weight: 600;
		z-index: 10;
		box-shadow: 0 2px 4px rgba(59, 130, 246, 0.2);
		animation: pulse 2s infinite;
	}
	
	@keyframes pulse {
		0%, 100% {
			opacity: 0.8;
		}
		50% {
			opacity: 1;
		}
	}
	
	@media (min-width: 1024px) {
		.scroll-indicator {
			display: none;
		}
	}
	
	.table {
		width: 100%;
		min-width: 1000px;
		border-collapse: collapse;
	}
	
	.table th {
		background: #f9fafb;
		font-weight: 600;
		color: #374151;
		padding: 1rem;
		text-align: left;
		border-bottom: 1px solid #e5e7eb;
	}
	
	.table td {
		padding: 1rem;
		border-bottom: 1px solid #e5e7eb;
		color: #6b7280;
		vertical-align: middle;
	}
	
	.table tr:hover {
		background: #f9fafb;
	}
	
	.role-badge {
		padding: 0.5rem 1rem;
		border-radius: 20px;
		font-size: 0.75rem;
		font-weight: 600;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		background: #f3f4f6;
		color: #6b7280;
		border: 1px solid #e5e7eb;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 80px;
		box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
	}
	
	.role-badge.admin {
		background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%);
		color: #1e40af;
		border-color: #93c5fd;
		box-shadow: 0 2px 4px rgba(59, 130, 246, 0.15);
	}
	
	.status-toggle {
		padding: 0.5rem 1rem;
		border: none;
		border-radius: 20px;
		font-size: 0.75rem;
		font-weight: 600;
		cursor: pointer;
		background: #fee2e2;
		color: #dc2626;
		transition: all 0.3s ease;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 100px;
		box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
		border: 1px solid #fecaca;
	}
	
	.status-toggle:hover {
		transform: translateY(-1px);
		box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
	}
	
	.status-toggle.active {
		background: linear-gradient(135deg, #d1fae5 0%, #a7f3d0 100%);
		color: #065f46;
		border-color: #6ee7b7;
		box-shadow: 0 2px 4px rgba(16, 185, 129, 0.15);
	}
	
	.stat-number {
		font-weight: 700;
		font-size: 1rem;
		color: #1f2937;
		background: linear-gradient(135deg, #f3f4f6 0%, #e5e7eb 100%);
		padding: 0.5rem 0.75rem;
		border-radius: 8px;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 60px;
		border: 1px solid #d1d5db;
		box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
	}
	
	.action-buttons {
		display: flex;
		gap: 0.5rem;
	}
	
	.btn-sm {
		padding: 0.5rem 1rem;
		font-size: 0.75rem;
		font-weight: 600;
		border-radius: 6px;
		transition: all 0.2s ease;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		border: 1px solid transparent;
		box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
	}
	
	.btn-sm:hover {
		transform: translateY(-1px);
		box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
	}
	
	.btn-secondary.btn-sm {
		background: #f3f4f6;
		color: #374151;
		border-color: #d1d5db;
	}
	
	.btn-secondary.btn-sm:hover {
		background: #e5e7eb;
		border-color: #9ca3af;
	}
	
	.btn-danger.btn-sm {
		background: #fee2e2;
		color: #dc2626;
		border-color: #fecaca;
	}
	
	.btn-danger.btn-sm:hover {
		background: #fecaca;
		border-color: #f87171;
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
			width: 100%;
		}
		
		.table-container {
			overflow-x: auto;
			-webkit-overflow-scrolling: touch;
		}
		
		.table {
			min-width: 1200px;
		}
		
		.table th,
		.table td {
			padding: 0.75rem 0.5rem;
			font-size: 0.875rem;
		}
		
		.role-badge,
		.status-toggle {
			font-size: 0.7rem;
			padding: 0.375rem 0.75rem;
			min-width: 70px;
		}
		
		.stat-number {
			font-size: 0.875rem;
			padding: 0.375rem 0.5rem;
			min-width: 50px;
		}
		
		.btn-sm {
			padding: 0.375rem 0.75rem;
			font-size: 0.7rem;
		}
		
		.form-row {
			grid-template-columns: 1fr;
		}
	}
</style>

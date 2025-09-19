<script>
	export let currentUser;
	
	let profileData = {
		name: currentUser?.name || '',
		email: currentUser?.email || '',
		phone: '',
		address: '',
		avatar: ''
	};
	
	let isEditing = false;
	let message = '';
	let messageType = '';
	
	function toggleEdit() {
		isEditing = !isEditing;
		if (!isEditing) {
			// Reset to original data
			profileData = {
				name: currentUser?.name || '',
				email: currentUser?.email || '',
				phone: '',
				address: '',
				avatar: ''
			};
		}
	}
	
	function saveProfile() {
		// Simulate saving profile
		setTimeout(() => {
			message = 'Thông tin đã được cập nhật thành công!';
			messageType = 'success';
			isEditing = false;
			
			// Update current user data
			currentUser.name = profileData.name;
			currentUser.email = profileData.email;
			
			setTimeout(() => {
				message = '';
			}, 3000);
		}, 1000);
	}
</script>

<div class="profile-management">
	<header class="page-header">
		<h1>Thông tin cá nhân</h1>
		<p>Quản lý thông tin tài khoản admin</p>
	</header>
	
	<div class="profile-content">
		<div class="profile-card">
			<div class="profile-header">
				<div class="avatar-section">
					<div class="avatar">
						{#if profileData.avatar}
							<img src={profileData.avatar} alt="Avatar" />
						{:else}
							<span>{profileData.name?.charAt(0)?.toUpperCase() || 'A'}</span>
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
						<label for="name" class="form-label">Họ và tên</label>
						<input
							type="text"
							id="name"
							class="form-input"
							bind:value={profileData.name}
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
							value="Quản trị viên"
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
		
	</div>
</div>

<style>
	.profile-management {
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
	}
</style>

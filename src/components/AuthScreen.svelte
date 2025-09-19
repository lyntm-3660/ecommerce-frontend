<script>
	import { createEventDispatcher } from 'svelte';
	
	const dispatch = createEventDispatcher();
	
	let isLogin = true;
	let formData = {
		email: '',
		password: '',
		name: '',
		role: 'customer'
	};
	let error = '';
	let isLoading = false;
	let backendStatus = 'checking';
	
	function toggleMode() {
		isLogin = !isLogin;
		error = '';
		formData = {
			email: '',
			password: '',
			name: '',
			role: 'customer'
		};
	}
	
	async function handleSubmit(event) {
		event.preventDefault();
		error = '';
		isLoading = true;
		
		try {
			if (isLogin) {
				// Call real API
				const response = await fetch('http://localhost:3000/auth/login', {
					method: 'POST',
					headers: {
						'Content-Type': 'application/json',
					},
					body: JSON.stringify({
						email: formData.email,
						password: formData.password
					})
				});
				
				if (response.ok) {
					const responseData = await response.json();
					// Lưu token vào localStorage
					if (responseData.accessToken) {
						localStorage.setItem('authToken', responseData.accessToken);
					}
					// Chuyển đổi role từ 'user' thành 'customer' nếu cần
					const userData = {
						...responseData.user,
						role: responseData.user.role === 'user' ? 'customer' : responseData.user.role
					};
					console.log('Login - Original role:', responseData.user.role, 'Converted to:', userData.role);
					// Gửi user data cho App.svelte
					dispatch('login', userData);
				} else {
					try {
						const errorData = await response.json();
						error = errorData.message || 'Email hoặc mật khẩu không đúng';
					} catch (e) {
						error = `Lỗi server: ${response.status}`;
					}
				}
			} else {
				// Call real registration API
				const response = await fetch('http://localhost:3000/auth/register', {
					method: 'POST',
					headers: {
						'Content-Type': 'application/json',
					},
					body: JSON.stringify({
						username: formData.name,
						email: formData.email,
						password: formData.password,
						role: formData.role
					})
				});
				
				if (response.ok) {
					const responseData = await response.json();
					// Lưu token vào localStorage
					if (responseData.accessToken) {
						localStorage.setItem('authToken', responseData.accessToken);
					}
					// Chuyển đổi role từ 'user' thành 'customer' nếu cần
					const userData = {
						...responseData.user,
						role: responseData.user.role === 'user' ? 'customer' : responseData.user.role
					};
					console.log('Login - Original role:', responseData.user.role, 'Converted to:', userData.role);
					// Gửi user data cho App.svelte
					dispatch('login', userData);
				} else {
					try {
						const errorData = await response.json();
						error = errorData.message || 'Có lỗi xảy ra khi đăng ký';
					} catch (e) {
						error = `Lỗi server: ${response.status}`;
					}
				}
			}
		} catch (err) {
			console.error('Login error:', err);
			if (err.name === 'TypeError' && err.message === 'Failed to fetch') {
				error = 'Không thể kết nối đến server. Vui lòng kiểm tra backend có đang chạy không.';
			} else {
				error = 'Có lỗi xảy ra, vui lòng thử lại';
			}
		} finally {
			isLoading = false;
		}
	}
	
	// Kiểm tra kết nối backend
	async function checkBackendStatus() {
		try {
			const response = await fetch('http://localhost:3000/products', {
				method: 'GET',
				timeout: 5000
			});
			backendStatus = response.ok ? 'online' : 'error';
		} catch (err) {
			backendStatus = 'offline';
			console.warn('Backend không khả dụng:', err);
		}
	}
	
	// Kiểm tra khi component mount (tạm tắt để tránh lỗi 404)
	// checkBackendStatus();
</script>

<div class="auth-container">
	<div class="auth-card">
		<div class="auth-header">
			<h1>{isLogin ? 'Đăng nhập' : 'Đăng ký'}</h1>
			<p>{isLogin ? 'Chào mừng bạn quay trở lại!' : 'Tạo tài khoản mới'}</p>
			{#if backendStatus === 'offline'}
				<div class="backend-status offline">
					⚠️ Backend không khả dụng. Vui lòng kiểm tra server.
				</div>
			{:else if backendStatus === 'online'}
				<div class="backend-status online">
					✅ Backend đang hoạt động
				</div>
			{/if}
		</div>
		
		<form on:submit|preventDefault={handleSubmit}>
			<div class="form-group">
				<label for="email" class="form-label">Email</label>
				<input
					type="email"
					id="email"
					class="form-input"
					bind:value={formData.email}
					required
				/>
			</div>
			
			{#if !isLogin}
				<div class="form-group">
					<label for="name" class="form-label">Tên người dùng</label>
					<input
						type="text"
						id="name"
						class="form-input"
						bind:value={formData.name}
						placeholder="Nhập tên người dùng"
						required
					/>
				</div>
			{/if}
			
			<div class="form-group">
				<label for="password" class="form-label">Mật khẩu</label>
				<input
					type="password"
					id="password"
					class="form-input"
					bind:value={formData.password}
					required
				/>
			</div>
			
			{#if !isLogin}
				<div class="form-group">
					<label for="role" class="form-label">Vai trò</label>
					<select id="role" class="form-input" bind:value={formData.role}>
						<option value="customer">Khách hàng</option>
						<option value="admin">Quản lý</option>
					</select>
				</div>
			{/if}
			
			{#if error}
				<div class="error-message">
					{error}
				</div>
			{/if}
			
			<button type="submit" class="btn btn-primary" disabled={isLoading}>
				{isLoading ? 'Đang xử lý...' : (isLogin ? 'Đăng nhập' : 'Đăng ký')}
			</button>
		</form>
		
		<div class="auth-footer">
			<p>
				{isLogin ? 'Chưa có tài khoản?' : 'Đã có tài khoản?'}
				<button type="button" class="link-button" on:click={toggleMode}>
					{isLogin ? 'Đăng ký ngay' : 'Đăng nhập'}
				</button>
			</p>
		</div>
		
	</div>
</div>

<style>
	.auth-container {
		display: flex;
		justify-content: center;
		align-items: center;
		min-height: 100vh;
		background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
		padding: 2rem;
	}
	
	.auth-card {
		background: white;
		border-radius: 12px;
		box-shadow: 0 10px 25px rgba(0,0,0,0.1);
		padding: 2rem;
		width: 100%;
		max-width: 400px;
	}
	
	.auth-header {
		text-align: center;
		margin-bottom: 2rem;
	}
	
	.auth-header h1 {
		color: #2563eb;
		margin-bottom: 0.5rem;
	}
	
	.auth-header p {
		color: #666;
	}
	
	.form-group {
		margin-bottom: 1.5rem;
	}
	
	.error-message {
		background: #fee2e2;
		color: #dc2626;
		padding: 0.75rem;
		border-radius: 4px;
		margin-bottom: 1rem;
		font-size: 0.9rem;
	}
	
	.btn {
		width: 100%;
		padding: 0.75rem;
		font-size: 1rem;
		margin-bottom: 1rem;
	}
	
	.auth-footer {
		text-align: center;
		margin-top: 1rem;
	}
	
	.link-button {
		background: none;
		border: none;
		color: #2563eb;
		cursor: pointer;
		text-decoration: underline;
		margin-left: 0.5rem;
	}
	
	.link-button:hover {
		color: #1d4ed8;
	}
	
	
	.backend-status {
		padding: 0.5rem 1rem;
		border-radius: 0.375rem;
		font-size: 0.875rem;
		margin-top: 1rem;
		text-align: center;
	}
	
	.backend-status.offline {
		background-color: #fef2f2;
		color: #dc2626;
		border: 1px solid #fecaca;
	}
	
	.backend-status.online {
		background-color: #f0fdf4;
		color: #16a34a;
		border: 1px solid #bbf7d0;
	}
</style>

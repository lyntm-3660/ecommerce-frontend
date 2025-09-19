<script>
	import { onMount } from 'svelte';
	import AuthScreen from './components/AuthScreen.svelte';
	import AdminDashboard from './components/admin/AdminDashboard.svelte';
	import UserDashboard from './components/user/UserDashboard.svelte';
	
	let currentUser = null;
	let currentRole = null;
	let isLoading = true;
	
	onMount(async () => {
		// Try to load user from API first
		try {
			// Check if user is logged in from localStorage
			const savedUser = localStorage.getItem('currentUser');
			const authToken = localStorage.getItem('authToken');
			
			if (savedUser && authToken) {
				const parsedUser = JSON.parse(savedUser);
				if (parsedUser && typeof parsedUser === 'object' && parsedUser.name && parsedUser.role) {
					// Chuyển đổi role từ 'user' thành 'customer' nếu cần
					const convertedRole = parsedUser.role === 'user' ? 'customer' : parsedUser.role;
					currentUser = {
						...parsedUser,
						role: convertedRole
					};
					currentRole = convertedRole;
					console.log('Loaded user - Original role:', parsedUser.role, 'Converted to:', convertedRole);
				} else {
					localStorage.removeItem('currentUser');
					localStorage.removeItem('authToken');
					currentUser = null;
					currentRole = null;
				}
			}
		} catch (e) {
			localStorage.removeItem('currentUser');
			localStorage.removeItem('authToken');
			currentUser = null;
			currentRole = null;
		}
		
		isLoading = false;
	});
	
	function handleLogin(event) {
		const user = event.detail || event;
		currentUser = user;
		currentRole = user.role;
		localStorage.setItem('currentUser', JSON.stringify(user));
	}
	
	function handleLogout() {
		currentUser = null;
		currentRole = null;
		localStorage.removeItem('currentUser');
		localStorage.removeItem('authToken');
	}
</script>

<main>
	{#if isLoading}
		<div class="loading">
			<h2>Đang tải...</h2>
		</div>
	{:else if !currentUser}
		<AuthScreen on:login={handleLogin} />
	{:else if currentRole === 'admin'}
		<AdminDashboard {currentUser} on:logout={handleLogout} />
	{:else if currentRole === 'customer'}
		<UserDashboard {currentUser} on:logout={handleLogout} />
	{:else}
		<div class="error">
			<h2>Lỗi: Không xác định được vai trò</h2>
			<p>currentUser: {JSON.stringify(currentUser)}</p>
			<p>currentRole: {currentRole}</p>
		</div>
	{/if}
</main>

<style>
	main {
		min-height: 100vh;
	}
	
	.loading {
		display: flex;
		justify-content: center;
		align-items: center;
		height: 100vh;
		font-size: 1.2rem;
	}
	
	.error {
		background: #fee2e2;
		border: 1px solid #fecaca;
		color: #dc2626;
		padding: 2rem;
		margin: 2rem;
		border-radius: 8px;
	}
</style>

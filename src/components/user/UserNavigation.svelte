<script>
	import { createEventDispatcher } from 'svelte';
	
	const dispatch = createEventDispatcher();
	
	export let currentUser;
	export let currentScreen;
	export let cartItemCount = 0;
	
	// Debug: Log currentUser structure
	console.log('UserNavigation - currentUser:', currentUser);
	
	const navItems = [
		{ id: 'dashboard', label: 'Trang chủ', icon: '🏠' },
		{ id: 'profile', label: 'Thông tin cá nhân', icon: '👤' },
		{ id: 'cart', label: 'Giỏ hàng', icon: '🛒', badge: true },
		{ id: 'orders', label: 'Đơn hàng', icon: '📦' }
	];
	
	function handleNavigate(screen) {
		dispatch('navigate', { detail: screen });
	}
	
	function handleLogout() {
		dispatch('logout');
	}
</script>

<nav class="user-nav">
	<div class="nav-header">
		<h2>E-commerce</h2>
		<div class="user-info">
			<span class="user-name">{currentUser.name || currentUser.username || currentUser.fullname || 'Người dùng'}</span>
			<span class="user-role">Khách hàng</span>
		</div>
	</div>
	
	<ul class="nav-menu">
		{#each navItems as item}
			<li>
				<button 
					class="nav-item" 
					class:active={currentScreen === item.id}
					on:click={() => handleNavigate(item.id)}
				>
					<span class="nav-icon">{item.icon}</span>
					<span class="nav-label">{item.label}</span>
					{#if item.badge && cartItemCount > 0}
						<span class="nav-badge">{cartItemCount}</span>
					{/if}
				</button>
			</li>
		{/each}
	</ul>
	
	<div class="nav-footer">
		<button class="logout-btn" on:click={handleLogout}>
			<span class="logout-icon">🚪</span>
			Đăng xuất
		</button>
	</div>
</nav>

<style>
	.user-nav {
		width: 250px;
		background: white;
		box-shadow: 2px 0 4px rgba(0,0,0,0.1);
		display: flex;
		flex-direction: column;
		height: 100vh;
		position: fixed;
		left: 0;
		top: 0;
		z-index: 1000;
	}
	
	.nav-header {
		padding: 1.5rem;
		border-bottom: 1px solid #e5e7eb;
	}
	
	.nav-header h2 {
		color: #2563eb;
		margin-bottom: 0.5rem;
		font-size: 1.25rem;
	}
	
	.user-info {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}
	
	.user-name {
		font-weight: 500;
		color: #374151;
	}
	
	.user-role {
		font-size: 0.875rem;
		color: #6b7280;
		background: #f3f4f6;
		padding: 0.25rem 0.5rem;
		border-radius: 4px;
		display: inline-block;
		width: fit-content;
	}
	
	.nav-menu {
		flex: 1;
		list-style: none;
		padding: 1rem 0;
		margin: 0;
	}
	
	.nav-item {
		width: 100%;
		background: none;
		border: none;
		padding: 0.75rem 1.5rem;
		text-align: left;
		cursor: pointer;
		display: flex;
		align-items: center;
		gap: 0.75rem;
		transition: all 0.3s ease;
		color: #6b7280;
		font-size: 0.9rem;
		position: relative;
	}
	
	.nav-item:hover {
		background: #f3f4f6;
		color: #374151;
	}
	
	.nav-item.active {
		background: #dbeafe;
		color: #2563eb;
		border-right: 3px solid #2563eb;
	}
	
	.nav-icon {
		font-size: 1.1rem;
		width: 20px;
		text-align: center;
	}
	
	.nav-label {
		font-weight: 500;
		flex: 1;
	}
	
	.nav-badge {
		background: #dc2626;
		color: white;
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.25rem 0.5rem;
		border-radius: 10px;
		min-width: 20px;
		text-align: center;
	}
	
	.nav-footer {
		padding: 1rem 1.5rem;
		border-top: 1px solid #e5e7eb;
	}
	
	.logout-btn {
		width: 100%;
		background: #dc2626;
		color: white;
		border: none;
		padding: 0.75rem;
		border-radius: 6px;
		cursor: pointer;
		display: flex;
		align-items: center;
		gap: 0.5rem;
		justify-content: center;
		transition: background 0.3s ease;
		font-size: 0.9rem;
	}
	
	.logout-btn:hover {
		background: #b91c1c;
	}
	
	.logout-icon {
		font-size: 1rem;
	}
</style>

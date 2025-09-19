<script>
	import { createEventDispatcher } from 'svelte';
	
	const dispatch = createEventDispatcher();
	
	export let currentUser;
	export let currentScreen;
	
	let isOpen = false;
	
	const navItems = [
		{ id: 'dashboard', label: 'Dashboard', icon: '📊' },
		{ id: 'profile', label: 'Thông tin cá nhân', icon: '👤' },
		{ id: 'users', label: 'Quản lý người dùng', icon: '👥' },
		{ id: 'orders', label: 'Quản lý đơn hàng', icon: '📦' },
		{ id: 'categories', label: 'Quản lý danh mục', icon: '📂' },
		{ id: 'products', label: 'Quản lý sản phẩm', icon: '🛍️' }
	];
	
	function handleNavigate(screen) {
		dispatch('navigate', { detail: screen });
		// Close sidebar on mobile after navigation
		if (window.innerWidth <= 768) {
			isOpen = false;
		}
	}
	
	function handleLogout() {
		dispatch('logout');
	}
	
	function toggleSidebar() {
		isOpen = !isOpen;
	}
</script>

<!-- Mobile toggle button -->
<button class="mobile-toggle" on:click={toggleSidebar}>
	<span class="hamburger">☰</span>
</button>

<!-- Overlay for mobile -->
{#if isOpen}
	<div class="nav-overlay" on:click={toggleSidebar}></div>
{/if}

<nav class="admin-nav" class:open={isOpen}>
	<div class="nav-header">
		<h2>Admin Panel</h2>
		<button class="close-btn" on:click={toggleSidebar}>×</button>
		<div class="user-info">
			<span class="user-name">{currentUser.name}</span>
			<span class="user-role">Admin</span>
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
	.mobile-toggle {
		display: none;
		position: fixed;
		top: 1rem;
		left: 1rem;
		z-index: 1001;
		background: #2563eb;
		color: white;
		border: none;
		padding: 0.75rem;
		border-radius: 6px;
		cursor: pointer;
		box-shadow: 0 2px 4px rgba(0,0,0,0.1);
	}
	
	.hamburger {
		font-size: 1.2rem;
		font-weight: bold;
	}
	
	.nav-overlay {
		display: none;
		position: fixed;
		top: 0;
		left: 0;
		right: 0;
		bottom: 0;
		background: rgba(0,0,0,0.5);
		z-index: 999;
	}
	
	.admin-nav {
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
		transition: transform 0.3s ease;
	}
	
	.nav-header {
		padding: 1.5rem;
		border-bottom: 1px solid #e5e7eb;
	}
	
	.nav-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
	}
	
	.nav-header h2 {
		color: #2563eb;
		margin-bottom: 0.5rem;
		font-size: 1.25rem;
		flex: 1;
	}
	
	.close-btn {
		display: none;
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
		position: relative;
		z-index: 1;
	}
	
	.nav-menu li {
		position: relative;
		z-index: 1;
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
		pointer-events: auto;
		position: relative;
		z-index: 1;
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
	
	/* Responsive styles */
	@media (max-width: 768px) {
		.mobile-toggle {
			display: block;
		}
		
		.nav-overlay {
			display: block;
		}
		
		.close-btn {
			display: flex;
		}
		
		.admin-nav {
			transform: translateX(-100%);
		}
		
		.admin-nav.open {
			transform: translateX(0);
		}
	}
	
	@media (min-width: 769px) {
		.mobile-toggle {
			display: none;
		}
		
		.nav-overlay {
			display: none;
		}
		
		.close-btn {
			display: none;
		}
		
		.admin-nav {
			transform: translateX(0);
		}
	}
</style>

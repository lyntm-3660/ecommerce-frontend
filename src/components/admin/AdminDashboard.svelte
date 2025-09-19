<script>
	import { createEventDispatcher } from 'svelte';
	import AdminNavigation from './AdminNavigation.svelte';
	import AdminStats from './AdminStats.svelte';
	import UserManagement from './UserManagement.svelte';
	import OrderManagement from './OrderManagement.svelte';
	import CategoryManagement from './CategoryManagement.svelte';
	import ProductManagement from './ProductManagement.svelte';
	import ProfileManagement from './ProfileManagement.svelte';
	
	const dispatch = createEventDispatcher();
	
	export let currentUser;
	
	let currentScreen = 'dashboard';
	
	function navigateTo(event) {
		const screen = event.detail?.detail || event.detail || event;
		currentScreen = screen;
	}
	
	function handleLogout() {
		dispatch('logout');
	}
</script>

<div class="admin-layout">
	<AdminNavigation 
		{currentUser} 
		{currentScreen} 
		on:navigate={navigateTo}
		on:logout={handleLogout}
	/>
	
	<main class="admin-main">
		{#if currentScreen === 'dashboard'}
			<AdminStats />
		{:else if currentScreen === 'profile'}
			<ProfileManagement {currentUser} />
		{:else if currentScreen === 'users'}
			<UserManagement />
		{:else if currentScreen === 'orders'}
			<OrderManagement />
		{:else if currentScreen === 'categories'}
			<CategoryManagement />
		{:else if currentScreen === 'products'}
			<ProductManagement />
		{:else}
			<div class="error-message">
				<h2>Lỗi: Không tìm thấy màn hình</h2>
				<p>Màn hình: {currentScreen}</p>
			</div>
		{/if}
	</main>
</div>

<style>
	.admin-layout {
		display: flex;
		min-height: 100vh;
		background: #f8fafc;
	}
	
	.admin-main {
		flex: 1;
		padding: 2rem;
		overflow-y: auto;
		margin-left: 0;
		transition: margin-left 0.3s ease;
	}
	
	@media (min-width: 769px) {
		.admin-main {
			margin-left: 250px;
		}
	}
	
	.error-message {
		background: #fee2e2;
		border: 1px solid #fecaca;
		color: #dc2626;
		padding: 2rem;
		border-radius: 8px;
		text-align: center;
	}
</style>

class AdminApiService {
	constructor() {
		this.baseURL = 'http://localhost:3000';
	}

	async request(endpoint, options = {}) {
		const url = `${this.baseURL}${endpoint}`;
		const token = localStorage.getItem('authToken');
		
		const config = {
			headers: {
				'Content-Type': 'application/json',
				...(token && { 'Authorization': `Bearer ${token}` }),
				...options.headers,
			},
			...options,
		};

		try {
			const response = await fetch(url, config);
			
			if (!response.ok) {
				const errorData = await response.json().catch(() => ({}));
				throw new Error(`API request failed: ${response.status} ${response.statusText} - ${JSON.stringify(errorData)}`);
			}

			return await response.json();
		} catch (error) {
			console.error('Admin API request failed:', error);
			throw error;
		}
	}

	// ==================== DASHBOARD APIs ====================
	
	async getStats() {
		return this.request('/admin/stats');
	}

	// ==================== USER MANAGEMENT APIs ====================
	
	async getUsers(params = {}) {
		const queryString = new URLSearchParams(params).toString();
		const endpoint = queryString ? `/users?${queryString}` : '/users';
		return this.request(endpoint);
	}

	async getUserById(id) {
		return this.request(`/users/${id}`);
	}

	async deleteUser(id) {
		return this.request(`/users/${id}`, { method: 'DELETE' });
	}

	async updateUser(id, userData) {
		return this.request(`/users/${id}`, {
			method: 'PATCH',
			body: JSON.stringify(userData),
		});
	}

	// ==================== CUSTOMER MANAGEMENT APIs ====================
	
	async getCustomers(params = {}) {
		const queryString = new URLSearchParams(params).toString();
		const endpoint = queryString ? `/customers?${queryString}` : '/customers';
		return this.request(endpoint);
	}

	async getCustomerById(id) {
		return this.request(`/customers/${id}`);
	}

	async deleteCustomer(id) {
		return this.request(`/customers/${id}`, { method: 'DELETE' });
	}

	async updateCustomer(id, customerData) {
		return this.request(`/customers/${id}`, {
			method: 'PATCH',
			body: JSON.stringify(customerData),
		});
	}

	// ==================== PRODUCT MANAGEMENT APIs ====================
	
	async getProducts(params = {}) {
		const queryString = new URLSearchParams(params).toString();
		const endpoint = queryString ? `/products?${queryString}` : '/products';
		return this.request(endpoint);
	}

	async getProductById(id) {
		return this.request(`/products/${id}`);
	}

	async createProduct(productData) {
		return this.request('/products', {
			method: 'POST',
			body: JSON.stringify(productData),
		});
	}

	async updateProduct(id, productData) {
		return this.request(`/products/${id}`, {
			method: 'PATCH',
			body: JSON.stringify(productData),
		});
	}

	async deleteProduct(id) {
		return this.request(`/products/${id}`, { method: 'DELETE' });
	}

	// ==================== ORDER MANAGEMENT APIs ====================
	
	async getOrders(params = {}) {
		const queryString = new URLSearchParams(params).toString();
		const endpoint = queryString ? `/orders?${queryString}` : '/orders';
		return this.request(endpoint);
	}

	async getOrderById(id) {
		return this.request(`/orders/${id}`);
	}

	async updateOrder(id, orderData) {
		return this.request(`/orders/${id}`, {
			method: 'PATCH',
			body: JSON.stringify(orderData),
		});
	}

	async deleteOrder(id) {
		return this.request(`/orders/${id}`, { method: 'DELETE' });
	}

	// ==================== CATEGORY MANAGEMENT APIs ====================
	
	async getCategories() {
		return this.request('/categories');
	}

	async getCategoryById(id) {
		return this.request(`/categories/${id}`);
	}

	async createCategory(categoryData) {
		return this.request('/categories', {
			method: 'POST',
			body: JSON.stringify(categoryData),
		});
	}

	async updateCategory(id, categoryData) {
		return this.request(`/categories/${id}`, {
			method: 'PATCH',
			body: JSON.stringify(categoryData),
		});
	}

	async deleteCategory(id) {
		return this.request(`/categories/${id}`, { method: 'DELETE' });
	}

	// ==================== PROFILE MANAGEMENT APIs ====================
	
	async getProfile() {
		return this.request('/users/profile');
	}

	async updateProfile(profileData) {
		return this.request('/users/profile', {
			method: 'PATCH',
			body: JSON.stringify(profileData),
		});
	}

	async changePassword(passwordData) {
		return this.request('/auth/change-password', {
			method: 'POST',
			body: JSON.stringify(passwordData),
		});
	}

	// ==================== UTILITY METHODS ====================
	
	formatCurrency(amount) {
		return new Intl.NumberFormat('vi-VN', {
			style: 'currency',
			currency: 'VND'
		}).format(amount);
	}

	formatDate(dateString) {
		return new Date(dateString).toLocaleDateString('vi-VN', {
			year: 'numeric',
			month: '2-digit',
			day: '2-digit',
			hour: '2-digit',
			minute: '2-digit'
		});
	}
}

const adminApiService = new AdminApiService();
export default adminApiService;

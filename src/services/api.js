// API Service for E-commerce Backend
const API_BASE_URL = 'http://localhost:3000';

class ApiService {
  constructor() {
    this.baseURL = API_BASE_URL;
  }

  async request(endpoint, options = {}) {
    const url = `${this.baseURL}${endpoint}`;
    const config = {
      headers: {
        'Content-Type': 'application/json',
        ...options.headers,
      },
      ...options,
    };

    // Add auth token if available
    const token = localStorage.getItem('authToken');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }

    try {
      const response = await fetch(url, config);
      
      if (!response.ok) {
        const errorText = await response.text();
        console.error(`API request failed: ${response.status} ${response.statusText}`);
        console.error('Error response:', errorText);
        
        // Try to parse error response as JSON
        try {
          const errorData = JSON.parse(errorText);
          console.error('Parsed error data:', errorData);
          throw new Error(errorData.message || `API request failed: ${response.status} ${response.statusText}`);
        } catch (parseError) {
          throw new Error(`API request failed: ${response.status} ${response.statusText} - ${errorText}`);
        }
      }

      const data = await response.json();
      return data;
    } catch (error) {
      console.error('API request failed:', error);
      throw error;
    }
  }

  // Authentication
  async login(email, password) {
    return this.request('/auth/login', {
      method: 'POST',
      body: JSON.stringify({ email, password }),
    });
  }

  async register(userData) {
    return this.request('/auth/register', {
      method: 'POST',
      body: JSON.stringify(userData),
    });
  }

  async logout() {
    return this.request('/auth/logout', {
      method: 'POST',
    });
  }

  // Products
  async getProducts(params = {}) {
    const queryString = new URLSearchParams(params).toString();
    const endpoint = queryString ? `/products?${queryString}` : '/products';
    const response = await this.request(endpoint);
    console.log('getProducts API response:', response);
    // Backend có thể trả về array trực tiếp hoặc có wrapper
    return response;
  }

  async getProduct(id) {
    return this.request(`/products/${id}`);
  }

  async getFeaturedProducts() {
    return this.request('/products/featured');
  }

  // Categories
  async getCategories() {
    return this.request('/categories');
  }

  // Cart
  async getCart() {
    const response = await this.request('/cart');
    console.log('getCart API response:', response);
    
    // Backend trả về {success: true, data: {items: [...]}}
    // Return the full response structure for UserDashboard to handle
    return response;
  }

  async addToCart(productId, quantity = 1) {
    const parsedProductId = parseInt(productId, 10);
    const parsedQuantity = parseInt(quantity, 10);
    
    console.log('addToCart - productId:', parsedProductId, 'quantity:', parsedQuantity);
    
    return this.request('/cart/add', {
      method: 'POST',
      body: JSON.stringify({ 
        productId: parsedProductId, 
        quantity: parsedQuantity 
      }),
    });
  }

  async updateCartItem(cartItemId, quantity) {
    const parsedCartItemId = parseInt(cartItemId, 10);
    const parsedQuantity = parseInt(quantity, 10);
    
    console.log('updateCartItem - cartItemId:', parsedCartItemId, 'quantity:', parsedQuantity);
    
    return this.request(`/cart/update/${parsedCartItemId}`, {
      method: 'PUT',
      body: JSON.stringify({ quantity: parsedQuantity }),
    });
  }

  async removeFromCart(cartItemId) {
    const parsedCartItemId = parseInt(cartItemId, 10);
    
    console.log('removeFromCart - cartItemId:', parsedCartItemId);
    
    return this.request(`/cart/item/${parsedCartItemId}`, {
      method: 'DELETE',
    });
  }

  async clearCart() {
    return this.request('/cart/clear', {
      method: 'DELETE',
    });
  }

  // Orders
  async getOrders(params = {}) {
    const queryString = new URLSearchParams(params).toString();
    const endpoint = queryString ? `/orders?${queryString}` : '/orders';
    return this.request(endpoint);
  }

  async getOrder(id) {
    return this.request(`/orders/${id}`);
  }

  async createOrder(orderData) {
    console.log('API createOrder - sending data:', orderData);
    console.log('API createOrder - JSON stringified:', JSON.stringify(orderData));
    return this.request('/orders', {
      method: 'POST',
      body: JSON.stringify(orderData),
    });
  }

  async cancelOrder(id) {
    return this.request(`/orders/${id}/cancel`, {
      method: 'POST',
    });
  }

  // User Profile
  async getProfile() {
    return this.request('/customers/profile/me');
  }

  async updateProfile(userData) {
    console.log('API updateProfile - sending data:', userData);
    return this.request('/customers/profile/me', {
      method: 'PATCH',
      body: JSON.stringify(userData),
    });
  }

  // Wishlist
  async getWishlist() {
    return this.request('/wishlist');
  }

  async addToWishlist(productId) {
    return this.request('/wishlist/add', {
      method: 'POST',
      body: JSON.stringify({ product_id: productId }),
    });
  }

  async removeFromWishlist(productId) {
    return this.request(`/wishlist/remove/${productId}`, {
      method: 'DELETE',
    });
  }
}

// Create singleton instance
const apiService = new ApiService();

// Export the singleton instance
export { apiService };
export default apiService;

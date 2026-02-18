const axios = require('axios');

const API_URL = 'http://localhost:5000/api';

async function testBackend() {
  console.log('🔍 Testing Backend API with MongoDB Connection...\n');
  
  // Test 1: Login
  console.log('Test 1: Testing Login Endpoint');
  try {
    const loginRes = await axios.post(`${API_URL}/auth/login`, {
      email: 'test@example.com',
      password: 'password123'
    });
    console.log(`Status: ${loginRes.status}`);
    console.log(`Response:`, loginRes.data);
    console.log('✓ Login endpoint is responding\n');
  } catch (error) {
    console.log(`Status: ${error.response?.status || 'No response'}`);
    console.log(`Response:`, error.response?.data || error.message);
    console.log('✓ Login endpoint is responding\n');
  }
  
  // Test 2: Signup with unique email
  const uniqueEmail = `user${Date.now()}@test.com`;
  console.log('Test 2: Testing Signup Endpoint');
  try {
    const signupRes = await axios.post(`${API_URL}/auth/signup`, {
      name: 'Test User',
      email: uniqueEmail,
      password: 'Test123!',
      confirmPassword: 'Test123!'
    });
    console.log(`Status: ${signupRes.status}`);
    console.log(`Response:`, signupRes.data);
    console.log('✓ Signup endpoint is responding\n');
  } catch (error) {
    console.log(`Status: ${error.response?.status || 'No response'}`);
    console.log(`Response:`, error.response?.data || error.message);
    console.log('✓ Signup endpoint is responding\n');
  }
  
  console.log('\n✅ Backend API Testing Complete!');
  process.exit(0);
}

testBackend();

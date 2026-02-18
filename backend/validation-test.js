const axios = require('axios');

const BASE_URL = 'http://localhost:5000/api';

// Test configuration
const tests = [
  {
    name: '1️⃣ Signup Validation - Missing Email',
    method: 'POST',
    url: `${BASE_URL}/auth/signup`,
    data: {
      name: 'Test User',
      password: 'Test123!',
      confirmPassword: 'Test123!'
    },
    expectedError: true
  },
  {
    name: '2️⃣ Signup Validation - Invalid Email Format',
    method: 'POST',
    url: `${BASE_URL}/auth/signup`,
    data: {
      name: 'Test User',
      email: 'invalid-email',
      password: 'Test123!',
      confirmPassword: 'Test123!'
    },
    expectedError: true
  },
  {
    name: '3️⃣ Signup Validation - Weak Password',
    method: 'POST',
    url: `${BASE_URL}/auth/signup`,
    data: {
      name: 'Test User',
      email: `user${Date.now()}@test.com`,
      password: '123',
      confirmPassword: '123'
    },
    expectedError: true
  },
  {
    name: '4️⃣ Signup Validation - Password Mismatch',
    method: 'POST',
    url: `${BASE_URL}/auth/signup`,
    data: {
      name: 'Test User',
      email: `user${Date.now()}@test.com`,
      password: 'Test123!',
      confirmPassword: 'Different123!'
    },
    expectedError: true
  },
  {
    name: '5️⃣ Signup Validation - Missing Password',
    method: 'POST',
    url: `${BASE_URL}/auth/signup`,
    data: {
      name: 'Test User',
      email: `user${Date.now()}@test.com`,
      confirmPassword: 'Test123!'
    },
    expectedError: true
  },
  {
    name: '6️⃣ Valid Signup - Should Succeed',
    method: 'POST',
    url: `${BASE_URL}/auth/signup`,
    data: {
      name: 'Valid Test User',
      email: `validuser${Date.now()}@test.com`,
      password: 'ValidPassword123!',
      confirmPassword: 'ValidPassword123!'
    },
    expectedError: false
  },
  {
    name: '7️⃣ Login Validation - Missing Credentials',
    method: 'POST',
    url: `${BASE_URL}/auth/login`,
    data: {
      email: 'test@example.com'
    },
    expectedError: true
  },
  {
    name: '8️⃣ Login Validation - Invalid Email Format',
    method: 'POST',
    url: `${BASE_URL}/auth/login`,
    data: {
      email: 'invalid-email',
      password: 'password123'
    },
    expectedError: true
  },
  {
    name: '9️⃣ Login - Non-existent User',
    method: 'POST',
    url: `${BASE_URL}/auth/login`,
    data: {
      email: 'nonexistent@test.com',
      password: 'password123'
    },
    expectedError: true
  },
  {
    name: '🔟 Forgot Password - Invalid Email',
    method: 'POST',
    url: `${BASE_URL}/auth/forgot-password`,
    data: {
      email: 'invalid-email'
    },
    expectedError: true
  }
];

async function runTests() {
  console.log('\n');
  console.log('═'.repeat(70));
  console.log('🧪 BACKEND VALIDATION TESTING SUITE');
  console.log('═'.repeat(70));
  console.log(`📍 Server URL: ${BASE_URL}`);
  console.log(`⏰ Test Started: ${new Date().toLocaleString()}`);
  console.log('═'.repeat(70) + '\n');

  let passed = 0;
  let failed = 0;
  let errors = [];

  for (const test of tests) {
    try {
      const config = {
        method: test.method,
        url: test.url,
        data: test.data,
        validateStatus: () => true // Don't throw on any status
      };

      const response = await axios(config);
      
      const isError = response.status >= 400;
      const testPassed = isError === test.expectedError;

      if (testPassed) {
        console.log(`✅ ${test.name}`);
        console.log(`   Status: ${response.status}`);
        console.log(`   Response: ${JSON.stringify(response.data).substring(0, 80)}...`);
        passed++;
      } else {
        console.log(`❌ ${test.name}`);
        console.log(`   Expected Error: ${test.expectedError}, Got Error: ${isError}`);
        console.log(`   Status: ${response.status}`);
        failed++;
        errors.push({ test: test.name, issue: 'Unexpected response' });
      }
      console.log('');

    } catch (error) {
      console.log(`⚠️  ${test.name}`);
      console.log(`   Error: ${error.message}`);
      failed++;
      errors.push({ test: test.name, error: error.message });
      console.log('');
    }
  }

  // Summary
  console.log('\n' + '═'.repeat(70));
  console.log('📊 TEST SUMMARY');
  console.log('═'.repeat(70));
  console.log(`✅ Passed: ${passed}/${tests.length}`);
  console.log(`❌ Failed: ${failed}/${tests.length}`);
  
  if (errors.length > 0) {
    console.log('\n⚠️  Failed Tests:');
    errors.forEach(err => {
      console.log(`   - ${err.test}`);
      if (err.error) console.log(`     Error: ${err.error}`);
      if (err.issue) console.log(`     Issue: ${err.issue}`);
    });
  }

  console.log('═'.repeat(70));
  console.log(`⏱️  Test Completed: ${new Date().toLocaleString()}`);
  console.log('═'.repeat(70) + '\n');

  process.exit(failed > 0 ? 1 : 0);
}

// Check server connection first
axios.get(`${BASE_URL.replace('/api', '')}/`)
  .then(() => {
    console.log('✅ Server is online - Starting validation tests...\n');
    runTests();
  })
  .catch(() => {
    console.error('❌ Server is not responding on http://localhost:5000/');
    console.error('Please ensure the backend server is running');
    process.exit(1);
  });

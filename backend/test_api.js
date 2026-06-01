const http = require('http');

const data = JSON.stringify({
  email: 'admin@pcm.com.br',
  password: 'admin123'
});

const options = {
  hostname: 'localhost',
  port: 3333,
  path: '/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': data.length
  }
};

console.log('Testing API login...');
console.log('Sending request to http://localhost:3333/auth/login');

const req = http.request(options, res => {
  console.log(`Status: ${res.statusCode}`);
  console.log(`Headers: ${JSON.stringify(res.headers)}`);
  
  let body = '';
  res.on('data', chunk => {
    body += chunk;
  });
  res.on('end', () => {
    console.log('Response body:');
    console.log(body);
  });
});

req.on('error', error => {
  console.error('Error:', error.message);
  console.error('Error code:', error.code);
});

req.write(data);
req.end();

console.log('Request sent.');
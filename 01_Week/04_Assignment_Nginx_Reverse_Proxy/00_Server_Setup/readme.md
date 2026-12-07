# Server Setup

I am creating two servers `Frontend` and `Backend` server.

## 1.0 Nodejs Installation

```bash
sudo apt update
sudo apt install nodejs npm -y
```

### 1.1 Verify Nodejs version

```bash
node -v
npm -v
```

Output

```txt
v18.19.1
9.2.0
```

## 2. Create Working Directories

```bash
mkdir -p ~/reverse-proxy-lab/frontend
mkdir -p ~/reverse-proxy-lab/backend

cd ~/reverse-proxy-lab
```

## 3.0 Creating Backend Server

```bash
vim ~/reverse-proxy-lab/backend/server.js
```

### 3.1 Write the below in the file

```txt
const http = require('node:http');

const hostname = '127.0.0.1';
const port = 5000;

const users = [
    { id: 1, name: 'Archit', role: 'Developer' },
    { id: 2, name: 'Rahul', role: 'DevOps Engineer' },
    { id: 3, name: 'Amit', role: 'Frontend Developer' }
];

const server = http.createServer((req, res) => {

    console.log(`Request received: ${req.method} ${req.url}`);
    console.log(`Client IP: ${req.socket.remoteAddress}`);
    console.log(`Forwarded IP: ${req.headers['x-forwarded-for']}`);

    if (req.url === '/api/users' && req.method === 'GET') {

        res.writeHead(200, {
            'Content-Type': 'application/json'
        });

        res.end(JSON.stringify({
            success: true,
            message: 'Backend API is working!',
            users: users
        }));

    } else if (req.url === '/api/health') {

        res.writeHead(200, {
            'Content-Type': 'application/json'
        });

        res.end(JSON.stringify({
            status: 'healthy',
            service: 'backend'
        }));

    } else {

        res.writeHead(404, {
            'Content-Type': 'application/json'
        });

        res.end(JSON.stringify({
            success: false,
            message: 'API endpoint not found'
        }));
    }

});

server.listen(port, hostname, () => {
    console.log(`Backend running at http://${hostname}:${port}`);
});
```

## 4.0 Create the Frontend Server

```bash
vim ~/reverse-proxy-lab/frontend/index.html
```

### 4.1 Write the below in the file

```txt
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <title>NGINX Reverse Proxy Lab</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f6f9;
            padding: 40px;
        }

        .container {
            max-width: 650px;
            margin: auto;
            background: white;
            padding: 30px;
            border-radius: 10px;
        }

        h1 {
            color: #2563eb;
        }

        button {
            padding: 12px 20px;
            background: #2563eb;
            color: white;
            border: none;
            cursor: pointer;
            border-radius: 5px;
        }

        li {
            padding: 10px;
            margin: 8px 0;
            background: #f1f5f9;
        }
    </style>
</head>

<body>

    <div class="container">

        <h1>NGINX Reverse Proxy Assignment</h1>

        <p>Frontend Application is running successfully!</p>

        <p>
            Frontend Port: <strong>3000</strong>
        </p>

        <button onclick="loadUsers()">
            Fetch Users from Backend
        </button>

        <h3>Backend API Response:</h3>

        <ul id="users">
            <li>Click the button to fetch users.</li>
        </ul>

        <p id="status"></p>

    </div>

    <script>

        async function loadUsers() {

            const status = document.getElementById('status');
            const usersList = document.getElementById('users');

            try {

                status.textContent = 'Fetching users...';

                const response = await fetch('/api/users');

                if (!response.ok) {
                    throw new Error(`HTTP ${response.status}`);
                }

                const data = await response.json();

                usersList.innerHTML = '';

                data.users.forEach(user => {

                    const li = document.createElement('li');

                    li.textContent =
                        `${user.name} - ${user.role}`;

                    usersList.appendChild(li);

                });

                status.textContent =
                    'Backend API connected successfully!';

            } catch (error) {

                status.textContent =
                    'Backend API Error: ' + error.message;

            }

        }

    </script>

</body>

</html>
```

### 4.2 Create the Frontend Server.js

```bash
vim ~/reverse-proxy-lab/frontend/server.js
```

### 4.3 Write the below

```txt
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const hostname = '127.0.0.1';
const port = 3000;

const server = http.createServer((req, res) => {

    if (req.url === '/' && req.method === 'GET') {

        const filePath = path.join(__dirname, 'index.html');

        fs.readFile(filePath, (err, content) => {

            if (err) {
                res.writeHead(500);
                res.end('Unable to load frontend');
                return;
            }

            res.writeHead(200, {
                'Content-Type': 'text/html'
            });

            res.end(content);

        });

    } else {

        res.writeHead(404);
        res.end('Page not found');

    }

});

server.listen(port, hostname, () => {
    console.log(`Frontend running at http://${hostname}:${port}`);
});
```

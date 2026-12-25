#!/bin/bash
set -euo pipefail

dnf install -y httpd

install -d -m 0755 /var/www/html

cat > /var/www/html/index.html <<'PORTFOLIO_HTML'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Jerry Williams | Cloud Engineering</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #0f172a;
            color: #f8fafc;
            display: grid;
            place-items: center;
            min-height: 100vh;
            margin: 0;
        }
        .container {
            background: #1e293b;
            padding: 48px;
            border-radius: 16px;
            border: 1px solid #334155;
            max-width: 650px;
            margin: 20px;
            text-align: center;
        }
        h1 { color: #ff9900; }
        p { color: #cbd5e1; line-height: 1.6; }
        .status { color: #4ade80; font-weight: bold; }
        a { color: #93c5fd; }
    </style>
</head>
<body>
    <main class="container">
        <p class="status">WEB SERVER ONLINE</p>
        <h1>Jerry Williams</h1>
        <h2>Cloud Engineering Portfolio</h2>
        <p>Project 01: Custom Apache Web Server</p>
        <p>Amazon Linux 2023 | Apache | Terraform</p>
        <p>Infrastructure Automation and AWS User Data</p>
        <a href="https://github.com/jay23499">
            View My GitHub Portfolio
        </a>
    </main>
</body>
</html>

PORTFOLIO_HTML

chown root:root /var/www/html/index.html
chmod 644 /var/www/html/index.html

systemctl enable --now httpd
systemctl restart httpd

curl --fail --silent --show-error http://127.0.0.1/ > /dev/null

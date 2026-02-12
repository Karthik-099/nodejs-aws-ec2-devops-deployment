#!/bin/bash
set -e

yum update -y
yum install -y docker git

systemctl start docker
systemctl enable docker

usermod -a -G docker ec2-user

curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

nvm install 18
nvm use 18

npm install -g pm2

mkdir -p /opt/app
cd /opt/app

cat > /etc/systemd/system/nodejs-app.service <<EOF
[Unit]
Description=Node.js Application
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/opt/app
Environment=NODE_ENV=${environment}
Environment=PORT=3000
ExecStart=/usr/bin/node /opt/app/src/server.js
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable nodejs-app

echo "User data script completed"

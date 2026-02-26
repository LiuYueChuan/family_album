#!/bin/bash

# 家庭相册后端环境安装脚本

echo "=== 开始安装环境 ==="

# 1. 安装 OpenJDK 17
echo "[1/5] 安装 OpenJDK 17..."
apt-get update
apt-get install -y openjdk-17-jdk

# 配置环境变量
echo 'export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64' >> ~/.bashrc
echo 'export PATH=$PATH:$JAVA_HOME/bin' >> ~/.bashrc
source ~/.bashrc

java -version

# 2. 安装 Maven
echo "[2/5] 安装 Maven..."
apt-get install -y maven

mvn -version

# 3. 安装 MySQL 8.0
echo "[3/5] 安装 MySQL..."
apt-get install -y mysql-server

# 启动 MySQL
systemctl start mysql
systemctl enable mysql

# 创建数据库
mysql -e "CREATE DATABASE IF NOT EXISTS family_album CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -e "CREATE USER IF NOT EXISTS 'album'@'localhost' IDENTIFIED BY 'album123';"
mysql -e "GRANT ALL PRIVILEGES ON family_album.* TO 'album'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"

echo "MySQL 用户: album, 密码: album123"

# 4. 安装 Nacos
echo "[4/5] 安装 Nacos..."
mkdir -p /opt/nacos
cd /opt/nacos

# 下载 Nacos
wget https://github.com/alibaba/nacos/releases/download/2.2.3/nacos-server-2.2.3.tar.gz
tar -xzf nacos-server-2.2.3.tar.gz

# 创建启动脚本
cat > /opt/nacos/nacos/bin/start.sh << 'EOF'
#!/bin/bash
cd /opt/nacos/nacos/bin
sh startup.sh -m standalone
EOF

chmod +x /opt/nacos/nacos/bin/start.sh

# 创建 systemd 服务
cat > /etc/systemd/system/nacos.service << 'EOF'
[Unit]
Description=Nacos Server
After=network.target

[Service]
Type=forking
ExecStart=/opt/nacos/nacos/bin/start.sh
ExecStop=/opt/nacos/nacos/bin/shutdown.sh
User=root
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable nacos

# 5. 导入数据库
echo "[5/5] 导入数据库..."
cd /root/.openclaw/workspace/family_album/backend/album-service/src/main/resources/db
mysql -u album -palbum123 family_album < schema.sql

echo ""
echo "=== 安装完成 ==="
echo ""
echo "启动命令:"
echo "  Nacos:    systemctl start nacos"
echo "  MySQL:    systemctl start mysql"
echo ""
echo "Nacos 控制台: http://localhost:8848/nacos"
echo "默认账号: nacos / nacos"
echo ""
echo "MySQL:"
echo "  数据库: family_album"
echo "  用户: album"
echo "  密码: album123"

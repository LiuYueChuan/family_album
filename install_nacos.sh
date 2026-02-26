#!/bin/bash

# Nacos 快速安装脚本（使用内嵌数据库）

echo "=== 安装 Nacos ==="

mkdir -p /opt/nacos
cd /opt/nacos

# 尝试多个下载源
SOURCES=(
    "https://github.com/alibaba/nacos/releases/download/2.2.3/nacos-server-2.2.3.tar.gz"
    "https://gh.api.99988866.xyz/https://github.com/alibaba/nacos/releases/download/2.2.3/nacos-server-2.2.3.tar.gz"
    "https://mirror.ghproxy.com/https://github.com/alibaba/nacos/releases/download/2.2.3/nacos-server-2.2.3.tar.gz"
)

for url in "${SOURCES[@]}"; do
    echo "尝试下载: $url"
    if wget --timeout=60 -O nacos-server.tar.gz "$url" 2>/dev/null; then
        echo "下载成功!"
        break
    fi
    echo "下载失败，尝试下一个源..."
done

if [ ! -f nacos-server.tar.gz ] || [ ! -s nacos-server.tar.gz ]; then
    echo "所有下载源都失败，请手动下载 Nacos"
    echo "下载地址: https://github.com/alibaba/nacos/releases/download/2.2.3/nacos-server-2.2.3.tar.gz"
    echo "上传到: /opt/nacos/nacos-server.tar.gz"
    exit 1
fi

# 解压
tar -xzf nacos-server.tar.gz

# 配置 standalone 模式
cd nacos/conf
sed -i 's/^#.*spring.sql.init.platform=.*/spring.sql.init.platform=embedded/' application.properties

# 启动脚本
cd /opt/nacos/nacos/bin
cat > start-nacos.sh << 'EOF'
#!/bin/bash
cd /opt/nacos/nacos/bin
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
sh startup.sh -m standalone
EOF
chmod +x start-nacos.sh

# 创建 systemd 服务
cat > /etc/systemd/system/nacos.service << 'EOF'
[Unit]
Description=Nacos Server
After=network.target

[Service]
Type=forking
Environment="JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64"
ExecStart=/opt/nacos/nacos/bin/start-nacos.sh
ExecStop=/opt/nacos/nacos/bin/shutdown.sh
User=root
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable nacos

echo ""
echo "=== Nacos 安装完成 ==="
echo "启动命令: systemctl start nacos"
echo "控制台: http://localhost:8848/nacos"
echo "默认账号: nacos / nacos"

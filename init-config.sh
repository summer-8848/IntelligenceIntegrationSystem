#!/bin/bash
# 初始化配置脚本

set -e

echo "=========================================="
echo "IntelligenceIntegrationSystem 配置初始化"
echo "=========================================="
echo ""

# 检查config.json是否存在
if [ ! -f "config.json" ]; then
    echo "创建配置文件 config.json..."
    cp config_example.json config.json
    
    # 修改MongoDB连接配置为docker服务名
    if [[ "$OSTYPE" == "darwin"* ]] || [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # macOS和Linux使用sed
        sed -i.bak 's/"host": "localhost"/"host": "mongodb"/' config.json
        rm -f config.json.bak
    fi
    
    echo "✓ config.json 已创建"
    echo ""
    echo "重要提示："
    echo "1. 如需使用AI分析功能，请编辑 config.json 并配置 ai_service 部分"
    echo "2. 如需访问外网新闻源，请在 docker-compose.yml 中配置代理"
    echo ""
else
    echo "✓ config.json 已存在，跳过创建"
    echo ""
fi

# 检查Authentication.db是否存在
if [ ! -f "Authentication.db" ]; then
    echo "需要创建初始用户账号"
    echo "请在启动docker-compose后，执行以下命令创建用户："
    echo ""
    echo "  docker exec -it iis-web python Scripts/UserManagerConsole.py"
    echo ""
else
    echo "✓ Authentication.db 已存在"
    echo ""
fi

echo "配置初始化完成！"
echo ""
echo "下一步操作："
echo "1. 启动服务: docker-compose up -d"
echo "2. 创建用户: docker exec -it iis-web python Scripts/UserManagerConsole.py"
echo "3. 访问系统: http://localhost:5000"
echo ""

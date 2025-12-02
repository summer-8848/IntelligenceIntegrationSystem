#!/bin/bash
# IntelligenceIntegrationSystem Docker 一键启动脚本

set -e

echo "=========================================="
echo "IntelligenceIntegrationSystem"
echo "情报整合系统 - Docker一键启动"
echo "=========================================="
echo ""

# 检查Docker是否安装
if ! command -v docker &> /dev/null; then
    echo "❌ 错误: 未找到Docker，请先安装Docker"
    echo "   访问: https://docs.docker.com/get-docker/"
    exit 1
fi

# 检查Docker Compose是否安装
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ 错误: 未找到Docker Compose，请先安装Docker Compose"
    echo "   访问: https://docs.docker.com/compose/install/"
    exit 1
fi

# 使用正确的docker-compose命令
DOCKER_COMPOSE="docker-compose"
if ! command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
fi

echo "步骤 1/5: 检查环境..."
echo "✓ Docker 已安装"
echo "✓ Docker Compose 已安装"
echo ""

# 初始化Git子模块
if [ -d ".git" ]; then
    echo "步骤 2/5: 初始化Git子模块..."
    git submodule update --init --recursive 2>/dev/null || echo "  (跳过: 非Git仓库或子模块已初始化)"
    echo ""
else
    echo "步骤 2/5: Git子模块检查 (跳过: 非Git仓库)"
    echo ""
fi

# 创建配置文件
echo "步骤 3/5: 初始化配置文件..."
if [ ! -f "config.json" ]; then
    cp config_example.json config.json
    
    # 修改MongoDB主机为Docker服务名
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' 's/"host": "localhost"/"host": "mongodb"/' config.json
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        sed -i 's/"host": "localhost"/"host": "mongodb"/' config.json
    fi
    
    echo "✓ config.json 已创建"
else
    echo "✓ config.json 已存在"
fi

# 创建.env文件
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "✓ .env 已创建"
else
    echo "✓ .env 已存在"
fi
echo ""

# 启动服务
echo "步骤 4/5: 启动Docker服务..."
echo "  正在构建镜像（首次运行需要几分钟）..."
$DOCKER_COMPOSE build --quiet
echo "✓ 镜像构建完成"

echo "  正在启动服务..."
$DOCKER_COMPOSE up -d
echo "✓ 服务已启动"
echo ""

# 等待服务健康
echo "步骤 5/5: 等待服务启动..."
echo "  等待MongoDB启动..."
for i in {1..30}; do
    if $DOCKER_COMPOSE ps | grep -q "mongodb.*healthy"; then
        echo "✓ MongoDB已就绪"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "⚠ MongoDB启动超时，请检查日志: docker-compose logs mongodb"
    fi
    sleep 1
done

echo "  等待Web服务启动..."
for i in {1..60}; do
    if curl -sf http://localhost:5000/maintenance/ping > /dev/null 2>&1; then
        echo "✓ Web服务已就绪"
        break
    fi
    if [ $i -eq 60 ]; then
        echo "⚠ Web服务启动超时，请检查日志: docker-compose logs web"
    fi
    sleep 1
done
echo ""

# 检查服务状态
echo "=========================================="
echo "服务状态:"
echo "=========================================="
$DOCKER_COMPOSE ps
echo ""

# 提示创建用户
echo "=========================================="
echo "✓ 启动完成！"
echo "=========================================="
echo ""
echo "下一步操作："
echo ""
echo "1. 创建管理员账号（必需）："
echo "   docker exec -it iis-web python Scripts/UserManagerConsole.py"
echo ""
echo "2. 访问系统："
echo "   公开页面: http://localhost:5000"
echo "   登录页面: http://localhost:5000/login"
echo ""
echo "3. 配置AI服务（可选）："
echo "   编辑 config.json 中的 ai_service 部分"
echo "   然后执行: docker-compose restart web"
echo ""
echo "4. 查看日志："
echo "   docker-compose logs -f"
echo ""
echo "5. 停止服务："
echo "   docker-compose stop"
echo ""
echo "详细文档请参阅: DOCKER_DEPLOYMENT.md"
echo ""

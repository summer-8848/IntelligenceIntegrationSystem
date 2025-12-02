# Docker 部署说明

## 为什么选择 Docker 部署？

相比传统部署方式，Docker 部署具有以下优势：

### ✅ 简单快速
- **一键启动**：运行 `./quick-start.sh` 即可启动完整系统
- **自动配置**：自动配置MongoDB、Web服务、采集器
- **无需手动安装依赖**：Docker镜像包含所有必需的软件和库

### ✅ 环境隔离
- **独立环境**：不会影响宿主机的其他软件
- **版本一致**：确保Python、MongoDB等版本统一
- **避免冲突**：不会与宿主机的其他服务产生端口或依赖冲突

### ✅ 易于维护
- **快速重启**：`docker-compose restart` 秒级重启服务
- **日志管理**：统一的日志查看和管理
- **数据持久化**：使用Docker volumes保证数据安全

### ✅ 可移植性
- **跨平台**：Windows、macOS、Linux 统一部署方式
- **易于迁移**：可以轻松迁移到其他机器或云服务器
- **便于扩展**：未来可以轻松添加更多服务

## 部署架构

Docker Compose 会启动以下容器：

```
┌─────────────────────────────────────────────────┐
│                  Host Machine                    │
│                                                  │
│  ┌────────────────────────────────────────────┐ │
│  │         Docker Network (iis-network)       │ │
│  │                                            │ │
│  │  ┌──────────────┐  ┌──────────────────┐  │ │
│  │  │   MongoDB    │  │   Web Service    │  │ │
│  │  │   (27017)    │◄─┤   (Flask:5000)   │  │ │
│  │  └──────────────┘  └──────────────────┘  │ │
│  │         ▲                    ▲            │ │
│  │         │                    │            │ │
│  │         │          ┌─────────┴──────┐    │ │
│  │         └──────────┤   Collector    │    │ │
│  │                    │   (Scraper)    │    │ │
│  │                    └────────────────┘    │ │
│  └────────────────────────────────────────────┘ │
│                                                  │
│  Volumes (Data Persistence):                     │
│  • mongodb_data                                  │
│  • content_storage                               │
│  • conversion                                    │
│  • intelligence_index                            │
└─────────────────────────────────────────────────┘
```

## 快速开始

### 1. 安装 Docker

#### Windows
下载并安装 [Docker Desktop for Windows](https://docs.docker.com/desktop/install/windows-install/)

#### macOS
下载并安装 [Docker Desktop for Mac](https://docs.docker.com/desktop/install/mac-install/)

#### Linux (Ubuntu/Debian)
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
newgrp docker
```

### 2. 克隆项目

```bash
git clone https://github.com/SleepySoft/IntelligenceIntegrationSystem.git
cd IntelligenceIntegrationSystem
git submodule update --init --recursive
```

### 3. 一键启动

```bash
./quick-start.sh
```

启动脚本会自动：
1. ✓ 检查 Docker 环境
2. ✓ 初始化配置文件
3. ✓ 构建 Docker 镜像
4. ✓ 启动所有服务
5. ✓ 等待服务就绪

### 4. 创建管理员账号

```bash
docker exec -it iis-web python Scripts/UserManagerConsole.py
```

按提示输入：
- 用户名（例如：admin）
- 密码（请设置强密码）

### 5. 访问系统

打开浏览器访问：
- **公开页面**: http://localhost:5000
- **登录页面**: http://localhost:5000/login

使用刚才创建的账号登录。

## 配置说明

### 基础配置

所有配置都在 `config.json` 文件中，该文件会在首次启动时自动从 `config_example.json` 创建。

### AI 服务配置（可选但推荐）

要启用AI分析功能，需要配置AI服务：

1. 编辑 `config.json`：

```json
{
  "intelligence_hub": {
    "ai_service": {
      "url": "https://api.siliconflow.cn",
      "token": "sk-your-actual-token-here",
      "model": "deepseek-ai/DeepSeek-R1"
    }
  }
}
```

2. 重启Web服务：

```bash
docker-compose restart web
```

### 代理配置（访问外网新闻源）

如果需要抓取国外新闻源，需要配置代理：

1. 编辑 `docker-compose.yml`，在 `web` 和 `collector` 服务中添加：

```yaml
environment:
  - HTTP_PROXY=http://your-proxy-server:port
  - HTTPS_PROXY=http://your-proxy-server:port
```

2. 重启服务：

```bash
docker-compose restart web collector
```

## 常用操作

### 查看服务状态

```bash
docker-compose ps
```

### 查看日志

```bash
# 查看所有服务日志
docker-compose logs -f

# 查看特定服务
docker-compose logs -f web
docker-compose logs -f collector
```

### 停止服务

```bash
docker-compose stop
```

### 重启服务

```bash
docker-compose restart
```

### 停止并删除容器

```bash
docker-compose down
```

### 完全清理（包括数据）

```bash
docker-compose down -v
```

⚠️ **警告**：这会删除所有数据，包括数据库！

## 数据管理

### 数据存储位置

Docker 使用 volumes 持久化数据，即使容器删除，数据也不会丢失：

- `mongodb_data` - 数据库数据
- `content_storage` - 抓取的新闻内容
- `conversion` - AI对话记录
- `intelligence_index` - 向量索引

### 备份数据

```bash
# 备份MongoDB
docker exec iis-mongodb mongodump --out /data/backup
docker cp iis-mongodb:/data/backup ./mongodb_backup_$(date +%Y%m%d)

# 备份配置文件
cp config.json config.json.backup
cp Authentication.db Authentication.db.backup
```

### 恢复数据

```bash
# 恢复MongoDB
docker cp ./mongodb_backup iis-mongodb:/data/restore
docker exec iis-mongodb mongorestore /data/restore

# 恢复配置文件
cp config.json.backup config.json
cp Authentication.db.backup Authentication.db
docker-compose restart
```

## 故障排查

### 端口被占用

如果5000端口已被占用，修改 `docker-compose.yml`：

```yaml
services:
  web:
    ports:
      - "8080:5000"  # 改为8080或其他端口
```

### 服务无法启动

1. 查看详细日志：
```bash
docker-compose logs web
```

2. 检查配置文件：
```bash
cat config.json
```

3. 重新构建镜像：
```bash
docker-compose build --no-cache
docker-compose up -d
```

### MongoDB 连接失败

确保 `config.json` 中的 MongoDB 配置：

```json
"mongodb": {
  "host": "mongodb",  // 必须是 "mongodb"，不是 "localhost"
  "port": 27017
}
```

### Playwright 浏览器问题

如果遇到浏览器相关错误，重新构建镜像：

```bash
docker-compose build --no-cache web collector
docker-compose up -d
```

## 性能优化

### 调整资源限制

编辑 `docker-compose.yml`：

```yaml
services:
  web:
    deploy:
      resources:
        limits:
          cpus: '2'      # 限制CPU使用
          memory: 2G     # 限制内存使用
```

### 调整Worker数量

根据CPU核心数调整Worker：

```yaml
services:
  web:
    environment:
      - WORKERS=4      # 根据实际情况调整
```

## 更新系统

```bash
# 1. 停止服务
docker-compose down

# 2. 更新代码
git pull
git submodule update --recursive

# 3. 重新构建并启动
docker-compose build
docker-compose up -d
```

## 生产环境部署建议

### 1. 使用反向代理

使用 Nginx 作为反向代理并启用 HTTPS：

```nginx
server {
    listen 80;
    server_name your-domain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name your-domain.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://localhost:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### 2. 修改默认密码

- MongoDB 密码（`.env` 文件）
- API Token（`config.json` 文件）
- 管理员密码（UserManagerConsole.py）

### 3. 配置防火墙

```bash
# 只开放必要的端口
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

### 4. 定期备份

设置定时任务备份数据：

```bash
# 编辑 crontab
crontab -e

# 添加每日凌晨2点备份
0 2 * * * /path/to/backup-script.sh
```

### 5. 监控和日志

使用 Docker 日志驱动：

```yaml
services:
  web:
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

## 与传统部署的对比

| 特性 | Docker 部署 | 传统部署 |
|------|------------|----------|
| 安装时间 | ⚡ 5-10分钟 | ⏰ 30-60分钟 |
| 依赖管理 | ✅ 自动处理 | ❌ 手动安装 |
| 环境隔离 | ✅ 完全隔离 | ❌ 共享环境 |
| 跨平台 | ✅ 统一方式 | ❌ 各平台不同 |
| 易于维护 | ✅ 简单命令 | ❌ 需要经验 |
| 数据迁移 | ✅ 导出volumes | ❌ 复杂操作 |
| 回滚 | ✅ 秒级回滚 | ❌ 困难 |

## 技术支持

- **GitHub Issues**: https://github.com/SleepySoft/IntelligenceIntegrationSystem/issues
- **详细文档**: [DOCKER_DEPLOYMENT.md](DOCKER_DEPLOYMENT.md)
- **主README**: [README.md](README.md)

## FAQ

**Q: Docker 部署会影响性能吗？**  
A: Docker 的性能开销很小（通常<5%），对于本项目来说几乎可以忽略。

**Q: 可以在云服务器上部署吗？**  
A: 完全可以！Docker 部署方式特别适合云服务器。

**Q: 需要多少资源？**  
A: 建议至少 2核 CPU、4GB 内存、10GB 磁盘空间。

**Q: 如何升级到最新版本？**  
A: 运行 `git pull` 然后 `docker-compose build && docker-compose up -d`

**Q: 数据会丢失吗？**  
A: 不会。数据存储在 Docker volumes 中，即使容器删除也不会丢失。

**Q: 可以同时运行多个实例吗？**  
A: 可以，但需要修改端口避免冲突。

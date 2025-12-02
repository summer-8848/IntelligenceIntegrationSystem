# Docker 一键部署指南

本指南将帮助你使用 Docker Compose 快速部署 IntelligenceIntegrationSystem（情报整合系统）。

## 前置要求

- Docker (版本 20.10+)
- Docker Compose (版本 2.0+)
- 至少 4GB 可用内存
- 至少 10GB 可用磁盘空间

## 快速启动

### 1. 克隆项目

```bash
git clone https://github.com/SleepySoft/IntelligenceIntegrationSystem.git
cd IntelligenceIntegrationSystem
git submodule update --init --recursive
```

### 2. 初始化配置

运行初始化脚本创建配置文件：

```bash
./init-config.sh
```

或者手动创建：

```bash
cp config_example.json config.json
```

**重要：** 编辑 `config.json` 文件，修改以下配置：

```json
{
  "intelligence_hub": {
    "mongodb": {
      "host": "mongodb",
      "port": 27017,
      "user": "",
      "password": ""
    }
  }
}
```

### 3. 配置环境变量（可选）

如果需要修改默认配置，复制并编辑环境变量文件：

```bash
cp .env.example .env
# 编辑 .env 文件设置MongoDB密码、代理等
```

### 4. 启动服务

```bash
docker-compose up -d
```

首次启动会构建镜像，需要几分钟时间。

### 5. 创建管理员账号

等待服务启动完成后（约30秒），创建管理员账号：

```bash
docker exec -it iis-web python Scripts/UserManagerConsole.py
```

按照提示输入用户名和密码。

### 6. 访问系统

- 公开页面: http://localhost:5000
- 登录页面: http://localhost:5000/login

## 服务架构

Docker Compose 会启动以下服务：

1. **mongodb** - MongoDB数据库 (端口 27017)
2. **web** - IntelligenceHub Web服务 (端口 5000)
3. **collector** - 新闻采集器服务

## 常用命令

### 查看服务状态

```bash
docker-compose ps
```

### 查看日志

```bash
# 查看所有服务日志
docker-compose logs -f

# 查看特定服务日志
docker-compose logs -f web
docker-compose logs -f collector
docker-compose logs -f mongodb
```

### 停止服务

```bash
docker-compose stop
```

### 重启服务

```bash
docker-compose restart
```

### 完全停止并删除容器

```bash
docker-compose down
```

### 停止并删除所有数据（包括数据库）

```bash
docker-compose down -v
```

## 配置说明

### AI服务配置

要启用AI分析功能，需要编辑 `config.json` 中的 `ai_service` 部分：

```json
"ai_service": {
  "url": "https://api.siliconflow.cn",
  "token": "sk-your-api-token-here",
  "model": "deepseek-ai/DeepSeek-R1"
}
```

修改配置后需要重启Web服务：

```bash
docker-compose restart web
```

### 代理配置

如果需要通过代理访问国外新闻源，在 `docker-compose.yml` 中取消注释相关行：

```yaml
environment:
  - HTTP_PROXY=http://your-proxy:port
  - HTTPS_PROXY=http://your-proxy:port
```

### 数据持久化

以下数据会持久化保存在 Docker volumes 中：

- `mongodb_data` - MongoDB数据库数据
- `content_storage` - 抓取的新闻内容
- `conversion` - AI对话记录
- `generated` - 生成的网页
- `intelligence_index` - 向量数据库索引
- `posts` - 文章内容

此外，以下文件会映射到宿主机当前目录：

- `config.json` - 配置文件
- `Authentication.db` - 用户认证数据库

## 故障排查

### 服务无法启动

1. 检查端口占用：

```bash
# Linux/macOS
lsof -i :5000
lsof -i :27017

# Windows
netstat -ano | findstr :5000
netstat -ano | findstr :27017
```

2. 查看容器日志：

```bash
docker-compose logs web
```

### MongoDB连接失败

确保 `config.json` 中的 MongoDB host 设置为 `mongodb`（服务名），而不是 `localhost`。

### 采集器无法工作

1. 检查采集器日志：

```bash
docker-compose logs collector
```

2. 确保Web服务已启动并健康：

```bash
docker-compose ps
curl http://localhost:5000/maintenance/ping
```

### 无法访问外网新闻源

1. 在 `docker-compose.yml` 中配置代理
2. 或者在 `config.json` 中的 `collector.global_site_proxy` 部分配置代理

## 用户管理

### 添加新用户

```bash
docker exec -it iis-web python Scripts/UserManagerConsole.py
```

### 修改用户密码

```bash
docker exec -it iis-web python Scripts/UserManagerConsole.py
```

## 数据备份

### 备份MongoDB数据

```bash
docker exec iis-mongodb mongodump --out /data/backup
docker cp iis-mongodb:/data/backup ./mongodb_backup
```

### 恢复MongoDB数据

```bash
docker cp ./mongodb_backup iis-mongodb:/data/backup
docker exec iis-mongodb mongorestore /data/backup
```

### 备份配置和数据库文件

```bash
cp config.json config.json.backup
cp Authentication.db Authentication.db.backup
```

## 性能优化

### 调整Worker数量

编辑 `docker-compose.yml`，为Web服务添加环境变量：

```yaml
environment:
  - WORKERS=4  # 根据CPU核心数调整
```

### 限制资源使用

```yaml
services:
  web:
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
```

## 安全建议

1. **修改默认密码**：在 `.env` 中修改 MongoDB 默认密码
2. **使用HTTPS**：在生产环境中配置反向代理（如Nginx）并启用HTTPS
3. **限制访问**：配置防火墙规则，只允许必要的端口访问
4. **定期备份**：建立定期备份计划
5. **更新Token**：修改 `config.json` 中的API Token

## 更新系统

```bash
# 停止服务
docker-compose down

# 拉取最新代码
git pull
git submodule update --recursive

# 重新构建并启动
docker-compose build
docker-compose up -d
```

## 卸载

完全删除系统和所有数据：

```bash
docker-compose down -v
docker rmi intelligenceintegrationsystem-web intelligenceintegrationsystem-collector
rm -rf content_storage conversion templates/generated IntelligenceIndex
rm config.json Authentication.db
```

## 技术支持

如有问题，请访问：
- GitHub Issues: https://github.com/SleepySoft/IntelligenceIntegrationSystem/issues
- 知乎讨论: https://zhuanlan.zhihu.com/p/1957783829684154704

## 许可证

参见项目根目录的 LICENSE 文件。

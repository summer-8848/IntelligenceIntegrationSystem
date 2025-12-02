# 🐳 Docker 一键部署 - 快速开始

> 使用 Docker 部署情报整合系统，只需 3 步！

## 📋 前置要求

- 安装 Docker Desktop（Windows/Mac）或 Docker Engine（Linux）
- 至少 4GB 内存和 10GB 磁盘空间

### 安装 Docker

**Windows / macOS:**  
下载并安装 [Docker Desktop](https://www.docker.com/products/docker-desktop/)

**Linux (Ubuntu/Debian):**
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
```

## 🚀 三步启动

### 第一步：克隆项目

```bash
git clone https://github.com/SleepySoft/IntelligenceIntegrationSystem.git
cd IntelligenceIntegrationSystem
git submodule update --init --recursive
```

### 第二步：一键启动

```bash
./quick-start.sh
```

脚本会自动：
- ✅ 检查 Docker 环境
- ✅ 初始化配置文件
- ✅ 构建 Docker 镜像
- ✅ 启动所有服务（MongoDB、Web、Collector）
- ✅ 等待服务就绪

**首次启动大约需要 5-10 分钟**（主要是下载和构建镜像）

### 第三步：创建管理员账号

```bash
docker exec -it iis-web python Scripts/UserManagerConsole.py
```

按提示输入：
- 用户名：admin（或其他你喜欢的名字）
- 密码：请设置一个强密码

## 🎉 完成！

现在你可以访问系统了：

- **公开页面**: http://localhost:5000
- **登录页面**: http://localhost:5000/login

使用刚才创建的账号登录即可！

---

## 📝 配置 AI 服务（可选）

如果想让系统自动分析和评分新闻，需要配置 AI 服务：

1. 编辑 `config.json` 文件：

```json
{
  "intelligence_hub": {
    "ai_service": {
      "url": "https://api.siliconflow.cn",
      "token": "sk-你的API密钥",
      "model": "deepseek-ai/DeepSeek-R1"
    }
  }
}
```

2. 重启 Web 服务：

```bash
docker-compose restart web
```

---

## 🌐 配置代理（访问外网新闻）

如果需要抓取国外新闻源（如 BBC、VOA 等），需要配置代理：

编辑 `docker-compose.yml`，取消注释代理配置：

```yaml
environment:
  - HTTP_PROXY=http://你的代理地址:端口
  - HTTPS_PROXY=http://你的代理地址:端口
```

然后重启服务：

```bash
docker-compose restart
```

---

## 🛠️ 常用命令

### 查看服务状态
```bash
docker-compose ps
```

### 查看日志
```bash
# 查看所有日志
docker-compose logs -f

# 查看 Web 服务日志
docker-compose logs -f web

# 查看采集器日志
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

### 完全停止（删除容器）
```bash
docker-compose down
```

---

## ❓ 遇到问题？

### 端口被占用

如果 5000 端口已被使用，修改 `docker-compose.yml`：

```yaml
ports:
  - "8080:5000"  # 改成其他端口
```

### 服务启动失败

查看详细日志：
```bash
docker-compose logs web
docker-compose logs collector
```

### MongoDB 连接失败

确保 `config.json` 中：
```json
"mongodb": {
  "host": "mongodb",  // 必须是 "mongodb"，不是 "localhost"
  "port": 27017
}
```

---

## 📚 更多文档

- [详细部署指南](DOCKER_DEPLOYMENT.md)
- [Docker 优势说明](README_DOCKER.md)
- [测试验证指南](TEST_DOCKER_SETUP.md)
- [主 README](README.md)

---

## 💡 提示

1. **首次启动较慢**：需要下载镜像和安装依赖，耐心等待
2. **数据持久化**：即使删除容器，数据也不会丢失（存储在 Docker volumes 中）
3. **定期备份**：建议定期备份 `config.json` 和 `Authentication.db`
4. **生产部署**：建议使用 HTTPS 和修改默认密码

---

## 🎯 下一步

- 配置 AI 服务开启智能分析
- 配置代理访问更多新闻源
- 探索系统的各项功能
- 查看采集到的新闻

祝使用愉快！ 🎊

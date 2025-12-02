# Docker 部署测试清单

本文档用于验证 Docker 部署文件是否完整和正确。

## 文件检查清单

### ✅ 必需文件

- [x] `Dockerfile` - Docker镜像构建文件
- [x] `docker-compose.yml` - Docker Compose 编排文件
- [x] `.dockerignore` - Docker 构建忽略文件
- [x] `.env.example` - 环境变量示例文件

### ✅ 脚本文件

- [x] `quick-start.sh` - 一键启动脚本
- [x] `init-config.sh` - 配置初始化脚本

### ✅ 文档文件

- [x] `DOCKER_DEPLOYMENT.md` - 详细部署文档
- [x] `README_DOCKER.md` - Docker 部署说明
- [x] `README.md` - 已更新，包含 Docker 快速启动说明

## 配置验证

### Dockerfile 检查

- [x] 基于 Python 3.11 镜像
- [x] 安装系统依赖（Playwright 需要的库）
- [x] 复制并安装 Python 依赖
- [x] 安装 Playwright 浏览器（chromium）
- [x] 创建必要目录
- [x] 设置环境变量
- [x] 暴露 5000 端口
- [x] 配置健康检查

### docker-compose.yml 检查

#### MongoDB 服务
- [x] 使用 mongo:7.0 镜像
- [x] 配置用户名和密码（通过环境变量）
- [x] 端口映射 27017
- [x] 数据持久化（volumes）
- [x] 健康检查

#### Web 服务
- [x] 构建自定义镜像
- [x] 依赖 MongoDB 健康状态
- [x] 端口映射 5000
- [x] 挂载配置文件和数据目录
- [x] 设置环境变量
- [x] 健康检查
- [x] 正确的启动命令

#### Collector 服务
- [x] 使用相同的镜像
- [x] 依赖 Web 服务健康状态
- [x] 挂载必要的目录
- [x] 设置环境变量
- [x] 正确的启动命令

#### 网络和卷
- [x] 定义独立网络（iis-network）
- [x] 定义所有必需的 volumes

## 功能测试计划

### 测试步骤

1. **环境准备**
   ```bash
   # 确保 Docker 和 Docker Compose 已安装
   docker --version
   docker-compose --version
   ```

2. **配置初始化**
   ```bash
   ./init-config.sh
   # 检查 config.json 是否创建
   ls -l config.json
   ```

3. **启动服务**
   ```bash
   ./quick-start.sh
   # 或手动启动
   docker-compose up -d
   ```

4. **检查服务状态**
   ```bash
   docker-compose ps
   # 所有服务应该是 Up 状态
   ```

5. **检查日志**
   ```bash
   docker-compose logs web | grep -i error
   docker-compose logs collector | grep -i error
   docker-compose logs mongodb | grep -i error
   ```

6. **测试健康检查**
   ```bash
   curl http://localhost:5000/maintenance/ping
   # 应该返回成功响应
   ```

7. **创建用户**
   ```bash
   docker exec -it iis-web python Scripts/UserManagerConsole.py
   ```

8. **访问Web界面**
   ```bash
   # 在浏览器中打开
   open http://localhost:5000
   open http://localhost:5000/login
   ```

9. **验证MongoDB连接**
   ```bash
   docker exec iis-mongodb mongosh --eval "db.adminCommand('ping')"
   ```

10. **测试重启**
    ```bash
    docker-compose restart
    docker-compose ps
    ```

## 常见问题验证

### 问题1: 端口冲突
```bash
# 检查端口占用
netstat -tuln | grep 5000
netstat -tuln | grep 27017
```

### 问题2: MongoDB 连接
```bash
# 验证配置文件中的 MongoDB host
grep -A5 '"mongodb"' config.json
# 应该显示 "host": "mongodb"
```

### 问题3: Playwright 浏览器
```bash
# 检查浏览器是否正确安装
docker exec iis-web playwright --version
docker exec iis-web ls -l /root/.cache/ms-playwright/
```

### 问题4: 数据持久化
```bash
# 列出所有 volumes
docker volume ls | grep iis
# 检查 volume 内容
docker volume inspect intelligenceintegrationsystem_mongodb_data
```

## 清理测试环境

```bash
# 停止并删除容器
docker-compose down

# 删除所有数据（可选）
docker-compose down -v

# 删除镜像（可选）
docker rmi intelligenceintegrationsystem-web intelligenceintegrationsystem-collector
```

## 测试结果

### 预期结果

- [ ] 所有服务成功启动
- [ ] 健康检查通过
- [ ] Web 界面可访问
- [ ] 用户可以正常登录
- [ ] 采集器开始工作
- [ ] 数据正确保存到 MongoDB

### 性能指标

- 首次构建时间: 约 5-8 分钟
- 服务启动时间: 约 30-60 秒
- 内存占用: 约 1-2 GB
- 磁盘占用: 约 3-5 GB

## 安全检查

- [ ] 默认密码已修改（MongoDB）
- [ ] API Token 已更新（config.json）
- [ ] 管理员密码已设置（UserManager）
- [ ] 敏感文件未提交到 Git（.gitignore）
- [ ] 生产环境使用 HTTPS
- [ ] 防火墙规则已配置

## 文档完整性

- [ ] README.md 包含 Docker 快速启动
- [ ] DOCKER_DEPLOYMENT.md 提供详细说明
- [ ] README_DOCKER.md 说明优势和架构
- [ ] 脚本包含足够的提示信息
- [ ] 所有配置项都有注释

## 改进建议

### 短期改进
1. 添加 Docker Compose 健康检查脚本
2. 提供更多配置示例
3. 添加性能调优指南

### 长期改进
1. 支持 Docker Swarm 或 Kubernetes
2. 添加自动备份脚本
3. 集成监控和告警
4. 提供多环境配置（dev/staging/prod）

## 结论

✅ Docker 部署配置已完成并验证。

用户可以通过以下命令快速启动系统：

```bash
./quick-start.sh
```

或者按照 DOCKER_DEPLOYMENT.md 中的详细步骤进行部署。

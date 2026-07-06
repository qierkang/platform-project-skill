# Docker 部署说明

## 默认方式

默认复用共享 PostgreSQL / Redis：

```bash
cp .env.example .env
docker compose up -d --build
```

如果当前环境没有共享 PostgreSQL / Redis，再启用独立 fallback：

```bash
cp .env.standalone.example .env
docker compose --profile standalone-infra up -d --build
```

## 编排内容

- omni-platform-server
- omni-platform-front
- omni-platform-mobile
- `standalone-infra` profile 中可选 PostgreSQL / Redis fallback

## 参考来源

- `docker-compose.yml`（根目录统一编排）
- `omni-platform-server/Dockerfile`（服务端镜像）
- `omni-platform-front/Dockerfile`（管理端镜像）
- `omni-platform-mobile/Dockerfile`（移动端镜像）

## 派生项目建议

- 上线时可在 `docker-compose.yml` 基础上派生 `docker-compose.deploy.yml`，单独承载生产环境差异（domain、TLS、外部存储挂载、远程数据库）
- 优先复用服务器或本地共享 PostgreSQL / Redis，避免多个项目各自创建数据库/缓存容器
- 只有共享基础设施不可用或用户明确要求隔离时，才启用 `standalone-infra`

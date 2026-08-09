# `.env` 与运行环境复核报告

> 项目目录：`/opt/rag_agent_xdclass`
> 检查日期：2026-08-09
> 配置文件：`/opt/rag_agent_xdclass/backend/.env`
> 本次操作：只读检查，没有修改 `.env` 或外部密钥

## 一、结论摘要

### 已配置并验证

- Python 虚拟环境和后端依赖已安装，`pip check` 通过。
- 前端依赖已安装，`npm ls --depth=0` 和 `npm run type-check` 通过。
- PostgreSQL、Redis、Milvus 本机服务均为 healthy，应用 `/health` 返回三个服务均为 `ok: true`。
- PostgreSQL、Redis、Milvus 的地址、端口、数据库名、Redis DB 和 Milvus 集合名已经写入 `backend/.env`。

### 尚未真正配置完成

1. DashScope 模型凭据不可视为有效：`DASHSCOPE_API_KEY` 当前只有 6 个字符，未进行外部调用验证；同时代码读取 `MODEL`，而当前 `.env` 只有 `LLM_MODEL`，所以实际生效的是代码默认值 `qwen-plus`。
2. OCR 被设置为启用，但 `OCR_ACCESS_TOKEN` 当前只有 8 个字符，`OCR_CLIENT_ID` 和 `OCR_CLIENT_SECRET` 为空，不能视为可用的百度 OCR 凭据。
3. Bocha 配置项虽然存在，但当前代码没有真正调用 Bocha；现有 `BOCHA_ENDPOINT` 的主机名也不是官方示例中的 API 主机。
4. `front/rag_front/src/` 和 `backend/tests/` 仍然缺失，这是项目内容缺口，不是 `.env` 缺少字段。

## 二、配置文件应该放在哪里

后端只读取：

```text
/opt/rag_agent_xdclass/backend/.env
```

原因是 `backend/app/config.py` 将该路径定义为唯一配置入口。启动 Docker Compose 时也必须显式指定同一个文件：

```bash
docker compose --env-file backend/.env -f docker-compose.local.yml up -d
```

根目录 `.env` 当前不是后端配置入口。前端目前也不需要单独的 `.env`，因为 `front/rag_front/vite.config.ts` 已将 `/api/v1` 和 `/health` 代理到 `http://127.0.0.1:8000`。

## 三、`.env` 各类配置检查

### 1. 本机基础服务：已完成，不需要外部网址

| 配置项 | 作用 | 当前状态 |
| --- | --- | --- |
| `POSTGRES_DSN` | 后端 ORM、文档数据、查询日志和 LangGraph checkpointer 的 PostgreSQL 连接 | 已连通 |
| `POSTGRES_HOST` / `POSTGRES_PORT` | Docker Compose 的 PostgreSQL 地址和端口 | `127.0.0.1:5432` |
| `POSTGRES_DB` / `POSTGRES_USER` / `POSTGRES_PASSWORD` | 初始化本地数据库 | 已配置随机凭据 |
| `REDIS_URL` | 后端 Redis 客户端连接 | 已连通 |
| `REDIS_PASSWORD` / `REDIS_DB` | Redis Compose 密码和逻辑库 | 已配置，DB 为 `0` |
| `MILVUS_URI` | 向量库连接地址 | `http://127.0.0.1:19530`，已连通 |
| `MILVUS_HOST` / `MILVUS_PORT` | Milvus 主机和端口 | 已配置 |
| `MILVUS_COLLECTION` | 知识库集合名 | `rag_agent_knowledge` |
| `MILVUS_DIMENSION` | 向量维度 | `1536` |
| `MINIO_ACCESS_KEY` / `MINIO_SECRET_KEY` | Milvus 内部对象存储凭据，仅供 Compose 使用 | 已配置随机凭据 |

Milvus 当前集合列表为空，但集合名已经配置；首次使用真实 Embedding 入库时，LangChain/Milvus 会按应用逻辑创建 schema。不要在 Embedding 模型尚未确定前手工创建不同维度的集合。

本机服务参考：

- [Milvus Standalone Docker Compose 官方文档](https://milvus.io/docs/v2.4.x/install_standalone-docker-compose.md)
- [PostgreSQL 官方 Docker 镜像](https://hub.docker.com/_/postgres)
- [Redis 官方 Docker 镜像](https://hub.docker.com/_/redis)

### 2. 模型与向量化：等待你决定后填写

代码真正读取的字段如下：

```dotenv
DASHSCOPE_API_KEY=<阿里云百炼真实 API Key>
MODEL=qwen-plus
EMBEDDING_MODEL=text-embedding-v1
```

字段说明：

- `DASHSCOPE_API_KEY`：同时供聊天模型和 Embedding 使用。当前值长度异常短，按不可用处理；本次没有把它发送到外部服务。
- `MODEL`：`backend/app/core/llm.py` 读取的对话模型字段。当前 `.env` 的 `LLM_MODEL` 不会覆盖它，建议在确认模型后使用 `MODEL` 这个准确名称。
- `EMBEDDING_MODEL`：`backend/app/core/embeddings.py` 读取的向量模型。更换模型时必须确认输出维度，并同步调整 `MILVUS_DIMENSION`；已有向量还需要重新入库。

获取和确认模型信息：

- [阿里云百炼获取 API Key](https://help.aliyun.com/zh/model-studio/get-api-key/)
- [阿里云百炼模型 API 参考](https://help.aliyun.com/zh/model-studio/model-api-reference/)
- [qwen-plus 官方模型说明](https://help.aliyun.com/zh/model-studio/qwen-plus)

当前模型配置仍按你之前的要求没有修改。只有在你提供有效 Key 并确认模型/Embedding 组合后，才能继续验证聊天、向量化和真实 Milvus 入库。

### 3. OCR：二选一配置方式

当前 `OCR_ENABLED=true`，但凭据不完整。请在下面两种方式中选一种：

#### 方案 A：直接填写 Access Token

```dotenv
OCR_ENABLED=true
OCR_ACCESS_TOKEN=<百度 OCR 有效 access_token>
OCR_CLIENT_ID=
OCR_CLIENT_SECRET=
```

代码会优先使用 `OCR_ACCESS_TOKEN`，不会自动刷新它。百度文档说明 access token 有有效期，因此这种方式适合临时测试。

#### 方案 B：填写百度应用凭据，推荐长期使用

```dotenv
OCR_ENABLED=true
OCR_ACCESS_TOKEN=
OCR_CLIENT_ID=<百度 OCR 应用 API Key>
OCR_CLIENT_SECRET=<百度 OCR 应用 Secret Key>
```

代码会调用 `OCR_TOKEN_URL` 自动获取 token。当前以下接口地址与代码逻辑匹配，通常不需要修改：

```dotenv
OCR_TOKEN_URL=https://aip.baidubce.com/oauth/2.0/token
OCR_TASK_URL=https://aip.baidubce.com/rest/2.0/brain/online/v2/paddle-vl-parser/task
OCR_QUERY_URL=https://aip.baidubce.com/rest/2.0/brain/online/v2/paddle-vl-parser/task/query
```

如果暂时不使用 OCR，应配置为：

```dotenv
OCR_ENABLED=false
```

并清空无效的 OCR token/凭据，避免扫描件或复杂 Word 文档上传时触发失败调用。

官方入口：

- [百度智能云 AI 控制台](https://console.bce.baidu.com/ai/)
- [百度 OCR 产品文档](https://cloud.baidu.com/doc/OCR/index.html)
- [百度 AI 鉴权与 Access Token 文档](https://cloud.baidu.com/doc/AI_REFERENCE/s/Km3zhy5t7)
- [百度 PaddleOCR 文档解析 API](https://cloud.baidu.com/doc/OCR/s/7mh8u7ruk)

### 4. Bocha Web Search：当前为预留项

当前配置项为：

```dotenv
BOCHA_API_KEY=<博查开放平台真实 API Key>
BOCHA_ENDPOINT=https://api.bochaai.com/v1/web-search
```

但复核代码发现，项目目前只在 `Settings` 中声明了 `BOCHA_API_KEY`，没有实际的 Bocha 请求实现。因此：

- 仅填写 `.env` 不能让 Web Search 工作；还需要后续接入调用代码。
- 当前 `.env` 的 `BOCHA_ENDPOINT` 主机是 `api.bocha.cn`，官方示例使用 `api.bochaai.com/v1/web-search`；在功能接入前不要自行消耗或验证现有 Key。

官方入口：[博查 AI 开放平台](https://open.bochaai.com/)。

### 5. 应用、跨域和上传参数：本地可使用默认值

以下字段当前不是阻断项：

```dotenv
APP_NAME=RAG Agent System
APP_ENV=dev
DEBUG=true
ALLOWED_ORIGINS=["http://localhost:5173"]
STORAGE_ROOT=storage
UPLOAD_DIR_NAME=uploads
MAX_UPLOAD_SIZE_MB=20
```

注意：

- `DEBUG` 是配置类真正读取的调试字段；`APP_DEBUG` 当前不会生效。
- `run.py` 将后端地址硬编码为 `0.0.0.0:8000`，所以 `APP_HOST`、`APP_PORT` 当前不会改变实际监听地址；要让它们生效需要修改代码。
- 部署到其他域名时再设置 `ALLOWED_ORIGINS`，可以写 JSON 数组或逗号分隔的 URL。
- 当前 shell 有外部 `DEBUG=release`，它会覆盖 `.env` 的布尔值。启动时使用 `DEBUG=true` 或先取消该外部变量。

## 四、当前 `.env` 推荐整理版

以下是字段结构示例，不包含任何真实密钥；本次没有写回文件：

```dotenv
# 应用
APP_NAME=RAG Agent System
APP_ENV=dev
DEBUG=true
ALLOWED_ORIGINS=["http://localhost:5173"]

# 模型：确认后再填写真实值
DASHSCOPE_API_KEY=<待填写>
MODEL=qwen-plus
EMBEDDING_MODEL=text-embedding-v1

# 本机 PostgreSQL / Redis / Milvus：当前已配置
POSTGRES_DSN=postgresql://rag_agent:<密码>@127.0.0.1:5432/rag_agent
REDIS_URL=redis://:<密码>@127.0.0.1:6379/0
MILVUS_URI=http://127.0.0.1:19530
MILVUS_COLLECTION=rag_agent_knowledge
MILVUS_DIMENSION=1536

# OCR：没有真实凭据时先关闭
OCR_ENABLED=false
# OCR_ENABLED=true 时，填写 OCR_ACCESS_TOKEN，或填写 OCR_CLIENT_ID + OCR_CLIENT_SECRET

# Bocha：当前代码尚未接入，可暂不填写
# BOCHA_API_KEY=
# BOCHA_ENDPOINT=https://api.bochaai.com/v1/web-search
```

## 五、复核过程与结果

| 检查项目 | 结果 |
| --- | --- |
| 读取 `backend/.env` 的键名和空值状态 | 完成，未输出真实密钥 |
| 对照 `backend/app/config.py` 的字段别名 | 完成，发现 `MODEL`/`LLM_MODEL` 命名不一致 |
| 检查模型、Embedding、Milvus、数据库、Redis、OCR 实际引用 | 完成 |
| PostgreSQL `SELECT 1` | 通过 |
| Redis `PING` | 通过 |
| Milvus `list_collections` | 通过，当前为空 |
| Docker Compose 容器健康状态 | 5 个容器 healthy |
| 后端 `pip check` | 通过 |
| 前端 `npm ls --depth=0` | 通过 |
| 前端 `npm run type-check` | 通过 |
| 前端 `src/` 目录 | 缺失 |
| 后端正式测试目录 | 缺失 |

## 六、下一步需要你决定的事项

1. 是否现在启用模型：如果启用，需要提供有效的 `DASHSCOPE_API_KEY`，并确认 `MODEL`、`EMBEDDING_MODEL` 与 `MILVUS_DIMENSION` 的组合。
2. OCR 是否启用：没有百度凭据时建议先将 `OCR_ENABLED=false`；若启用，建议使用 `OCR_CLIENT_ID` + `OCR_CLIENT_SECRET` 让程序自动取 token。
3. 是否需要 Web Search：当前 Bocha 只是预留配置，接入还需要代码实现。
4. 是否恢复缺失的 `front/rag_front/src/` 和 `backend/tests/`；这两项不能靠补 `.env` 解决。

本报告不包含真实密钥，可纳入版本管理；真实凭据仍只应保存在 `backend/.env`，并保持该文件不提交到 Git。

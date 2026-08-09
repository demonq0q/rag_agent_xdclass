# 外部接口、前端构建与运行排查报告

> 项目：`/opt/rag_agent_xdclass`
> 检查日期：2026-08-09
> 结论：Qwen 与基础服务链路已通过；百度 OCR 任务接口权限未通过，因此本次没有启动前后端。

## 一、问题与修复

### 1. Qwen 返回 `400 InvalidParameter: url error`

根因有两点：

- `backend/app/config.py` 的 `extra='ignore'` 忽略了 `.env` 中的 `DASHSCOPE_HTTP_BASE_URL` 和 `DASHSCOPE_COMPATIBLE_BASE_URL`，导致代码没有使用工作空间专属地址。
- `qwen3.7-plus` 不应继续使用原来的 `ChatTongyi` 默认调用路径；`qwen3-vl-embedding` 也不能使用普通 OpenAI 兼容 Embedding 路径。

已完成的修复：

- 聊天模型改为 `ChatOpenAI`，使用 `DASHSCOPE_COMPATIBLE_BASE_URL`。
- 向量模型改为自定义 `DashScopeMultimodalEmbeddings`，调用 DashScope `MultiModalEmbedding` 原生接口，并固定读取 `MILVUS_DIMENSION=2560`。
- 增加 `langchain-openai` 后端依赖。
- 兼容外部运行环境注入的 `DEBUG=release`，按关闭调试处理，避免启动前配置校验失败。

### 2. OCR 任务失败

百度 OCR token 获取成功，但提交 Paddle-VL 文档解析任务返回：

```text
error_code=6
error_msg=No permission to access data
```

用新 token 重试结果相同，因此确认是百度应用没有勾选该接口权限，不是 URL 或文件格式问题。原代码在失败响应没有 `result` 时会抛出 `KeyError`，现已改为输出包含 `error_code`、`error_msg`、`log_id` 的明确异常，并对轮询响应增加同样的校验。

请在百度智能云控制台为当前应用开通“文档解析（PaddleOCR-VL）”接口后再复测：

- [百度 PaddleOCR-VL 文档解析接口](https://cloud.baidu.com/doc/OCR/s/7mh8u7ruk)
- [百度 OCR 错误码说明](https://cloud.baidu.com/doc/OCR/s/dk3h7y5vr)

错误码 6 的官方解释是应用未获得目标文字识别接口权限。当前未擅自修改 `OCR_ENABLED`，也未在 OCR 失败时启动项目。

### 3. 前端源码缺失与构建失败

Git 当前没有 `front/rag_front/src/` 源码，只有 `dist/` 构建产物；同时 Vite 配置引用的 `vite-plugin-vue-devtools` 触发了缺失 Babel 文件错误。

已根据现有后端 API 和保留的构建产物补回可运行源码（原 Git 提交中没有可直接恢复的 `src/`）：

- `src/main.ts`、`src/App.vue`
- `src/api/http.ts`、`src/api/index.ts`
- `src/router/index.ts`
- `src/views/WorkspaceView.vue`

页面包含总览、文档、入库、切片、检索调试和问答工作台。已移除未使用的 Vue DevTools 插件及依赖；本机 `8000` 已被其他服务占用，后端启动入口和 Vite 代理已统一使用 `127.0.0.1:8001`。

## 二、验证结果

| 检查项 | 结果 |
| --- | --- |
| 后端 `pip check` | 通过 |
| Python `compileall` | 通过 |
| Qwen `qwen3.7-plus` 聊天接口 | 通过，返回测试答案 |
| `qwen3-vl-embedding` 向量接口 | 通过，返回 2560 维向量 |
| LangGraph Agent 调用 | 通过 |
| 临时 Milvus 入库/相似度检索 | 通过，测试集合已删除 |
| Bocha 独立 Web Search 请求 | HTTP 200；但项目目前没有 Bocha 调用代码 |
| 百度 OCR token 获取 | HTTP 200 |
| 百度 OCR 文档解析任务 | 未通过，`error_code=6` 权限不足 |
| 前端 `npm run type-check` | 通过 |
| 前端 `npm run build` | 通过 |
| PostgreSQL / Redis / Milvus health | 全部通过 |
| 前后端进程 | 未启动，等待 OCR 权限确认 |

前端构建仍有两类非阻断提示：Element Plus 依赖链中的 Rolldown 注释提示，以及单个 bundle 超过 500KB 的体积提示；均不影响构建产物生成。

## 三、当前环境版本摘要

- Python 3.13.5；FastAPI 0.141.1；LangChain 1.3.14；LangGraph 1.2.10
- `langchain-openai` 1.4.2；OpenAI SDK 2.53.0；DashScope 1.26.6
- `langchain-milvus` 0.4.0；PyMilvus 3.0.1
- Node.js 22.23.1；npm 12.0.2；Vite 8.1.0；Vue 3.5.38；TypeScript 6.0.3

## 四、下一步

1. 在百度控制台给当前应用开通 PaddleOCR-VL 文档解析权限。
2. 重新执行 OCR 临时文档测试；任务创建和 Markdown 下载均成功后，才启动后端与前端。
3. 如果决定暂时不用 OCR，可由你确认后将 `backend/.env` 的 `OCR_ENABLED` 改为 `false`，再重新评估是否启动。

本报告没有记录任何 API Key、Access Token、数据库密码或 Redis 密码。

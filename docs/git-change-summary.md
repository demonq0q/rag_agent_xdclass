# 本次 Git 变更说明

> 记录日期：2026-08-09
> 用途：说明本次提交中各文件的改动、完善点和验证方式。

## 当前待提交改动（2026-08-09）

本次提交只涉及 Git 忽略规则、前端 UI 恢复和聊天 Markdown 展示；后端业务代码、模型配置、数据库配置和密钥未修改。

| 文件 | 改动与完善内容 |
| --- | --- |
| `.gitignore` | 补充旧版前端备份目录、Playwright 报告、测试结果和 trace 压缩包的忽略规则；继续保护环境变量、密钥、依赖、构建产物和运行时数据。 |
| `front/rag_front/package.json` | 增加 `marked` Markdown 解析器和 `dompurify` HTML 清理库。 |
| `front/rag_front/package-lock.json` | 锁定新增前端依赖及其传递依赖，保证安装结果一致。 |
| `front/rag_front/public/favicon.ico` | 恢复旧版前端 favicon。 |
| `front/rag_front/src/App.vue` | 恢复旧版根组件，仅承载路由视图。 |
| `front/rag_front/src/main.ts` | 恢复 Element Plus、Pinia、全局样式和应用初始化。 |
| `front/rag_front/src/router/index.ts` | 恢复工作台嵌套路由、六个业务页面和页面标题。 |
| `front/rag_front/src/layouts/AppShell.vue` | 恢复侧栏、服务状态、顶栏和工作台布局。 |
| `front/rag_front/src/api/http.ts` | 恢复 Axios 请求封装、后端地址读取和统一错误提示。 |
| `front/rag_front/src/api/index.ts` | 删除此前的简化 API 聚合文件，改用按模块拆分的 API。 |
| `front/rag_front/src/api/modules/chat.ts` | 恢复会话列表、历史、清理、同步问答和 SSE 流式问答请求。 |
| `front/rag_front/src/api/modules/chunks.ts` | 恢复 Chunk 查询、编辑和删除请求。 |
| `front/rag_front/src/api/modules/documents.ts` | 恢复文档列表、上传、文本入库、重建索引和删除请求。 |
| `front/rag_front/src/api/modules/retrieval.ts` | 恢复检索调试请求封装。 |
| `front/rag_front/src/api/modules/system.ts` | 恢复后端健康检查请求。 |
| `front/rag_front/src/stores/app.ts` | 恢复后端状态 Pinia store。 |
| `front/rag_front/src/stores/chat.ts` | 恢复会话、流式 token、工具事件、来源片段和停止生成状态。 |
| `front/rag_front/src/stores/documents.ts` | 恢复文档、切分策略、Chunk 和索引重建状态管理。 |
| `front/rag_front/src/types/api.ts` | 恢复前后端健康、文档、Chunk、检索和聊天数据类型。 |
| `front/rag_front/src/utils/format.ts` | 恢复日期、文件大小、分数、文本截断和会话 ID 格式化工具。 |
| `front/rag_front/src/assets/base.css` | 恢复旧版基础色板、字体和页面背景。 |
| `front/rag_front/src/assets/main.css` | 恢复旧版工作台布局、卡片、导航、聊天气泡和响应式样式，并补充 Markdown 内容样式。 |
| `front/rag_front/src/assets/logo.svg` | 恢复旧版 Logo 资源。 |
| `front/rag_front/src/views/DashboardView.vue` | 恢复总览看板、指标、最近文档和最近会话展示。 |
| `front/rag_front/src/views/IngestView.vue` | 恢复文件上传入库和纯文本入库页面。 |
| `front/rag_front/src/views/DocumentsView.vue` | 恢复文档列表、索引重建、删除和快捷操作。 |
| `front/rag_front/src/views/ChunksView.vue` | 恢复 Chunk 筛选、编辑、元数据查看和删除页面。 |
| `front/rag_front/src/views/RetrievalView.vue` | 恢复检索参数、召回分数和来源元数据展示。 |
| `front/rag_front/src/views/ChatView.vue` | 恢复 Agent 对话工作台；新增 Markdown 标题、列表、表格、引用和代码块渲染，并通过 DOMPurify 清理 HTML。 |
| `front/rag_front/src/views/WorkspaceView.vue` | 删除此前的简化单页面工作台，避免与旧版多页面布局并存。 |
| `front/rag_front/src/components/*` | 恢复旧版 Vue 初始模板组件和图标资源，保持源码目录完整。 |
| `front/rag_front/src/shims-vue.d.ts` | 恢复 Vue 单文件组件类型声明。 |
| `front/rag_front/src/vite-env.d.ts` | 恢复 Vite 环境类型声明。 |
| `docs/git-change-summary.md` | 增加本次提交的文件级改动说明、忽略范围和验证记录。 |

本次提交不包含：`backend/.env`、`apiandkey.md`、`backend/.venv/`、`front/rag_front/node_modules/`、`front/rag_front/dist/`、`backend/storage/`、`runtime/`、旧版前端临时隔离副本及任何密钥。

## 文件变更说明

| 文件或目录 | 改动与完善内容 |
| --- | --- |
| `.gitignore` | 补充 Python/Node 缓存、临时文件、本地环境目录、凭据文件和密钥清单的忽略规则；保留源码、锁文件和非敏感文档。 |
| `AGENTS.md` | 更新前端源码目录状态和后端 8001 端口说明。 |
| `README.md` | 将后端启动地址、接口文档地址和前端代理地址统一为 8001。 |
| `backend/app/config.py` | 读取 DashScope 工作空间地址、应用主机/端口；兼容 `DEBUG=release` 等模式值。 |
| `backend/app/core/llm.py` | 使用 OpenAI 兼容协议调用 Qwen 聊天模型，支持工作空间地址、流式和 Agent 工具调用。 |
| `backend/app/core/embeddings.py` | 为 `qwen3-vl-embedding` 增加 DashScope 多模态向量适配器，统一批量向量和查询向量接口。 |
| `backend/app/services/ocr_service.py` | 增加 OCR 任务创建/轮询响应校验、明确错误信息和安全的 token 参数编码。 |
| `backend/requirements.txt` | 增加 `langchain-openai` 依赖。 |
| `backend/run.py` | 改为读取配置启动，避免端口写死并支持环境配置。 |
| `front/rag_front/package.json` | 移除导致构建失败且未使用的 Vue DevTools 插件依赖。 |
| `front/rag_front/package-lock.json` | 按最新依赖清单重新同步锁文件。 |
| `front/rag_front/vite.config.ts` | 移除失效插件，并将 API/健康检查代理指向后端 8001。 |
| `front/rag_front/src/` | 补回 Vue 入口、路由、API 封装和总览/文档/入库/切片/检索/问答工作台。 |
| `docs/environment-config-audit.md` | 保留环境配置核查记录，不包含本次新产生的运行代码。 |
| `docs/interface-build-diagnostic-report.md` | 记录 Qwen URL 错误、OCR 权限错误、前端构建问题和接口验证结论。 |

## 明确排除的本地文件

以下内容未加入提交，并已由忽略规则覆盖：

- `backend/.env`、`apiandkey.md`：包含密钥或敏感配置；
- `docs/environment-check-report.md`：历史报告包含敏感配置；
- `backend/.venv/`、`front/rag_front/node_modules/`：本地依赖环境；
- `front/rag_front/dist/`：前端构建产物；
- `backend/storage/`、`runtime/`、缓存、日志和临时文件：运行时数据。

## 提交前验证

```bash
cd backend && .venv/bin/python -m pip check
cd backend && .venv/bin/python -m compileall -q app
cd front/rag_front && npm run type-check
cd front/rag_front && npm run build
git diff --check
```

OCR 权限仍需在百度控制台开通；因此本次只提交修复和验证记录，不启动服务、不推送远程分支。

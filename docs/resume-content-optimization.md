# 简历内容优化建议：企业知识库 RAG Agent 工作台

> 本文根据当前仓库代码、配置说明和你提供的简历截图整理。项目时间与 GitHub 地址沿用你提供的信息；没有把当前仓库未实现的 Web Search、MCP 或自动化测试写成项目成果。

## 一、专业技能（可直接替换）

- **RAG（检索增强生成）知识库工程**：能够独立完成文档解析、结构化/半结构化/非结构化切分、Embedding（文本向量化）、Milvus 向量索引、BM25 词法检索与向量检索并行召回，并使用 RRF（倒数排名融合）合并结果；支持 PostgreSQL 关键词检索兜底和来源溯源。
- **AI Agent 应用开发**：基于 FastAPI、LangChain、LangGraph 构建可调用知识库工具的 Agent，支持同步问答、SSE（服务器推送事件）流式输出、工具调用事件、会话历史、PostgreSQL Checkpointer 持久化和异常降级。
- **文档理解与 OCR（光学字符识别）**：支持 TXT、Markdown、PDF、DOCX 等文档入库；能够根据扫描件、低文本密度、图片和表格等特征触发百度 PaddleOCR-VL 解析，并将结果统一转换为 Markdown。
- **后端与数据基础设施**：使用 Python、FastAPI、Pydantic、SQLAlchemy 设计 REST API 与服务层；结合 PostgreSQL 管理文档、Chunk、元数据和查询日志，Milvus 管理向量索引，Redis 提供缓存/运行依赖接入，并实现统一健康检查和请求耗时观测。
- **前端工程化**：使用 Vue 3、TypeScript、Vite、Pinia、Vue Router、Element Plus 和 Axios 搭建知识库工作台，完成文档上传、纯文本入库、Chunk 查看与编辑、检索调试、Agent 对话、来源展示和 Markdown 安全渲染。
- **工程化交付与运维**：能够使用 Docker Compose、Dockerfile、Nginx 和 Caddy 完成前后端部署、反向代理、HTTPS、环境变量管理、服务探活、日志排查和 Git 版本控制。

### 个人技能中的 AI 辅助研发表述

如果你确实有持续使用 Codex、Claude Code、MCP（模型上下文协议）或 Skills 的实践，可以单独写为：

> **AI 辅助研发与工具编排**：能够使用 Codex/Claude Code 辅助代码检索、问题排查、测试验证和文档沉淀，理解 MCP 工具调用与 Skills 工作流的适用边界，并能对 AI 生成结果进行代码审查和工程化落地。

这项能力属于个人研发方法，不建议放进本项目的“技术栈”一行，除非项目仓库中确实存在对应的 MCP Server、工具注册或 Skills 配置。

## 二、项目经历（可直接替换）

### 企业知识库 RAG Agent 工作台｜独立开发｜2026/04–2026/05

<https://github.com/demonq0q/rag_agent_xdclass>

- 面向企业制度、产品手册和业务文档问答场景，独立完成从文档上传、解析、切分、向量化、检索到 Agent 问答的全链路 RAG 平台。
- 支持 TXT、Markdown、PDF、DOCX 文档入库；针对扫描件、图片型 PDF、低文本密度文档和复杂表格接入百度 PaddleOCR-VL，并把 OCR 结果纳入统一的 Markdown 解析链路。
- 采用 PostgreSQL 保存文档、Chunk、元数据和查询日志，Milvus 保存向量索引；实现 BM25 与向量检索并行召回，通过 RRF 融合排序，并在向量检索不可用或无结果时降级到 PostgreSQL 模糊检索。
- 基于 LangChain/LangGraph 实现带知识库搜索工具的 Agent，支持 SSE 流式回答、工具调用与结果事件、会话历史、来源 Chunk 返回和 PostgreSQL Checkpointer 持久化。
- 使用 Vue 3 + TypeScript + Element Plus 搭建工作台，提供文档管理、Chunk 元数据编辑、检索分数与召回路径调试、对话 Markdown 渲染和来源溯源展示。
- 使用 Docker Compose 封装 PostgreSQL、Redis、Milvus、FastAPI 和 Nginx 前端服务，并通过 Caddy 完成 `rax.986889.xyz` 的 HTTPS 反向代理与健康检查。

## 三、建议补充的真实数据

简历中如果有实际记录，可以在项目末尾补充 1–2 个数字：已入库文档数、Chunk 数、单次检索平均耗时、流式回答首 token 延迟、OCR 成功率或前端构建验证结果。没有真实统计时不要估算，当前版本保持事实描述。

## 四、不要过度承诺的内容

- **Web Search**：仓库目前只有 Bocha 配置预留，没有实际搜索调用链，不建议写成“已实现 Web Search”。
- **Redis**：当前主要完成客户端接入和健康检查，不建议写成“使用 Redis 持久化会话”；会话持久化的主要实现是 PostgreSQL Checkpointer。
- **测试与性能**：当前没有完整的后端测试套件、覆盖率指标或压测数据，不建议写“高并发”“测试覆盖率达到某比例”等结论。

## 五、代码依据

- RAG 解析、切分、入库与检索：`backend/app/rag/loader.py`、`ingest.py`、`retriever.py`、`bm25_index.py`
- Agent、工具、记忆与流式服务：`backend/app/agent/`、`backend/app/services/chat_service.py`
- OCR：`backend/app/services/ocr_service.py`
- API：`backend/app/api/v1/`
- 前端工作台：`front/rag_front/src/views/`、`stores/`、`api/`
- Docker 与部署：`docker-compose.yml`、`backend/Dockerfile`、`front/rag_front/Dockerfile`、`scripts/docker-deploy.sh`

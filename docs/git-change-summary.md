# 本次 Git 变更说明

> 记录日期：2026-08-09
> 用途：说明本次提交中各文件的改动、完善点和验证方式。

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

# 仓库指南（Repository Guidelines）

## 项目结构与模块组织

后端位于 `backend/`。应用代码在 `backend/app` 下，按职责划分为：`api/v1`（FastAPI 路由）、`agent`（LangGraph 工作流与工具）、`core`（数据库、缓存、向量库和大模型客户端）、`models`、`schemas`、`services`、`rag` 与 `utils`。`backend/run.py` 是本地启动入口，`backend/storage/` 用于保存运行时上传文件。前端目录为 `front/rag_front`；当前检出内容包含 Vite 配置和依赖锁文件，但只有生成后的 `dist/` 资源，没有可见的 `src/` 目录。不要直接手工修改 `dist/` 文件。

## 构建、测试与开发命令

```bash
cd backend && pip install -r requirements.txt && python run.py
cd front/rag_front && npm install && npm run dev
cd front/rag_front && npm run type-check
cd front/rag_front && npm run build
```

后端默认运行在 `http://127.0.0.1:8000`，可检查 `/health` 和 `/api/v1/docs`。前端开发服务器使用 Vite，并将 `/api/v1` 代理到后端。`npm run build` 会先执行类型检查，再生成生产构建包。

## 编码风格与命名约定

Python 使用四个空格缩进和类型标注；函数、变量、模块使用 `snake_case`，类和 Pydantic 模型使用 `PascalCase`。遵循现有的导入分组和单引号风格。Vue/TypeScript 使用两个空格缩进；组件文件使用 `PascalCase`，函数和变量使用 `camelCase`，优先使用已配置的 `@/` 路径别名。仓库未配置统一格式化工具或代码检查工具，请保持与相邻代码一致，并运行前端类型检查。

## 测试规范

当前检出内容没有正式测试套件或覆盖率要求。新增后端测试放在 `backend/tests`，文件命名为 `test_*.py`，测试函数命名为 `test_*`，使用以下命令运行：

```bash
cd backend && python -m pytest
```

前端测试框架尚未配置；在此之前，使用 `npm run type-check` 和 `npm run build` 作为前端验证门槛。

## 配置与安全

真实凭据和服务地址放在 `backend/.env`，不要提交 DashScope、PostgreSQL、Redis、Milvus 或 OCR 服务的 API 密钥。新增环境变量时同步补充说明，并尽量提供安全默认值。上传文件和生成的存储数据属于运行时状态，不应混入业务代码提交。

## 提交与拉取请求

当前目录没有 Git 历史，因此无法核实既有提交规范。提交主题应简短并使用祈使句，例如 `Add chunk metadata validation`。拉取请求应说明行为变化、列出验证命令、标注配置或迁移需求；涉及界面时附上截图。不要提交生成包或无关的 IDE 文件。

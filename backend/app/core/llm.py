from __future__ import annotations

from langchain_openai import ChatOpenAI
from langchain_core.language_models import BaseChatModel

from app.config import get_settings


def get_llm(*, streaming: bool = False, temperature: float = 0.1) -> BaseChatModel:
    """返回项目统一使用的聊天模型实例。

    百炼工作空间专属地址提供 OpenAI 兼容协议。使用 `ChatOpenAI` 可以同时
    支持 qwen3.7-plus 的流式输出、工具调用和 LangGraph Agent 绑定。
    """

    settings = get_settings()
    return ChatOpenAI(
        model=settings.model,
        api_key=settings.dashscope_api_key,
        base_url=(
            settings.dashscope_compatible_base_url
            or 'https://dashscope.aliyuncs.com/compatible-mode/v1'
        ),
        streaming=streaming,
        temperature=temperature,
    )

from __future__ import annotations

from functools import lru_cache
from typing import Any

from langchain_core.embeddings import Embeddings
from dashscope import MultiModalEmbedding

from app.config import get_settings


class DashScopeMultimodalEmbeddings(Embeddings):
    """通过 DashScope 多模态向量接口生成文本向量。

    `qwen3-vl-embedding` 不是普通 TextEmbedding 模型，必须调用
    `MultiModalEmbedding`。这里保留 LangChain 的 Embeddings 接口，
    让 Milvus 文档入库和查询流程无需感知底层协议差异。
    """

    def __init__(
        self,
        *,
        model: str,
        api_key: str,
        base_url: str,
        dimension: int | None = None,
        batch_size: int = 16,
    ) -> None:
        self.model = model
        self.api_key = api_key
        self.base_url = base_url
        self.dimension = dimension
        self.batch_size = batch_size

    def _embed_batch(self, texts: list[str]) -> list[list[float]]:
        if not texts:
            return []

        response = MultiModalEmbedding.call(
            model=self.model,
            input=[{'text': text} for text in texts],
            api_key=self.api_key,
            base_address=self.base_url,
            dimension=self.dimension,
        )
        if response.status_code != 200:
            raise RuntimeError(
                'DashScope multimodal embedding failed: '
                f'status_code={response.status_code} '
                f'code={response.code} message={response.message}'
            )

        output: Any = response.output or {}
        embeddings = output.get('embeddings') if hasattr(output, 'get') else None
        if not embeddings or len(embeddings) != len(texts):
            raise RuntimeError(
                'DashScope multimodal embedding returned an invalid result: '
                f'expected={len(texts)} actual={len(embeddings or [])}'
            )
        return [list(item['embedding']) for item in embeddings]

    def embed_documents(self, texts: list[str]) -> list[list[float]]:
        vectors: list[list[float]] = []
        for start in range(0, len(texts), self.batch_size):
            vectors.extend(self._embed_batch(texts[start : start + self.batch_size]))
        return vectors

    def embed_query(self, text: str) -> list[float]:
        return self._embed_batch([text])[0]


@lru_cache(maxsize=1)
def get_embeddings() -> Embeddings:
    """返回 Embedding 模型单例。

    Embedding 实例通常会在如下场景频繁复用：
    - 文档入库时批量向量化；
    - 查询时把用户问题编码成向量；
    - 可能的重建索引任务。

    因此这里使用单例缓存，避免重复初始化客户端。
    """

    settings = get_settings()
    return DashScopeMultimodalEmbeddings(
        model=settings.embedding_model,
        api_key=settings.dashscope_api_key,
        base_url=(
            settings.dashscope_http_base_url
            or 'https://dashscope.aliyuncs.com/api/v1'
        ),
        dimension=settings.milvus_dimension,
    )

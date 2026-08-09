import { apiClient, healthClient } from './http'

export interface HealthResponse {
  ok: boolean
  services: Record<string, { ok: boolean; error?: string | null }>
}

export interface DocumentItem {
  id: string
  knowledge_base: string
  filename: string
  file_type: string
  source_path: string | null
  file_size: number | null
  status: string
  chunk_count: number
  summary: string | null
  created_at: string
  updated_at: string
}

export interface SplitterOption {
  name: string
  description: string
}

export interface ChunkItem {
  id: string
  document_id: string
  chunk_index: number
  content: string
  metadata_json: Record<string, unknown>
  token_count: number
  page_number: number | null
  start_offset: number | null
  end_offset: number | null
  vector_id: string | null
  enabled: boolean
  created_at: string
  updated_at: string
}

export interface RetrievalHit {
  chunk_id: string | null
  document_id: string | null
  filename: string | null
  file_type: string | null
  chunk_index: number | null
  content: string
  score: number
  vector_score: number | null
  bm25_score: number | null
  fused_score: number | null
  retrieval_source: string | null
}

export interface ChatSource extends RetrievalHit {
  ref_id: number
}

export interface ChatResponse {
  session_id: string
  answer: string
  route: string
  latency_ms: number
  source_chunks: ChatSource[]
  created_at: string
}

export async function getHealth(): Promise<HealthResponse> {
  const { data } = await healthClient.get<HealthResponse>('/health')
  return data
}

export async function listDocuments(): Promise<DocumentItem[]> {
  const { data } = await apiClient.get<DocumentItem[]>('/documents')
  return data
}

export async function listSplitters(): Promise<SplitterOption[]> {
  const { data } = await apiClient.get<SplitterOption[]>('/documents/splitters/options')
  return data
}

export async function ingestText(payload: {
  filename: string
  content: string
  knowledge_base: string
  preferred_splitter?: string | null
}): Promise<DocumentItem> {
  const { data } = await apiClient.post<{ document: DocumentItem }>('/documents/ingest-text', payload)
  return data.document
}

export async function uploadDocument(
  file: File,
  knowledgeBase: string,
  preferredSplitter?: string,
): Promise<DocumentItem> {
  const formData = new FormData()
  formData.append('file', file)
  formData.append('knowledge_base', knowledgeBase)
  if (preferredSplitter) {
    formData.append('preferred_splitter', preferredSplitter)
  }
  const { data } = await apiClient.post<{ document: DocumentItem }>('/documents/upload', formData)
  return data.document
}

export async function listChunks(documentId?: string): Promise<ChunkItem[]> {
  const { data } = await apiClient.get<ChunkItem[]>('/chunks', {
    params: { document_id: documentId || undefined, limit: 500 },
  })
  return data
}

export async function searchRetrieval(query: string, topK = 5): Promise<RetrievalHit[]> {
  const { data } = await apiClient.post<{ items: RetrievalHit[] }>('/retrieval/search', {
    query,
    top_k: topK,
  })
  return data.items
}

export async function sendChat(payload: {
  session_id: string
  message: string
  top_k: number
}): Promise<ChatResponse> {
  const { data } = await apiClient.post<ChatResponse>('/chat', payload)
  return data
}

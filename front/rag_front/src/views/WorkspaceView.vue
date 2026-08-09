<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import {
  type ChatResponse,
  type ChunkItem,
  type DocumentItem,
  type RetrievalHit,
} from '@/api'
import {
  ingestText,
  listChunks,
  listDocuments,
  listSplitters,
  searchRetrieval,
  sendChat,
  uploadDocument,
  type SplitterOption,
} from '@/api'
import { getErrorMessage } from '@/api/http'

const route = useRoute()
const documents = ref<DocumentItem[]>([])
const splitters = ref<SplitterOption[]>([])
const chunks = ref<ChunkItem[]>([])
const retrievalHits = ref<RetrievalHit[]>([])
const chatResult = ref<ChatResponse | null>(null)
const busy = ref(false)
const message = ref('')
const errorMessage = ref('')

const textFilename = ref('sample.md')
const textContent = ref('')
const knowledgeBase = ref('default')
const preferredSplitter = ref('')
const selectedFile = ref<File | null>(null)
const selectedDocumentId = ref('')
const retrievalQuery = ref('')
const chatMessage = ref('')
const sessionId = ref(`web-${Date.now()}`)

const currentPage = computed(() => String(route.name || 'dashboard'))
const selectedDocument = computed(() => documents.value.find((item) => item.id === selectedDocumentId.value))

function clearFeedback(): void {
  message.value = ''
  errorMessage.value = ''
}

function showError(error: unknown, fallback: string): void {
  errorMessage.value = getErrorMessage(error, fallback)
}

async function loadDocuments(): Promise<void> {
  documents.value = await listDocuments()
  if (!selectedDocumentId.value && documents.value[0]) {
    selectedDocumentId.value = documents.value[0].id
  }
}

async function loadPageData(): Promise<void> {
  clearFeedback()
  if (currentPage.value === 'dashboard' || currentPage.value === 'documents' || currentPage.value === 'chunks') {
    try {
      await loadDocuments()
    } catch (error) {
      showError(error, '加载文档列表失败')
    }
  }
  if ((currentPage.value === 'ingest' || currentPage.value === 'dashboard') && splitters.value.length === 0) {
    try {
      splitters.value = await listSplitters()
    } catch (error) {
      showError(error, '加载切分策略失败')
    }
  }
  if (currentPage.value === 'chunks' && selectedDocumentId.value) {
    await loadChunks()
  }
}

async function loadChunks(): Promise<void> {
  if (!selectedDocumentId.value) {
    chunks.value = []
    return
  }
  busy.value = true
  try {
    chunks.value = await listChunks(selectedDocumentId.value)
  } catch (error) {
    showError(error, '加载切片失败')
  } finally {
    busy.value = false
  }
}

function handleFileChange(event: Event): void {
  const target = event.target as HTMLInputElement
  selectedFile.value = target.files?.[0] || null
}

async function createTextDocument(): Promise<void> {
  clearFeedback()
  if (!textFilename.value.trim() || !textContent.value.trim()) {
    errorMessage.value = '请填写文件名和正文内容'
    return
  }
  busy.value = true
  try {
    await ingestText({
      filename: textFilename.value.trim(),
      content: textContent.value,
      knowledge_base: knowledgeBase.value.trim() || 'default',
      preferred_splitter: preferredSplitter.value || null,
    })
    message.value = '文本已入库'
    textContent.value = ''
    await loadDocuments()
  } catch (error) {
    showError(error, '文本入库失败')
  } finally {
    busy.value = false
  }
}

async function createUploadDocument(): Promise<void> {
  clearFeedback()
  if (!selectedFile.value) {
    errorMessage.value = '请先选择 txt、md、pdf、doc 或 docx 文件'
    return
  }
  busy.value = true
  try {
    await uploadDocument(selectedFile.value, knowledgeBase.value.trim() || 'default', preferredSplitter.value || undefined)
    message.value = '文件已上传并入库'
    selectedFile.value = null
    await loadDocuments()
  } catch (error) {
    showError(error, '文件上传失败')
  } finally {
    busy.value = false
  }
}

async function runRetrieval(): Promise<void> {
  clearFeedback()
  if (!retrievalQuery.value.trim()) {
    errorMessage.value = '请输入检索问题'
    return
  }
  busy.value = true
  try {
    retrievalHits.value = await searchRetrieval(retrievalQuery.value.trim())
  } catch (error) {
    showError(error, '检索失败')
  } finally {
    busy.value = false
  }
}

async function runChat(): Promise<void> {
  clearFeedback()
  if (!chatMessage.value.trim()) {
    errorMessage.value = '请输入问题'
    return
  }
  busy.value = true
  try {
    chatResult.value = await sendChat({
      session_id: sessionId.value,
      message: chatMessage.value.trim(),
      top_k: 5,
    })
    chatMessage.value = ''
  } catch (error) {
    showError(error, '对话失败')
  } finally {
    busy.value = false
  }
}

watch(() => route.name, () => {
  void loadPageData()
})

watch(selectedDocumentId, () => {
  if (currentPage.value === 'chunks') {
    void loadChunks()
  }
})

onMounted(() => {
  void loadPageData()
})
</script>

<template>
  <div class="workspace">
    <div v-if="message" class="feedback success">{{ message }}</div>
    <div v-if="errorMessage" class="feedback error">{{ errorMessage }}</div>

    <template v-if="currentPage === 'dashboard'">
      <div class="intro">
        <div>
          <p class="eyebrow">KNOWLEDGE OPERATIONS</p>
          <h2>把文档变成可检索、可追溯的答案。</h2>
          <p class="muted">当前工作台连接后端 RAG（检索增强生成）服务，可直接完成文档入库、切片检查、检索调试和问答验证。</p>
        </div>
        <el-button type="primary" @click="$router.push('/ingest')">开始入库</el-button>
      </div>
      <div class="stats-grid">
        <el-card shadow="never"><span class="stat-label">文档数量</span><strong>{{ documents.length }}</strong></el-card>
        <el-card shadow="never"><span class="stat-label">切片数量</span><strong>{{ documents.reduce((sum, item) => sum + item.chunk_count, 0) }}</strong></el-card>
        <el-card shadow="never"><span class="stat-label">当前模型</span><strong>Qwen</strong><small>由后端环境配置</small></el-card>
      </div>
      <el-card shadow="never" class="panel">
        <template #header><div class="panel-title">最近文档</div></template>
        <el-empty v-if="documents.length === 0" description="暂无文档，请先入库" />
        <el-table v-else :data="documents.slice(0, 5)" stripe>
          <el-table-column prop="filename" label="文件名" min-width="220" />
          <el-table-column prop="file_type" label="类型" width="100" />
          <el-table-column prop="chunk_count" label="切片" width="100" />
          <el-table-column prop="status" label="状态" width="120" />
        </el-table>
      </el-card>
    </template>

    <template v-else-if="currentPage === 'documents'">
      <el-card shadow="never" class="panel">
        <template #header><div class="panel-title">文档列表</div></template>
        <el-table :data="documents" stripe v-loading="busy">
          <el-table-column prop="filename" label="文件名" min-width="240" />
          <el-table-column prop="knowledge_base" label="知识库" width="130" />
          <el-table-column prop="file_type" label="类型" width="100" />
          <el-table-column prop="chunk_count" label="切片数" width="100" />
          <el-table-column prop="status" label="状态" width="120" />
        </el-table>
      </el-card>
    </template>

    <template v-else-if="currentPage === 'ingest'">
      <div class="form-grid">
        <el-card shadow="never" class="panel">
          <template #header><div class="panel-title">纯文本入库</div></template>
          <el-form label-position="top" @submit.prevent="createTextDocument">
            <el-form-item label="文件名"><el-input v-model="textFilename" /></el-form-item>
            <el-form-item label="知识库"><el-input v-model="knowledgeBase" /></el-form-item>
            <el-form-item label="切分策略">
              <el-select v-model="preferredSplitter" clearable placeholder="自动选择">
                <el-option v-for="item in splitters" :key="item.name" :label="item.name" :value="item.name" />
              </el-select>
            </el-form-item>
            <el-form-item label="正文"><el-input v-model="textContent" type="textarea" :rows="11" placeholder="输入要检索的文档内容" /></el-form-item>
            <el-button type="primary" :loading="busy" @click="createTextDocument">提交入库</el-button>
          </el-form>
        </el-card>
        <el-card shadow="never" class="panel">
          <template #header><div class="panel-title">文件上传</div></template>
          <p class="muted">支持 txt、md、pdf、doc、docx。PDF/Word 会按配置判断是否调用 OCR。</p>
          <input class="file-input" type="file" accept=".txt,.md,.pdf,.doc,.docx" @change="handleFileChange">
          <p class="file-name">{{ selectedFile?.name || '尚未选择文件' }}</p>
          <el-button type="primary" :loading="busy" @click="createUploadDocument">上传并入库</el-button>
        </el-card>
      </div>
    </template>

    <template v-else-if="currentPage === 'chunks'">
      <el-card shadow="never" class="panel">
        <template #header>
          <div class="panel-toolbar">
            <div class="panel-title">切片浏览</div>
            <el-select v-model="selectedDocumentId" placeholder="选择文档" style="width: 280px">
              <el-option v-for="item in documents" :key="item.id" :label="item.filename" :value="item.id" />
            </el-select>
          </div>
        </template>
        <p v-if="selectedDocument" class="muted">{{ selectedDocument.filename }} · 共 {{ chunks.length }} 个切片</p>
        <el-empty v-if="chunks.length === 0" description="暂无切片" />
        <el-table v-else :data="chunks" stripe>
          <el-table-column prop="chunk_index" label="#" width="70" />
          <el-table-column prop="content" label="内容" min-width="420" show-overflow-tooltip />
          <el-table-column prop="token_count" label="Token" width="100" />
          <el-table-column prop="enabled" label="启用" width="90" />
        </el-table>
      </el-card>
    </template>

    <template v-else-if="currentPage === 'retrieval'">
      <el-card shadow="never" class="panel">
        <template #header><div class="panel-title">检索调试</div></template>
        <div class="query-row">
          <el-input v-model="retrievalQuery" placeholder="例如：项目的数据库配置是什么？" @keyup.enter="runRetrieval" />
          <el-button type="primary" :loading="busy" @click="runRetrieval">检索</el-button>
        </div>
        <el-empty v-if="retrievalHits.length === 0" description="输入问题开始检索" />
        <div v-for="(item, index) in retrievalHits" :key="item.chunk_id || index" class="result-item">
          <div class="result-meta">{{ index + 1 }} · {{ item.filename || '未知文档' }} · score {{ item.score.toFixed(4) }}</div>
          <p>{{ item.content }}</p>
        </div>
      </el-card>
    </template>

    <template v-else-if="currentPage === 'chat'">
      <el-card shadow="never" class="panel chat-panel">
        <template #header><div class="panel-title">智能问答</div></template>
        <div v-if="chatResult" class="answer-box">
          <div class="result-meta">{{ chatResult.route }} · {{ chatResult.latency_ms }} ms</div>
          <p>{{ chatResult.answer }}</p>
          <div v-if="chatResult.source_chunks.length" class="source-list">
            <span v-for="source in chatResult.source_chunks" :key="source.ref_id">[{{ source.ref_id }}] {{ source.filename || '来源文档' }}</span>
          </div>
        </div>
        <el-empty v-else description="还没有问答记录" />
        <div class="query-row chat-input">
          <el-input v-model="chatMessage" type="textarea" :rows="3" placeholder="输入问题，回车不会自动发送" />
          <el-button type="primary" :loading="busy" @click="runChat">发送</el-button>
        </div>
      </el-card>
    </template>
  </div>
</template>

<style scoped>
.workspace {
  max-width: 1180px;
  margin: 0 auto;
}

.intro,
.panel-toolbar,
.query-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
}

.intro {
  padding: 28px 30px;
  color: #fff;
  background: linear-gradient(135deg, #1d3f67, #286b74);
  border-radius: 16px;
}

.intro h2 {
  max-width: 650px;
  margin: 7px 0 8px;
  font-size: clamp(24px, 4vw, 38px);
  line-height: 1.2;
}

.intro .muted {
  max-width: 720px;
  color: #d5e8eb;
}

.eyebrow,
.stat-label,
.result-meta {
  color: #7c8da6;
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 0.06em;
}

.intro .eyebrow {
  color: #a9eadd;
}

.muted {
  color: #71809a;
  line-height: 1.7;
}

.stats-grid,
.form-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 16px;
  margin-top: 18px;
}

.stats-grid :deep(.el-card__body) {
  min-height: 105px;
}

.stats-grid strong,
.stats-grid small,
.stat-label {
  display: block;
}

.stats-grid strong {
  margin-top: 13px;
  color: #17345a;
  font-size: 29px;
}

.stats-grid small {
  margin-top: 5px;
  color: #8b9ab0;
}

.panel {
  margin-top: 18px;
  border: 1px solid #e5ebf4;
  border-radius: 14px;
}

.panel-title {
  color: #1d3557;
  font-weight: 700;
}

.form-grid {
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-items: start;
}

.form-grid .panel {
  margin-top: 0;
}

.file-input {
  display: block;
  width: 100%;
  padding: 16px;
  color: #61728b;
  background: #f8fafc;
  border: 1px dashed #b8c6d8;
  border-radius: 10px;
}

.file-name {
  min-height: 24px;
  margin: 17px 0;
  color: #2d4464;
}

.query-row {
  align-items: flex-start;
}

.query-row .el-input {
  flex: 1;
}

.result-item,
.answer-box {
  margin-top: 16px;
  padding: 16px;
  background: #f7f9fc;
  border-radius: 10px;
}

.result-item p,
.answer-box p {
  margin: 8px 0 0;
  color: #344863;
  line-height: 1.7;
  white-space: pre-wrap;
}

.source-list {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 12px;
}

.source-list span {
  padding: 4px 8px;
  color: #376375;
  font-size: 12px;
  background: #dff5ef;
  border-radius: 6px;
}

.chat-input {
  margin-top: 22px;
}

.feedback {
  margin-bottom: 16px;
  padding: 11px 14px;
  border-radius: 8px;
}

.feedback.success {
  color: #176346;
  background: #e8f8f0;
}

.feedback.error {
  color: #9c3f3f;
  background: #fff0f0;
}

@media (max-width: 820px) {
  .stats-grid,
  .form-grid {
    grid-template-columns: 1fr;
  }

  .intro,
  .query-row {
    align-items: stretch;
    flex-direction: column;
  }
}
</style>

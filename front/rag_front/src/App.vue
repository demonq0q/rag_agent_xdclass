<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { RouterLink, RouterView, useRoute } from 'vue-router'
import { getHealth, type HealthResponse } from '@/api'
import { getErrorMessage } from '@/api/http'

const route = useRoute()
const health = ref<HealthResponse | null>(null)
const healthError = ref('')
const healthLoading = ref(false)

const navigation = [
  { path: '/dashboard', label: '总览' },
  { path: '/documents', label: '文档' },
  { path: '/ingest', label: '文档入库' },
  { path: '/chunks', label: '切片' },
  { path: '/retrieval', label: '检索调试' },
  { path: '/chat', label: '智能问答' },
]

async function refreshHealth(): Promise<void> {
  healthLoading.value = true
  healthError.value = ''
  try {
    health.value = await getHealth()
  } catch (error) {
    health.value = null
    healthError.value = getErrorMessage(error, '无法连接后端服务')
  } finally {
    healthLoading.value = false
  }
}

onMounted(refreshHealth)
</script>

<template>
  <el-container class="app-shell">
    <el-aside width="232px" class="sidebar">
      <div class="brand">
        <div class="brand-mark">R</div>
        <div>
          <strong>RAG Agent</strong>
          <span>知识库工作台</span>
        </div>
      </div>

      <nav class="navigation" aria-label="主导航">
        <RouterLink
          v-for="item in navigation"
          :key="item.path"
          :to="item.path"
          class="navigation-link"
          :class="{ active: route.path === item.path }"
        >
          {{ item.label }}
        </RouterLink>
      </nav>

      <div class="sidebar-footnote">
        <span class="status-dot" :class="{ online: health?.ok }"></span>
        <span>{{ healthLoading ? '检查服务中' : health?.ok ? '后端服务正常' : '后端服务未连接' }}</span>
      </div>
    </el-aside>

    <el-container>
      <el-header class="topbar">
        <div>
          <span class="eyebrow">LOCAL WORKSPACE</span>
          <h1>{{ navigation.find((item) => item.path === route.path)?.label || '工作台' }}</h1>
        </div>
        <el-button :loading="healthLoading" plain @click="refreshHealth">刷新服务状态</el-button>
      </el-header>

      <el-main class="content">
        <el-alert
          v-if="healthError"
          :title="healthError"
          type="warning"
          show-icon
          :closable="false"
          class="health-alert"
        />
        <RouterView />
      </el-main>
    </el-container>
  </el-container>
</template>

<style>
:root {
  font-family: Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
  color: #1f2937;
  background: #f4f7fb;
  font-synthesis: none;
  text-rendering: optimizeLegibility;
}

* {
  box-sizing: border-box;
}

body {
  margin: 0;
  min-width: 320px;
  min-height: 100vh;
}

button,
input,
textarea,
select {
  font: inherit;
}

.app-shell {
  min-height: 100vh;
}

.sidebar {
  display: flex;
  flex-direction: column;
  padding: 26px 16px 18px;
  color: #dbeafe;
  background: #12233f;
}

.brand {
  display: flex;
  gap: 12px;
  align-items: center;
  padding: 0 10px 28px;
}

.brand-mark {
  display: grid;
  width: 36px;
  height: 36px;
  place-items: center;
  color: #10213d;
  font-weight: 800;
  background: #79e2cf;
  border-radius: 12px;
}

.brand strong,
.brand span {
  display: block;
}

.brand strong {
  color: #fff;
  font-size: 15px;
}

.brand span {
  margin-top: 3px;
  color: #9db0cd;
  font-size: 12px;
}

.navigation {
  display: grid;
  gap: 6px;
}

.navigation-link {
  padding: 11px 12px;
  color: #aebed6;
  text-decoration: none;
  border-radius: 9px;
  transition: 0.2s ease;
}

.navigation-link:hover,
.navigation-link.active {
  color: #fff;
  background: #213b61;
}

.navigation-link.active {
  box-shadow: inset 3px 0 #79e2cf;
}

.sidebar-footnote {
  display: flex;
  gap: 8px;
  align-items: center;
  margin-top: auto;
  padding: 14px 10px 0;
  color: #94a8c7;
  font-size: 12px;
}

.status-dot {
  width: 8px;
  height: 8px;
  background: #f59e0b;
  border-radius: 50%;
}

.status-dot.online {
  background: #4ade80;
}

.topbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: auto;
  min-height: 92px;
  padding: 24px 34px;
  background: #fff;
  border-bottom: 1px solid #e7edf5;
}

.eyebrow {
  color: #8a9ab2;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.14em;
}

.topbar h1 {
  margin: 5px 0 0;
  color: #152947;
  font-size: 24px;
}

.content {
  padding: 28px 34px 40px;
}

.health-alert {
  max-width: 960px;
  margin: 0 auto 18px;
}

@media (max-width: 760px) {
  .sidebar {
    width: 176px !important;
  }

  .topbar,
  .content {
    padding-right: 18px;
    padding-left: 18px;
  }
}
</style>

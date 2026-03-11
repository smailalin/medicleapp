<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>文章管理</h2>
      <p>统一管理所有用户发布的文章，并控制文章在用户端的显示与隐藏。</p>
    </el-card>

    <el-alert
      v-if="!visibilitySupported"
      title="未检测到 articles.is_visible 字段，列表可浏览，但显示/隐藏开关需要你先执行我提供的 SQL。"
      type="warning"
      :closable="false"
    />

    <el-row :gutter="16" v-loading="summaryLoading">
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">文章总数</div>
          <div class="metric-value">{{ summary.totalCount.toLocaleString() }}</div>
          <div class="metric-desc">当前系统内的全部文章</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">显示中</div>
          <div class="metric-value success">{{ summary.visibleCount.toLocaleString() }}</div>
          <div class="metric-desc">用户端可见</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">已隐藏</div>
          <div class="metric-value warning">{{ summary.hiddenCount.toLocaleString() }}</div>
          <div class="metric-desc">用户端不可见</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">今日新增</div>
          <div class="metric-value">{{ summary.todayCount.toLocaleString() }}</div>
          <div class="metric-desc">按创建时间统计</div>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="table-card">
      <template #header>
        <div class="panel-header">
          <div class="panel-title">文章列表</div>
          <div class="panel-actions">
            <el-input
              v-model="query.keyword"
              placeholder="搜索标题 / 关键词 / 内容"
              clearable
              style="width: 240px"
              @keyup.enter="handleSearch"
            />
            <el-input
              v-model="query.author"
              placeholder="搜索作者"
              clearable
              style="width: 180px"
              @keyup.enter="handleSearch"
            />
            <el-select v-model="query.isVisible" placeholder="显示状态" clearable style="width: 140px">
              <el-option
                v-for="item in visibilityOptions"
                :key="String(item.value)"
                :label="item.label"
                :value="item.value"
              />
            </el-select>
            <el-button type="primary" @click="handleSearch">查询</el-button>
            <el-button @click="handleReset">重置</el-button>
          </div>
        </div>
      </template>

      <el-table :data="rows" stripe v-loading="tableLoading">
        <el-table-column label="文章" min-width="350">
          <template #default="{ row }">
            <div class="article-cell">
              <el-image
                v-if="row.cover_image"
                :src="row.cover_image"
                fit="cover"
                class="article-cover"
                preview-disabled
              />
              <div v-else class="article-cover article-cover--empty">无图</div>
              <div class="article-main">
                <div class="article-title" :title="row.title">{{ row.title }}</div>
                <div class="article-excerpt" :title="row.excerpt">{{ row.excerpt }}</div>
                <div class="article-meta">
                  <el-tag size="small" effect="plain">{{ row.category_name }}</el-tag>
                  <span>图片 {{ row.image_count }}</span>
                </div>
              </div>
            </div>
          </template>
        </el-table-column>

        <el-table-column label="作者" min-width="140">
          <template #default="{ row }">
            <div class="author-cell">
              <el-avatar v-if="row.avatar" :src="row.avatar" :size="32" />
              <el-avatar v-else :size="32">文</el-avatar>
              <div class="author-name">{{ row.author_name }}</div>
            </div>
          </template>
        </el-table-column>

        <el-table-column label="显示状态" width="120">
          <template #default="{ row }">
            <el-tag :type="row.is_visible === 1 ? 'success' : 'info'">
              {{ row.is_visible === 1 ? '显示中' : '已隐藏' }}
            </el-tag>
          </template>
        </el-table-column>

        <el-table-column label="数据" width="150">
          <template #default="{ row }">
            <div class="stats-cell">
              <span>浏览 {{ row.view_count }}</span>
              <span>点赞 {{ row.like_count }}</span>
              <span>评论 {{ row.commont_count }}</span>
            </div>
          </template>
        </el-table-column>

        <el-table-column prop="created_at" label="发布时间" width="180" />

        <el-table-column label="操作" width="140" fixed="right">
          <template #default="{ row }">
            <el-popconfirm
              :title="row.is_visible === 1 ? '确认隐藏这篇文章吗？' : '确认重新显示这篇文章吗？'"
              @confirm="handleToggleVisibility(row)"
            >
              <template #reference>
                <el-button
                  link
                  :type="row.is_visible === 1 ? 'danger' : 'primary'"
                  :disabled="!visibilitySupported"
                  :loading="toggleLoadingMap[row.id] === true"
                >
                  {{ row.is_visible === 1 ? '隐藏' : '显示' }}
                </el-button>
              </template>
            </el-popconfirm>
          </template>
        </el-table-column>
      </el-table>

      <div class="pager">
        <el-pagination
          v-model:current-page="pager.page"
          v-model:page-size="pager.pageSize"
          :total="pager.total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @current-change="handlePageChange"
          @size-change="handleSizeChange"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage } from 'element-plus'
import {
  getAdminArticleListApi,
  getAdminArticleSummaryApi,
  updateAdminArticleVisibilityApi,
  type AdminArticleItem,
  type AdminArticleSummary,
} from '@/api/modules/article'

interface PageState {
  page: number
  pageSize: number
  total: number
}

const summaryLoading = ref(false)
const tableLoading = ref(false)
const visibilitySupported = ref(true)

const summary = ref<AdminArticleSummary>({
  totalCount: 0,
  visibleCount: 0,
  hiddenCount: 0,
  todayCount: 0,
  visibilitySupported: true,
})

const rows = ref<AdminArticleItem[]>([])
const toggleLoadingMap = reactive<Record<number, boolean>>({})

const pager = reactive<PageState>({
  page: 1,
  pageSize: 10,
  total: 0,
})

const query = reactive<{
  keyword: string
  author: string
  isVisible: '' | 0 | 1
}>({
  keyword: '',
  author: '',
  isVisible: '',
})

const visibilityOptions: Array<{ label: string; value: '' | 0 | 1 }> = [
  { label: '全部状态', value: '' },
  { label: '显示中', value: 1 },
  { label: '已隐藏', value: 0 },
]

const fetchSummary = async () => {
  summaryLoading.value = true
  try {
    const data = await getAdminArticleSummaryApi()
    if (data) {
      summary.value = data
      visibilitySupported.value = data.visibilitySupported
    }
  } catch (error) {
    console.error('fetchAdminArticleSummary error:', error)
  } finally {
    summaryLoading.value = false
  }
}

const fetchList = async () => {
  tableLoading.value = true
  try {
    const params: {
      page: number
      pageSize: number
      keyword?: string
      author?: string
      isVisible?: number
    } = {
      page: pager.page,
      pageSize: pager.pageSize,
    }

    const keyword = query.keyword.trim()
    const author = query.author.trim()

    if (keyword) {
      params.keyword = keyword
    }

    if (author) {
      params.author = author
    }

    if (query.isVisible !== '') {
      params.isVisible = query.isVisible
    }

    const data = await getAdminArticleListApi(params)
    if (data) {
      rows.value = data.rows || []
      pager.total = data.total || 0
      visibilitySupported.value = data.visibilitySupported
    }
  } catch (error) {
    console.error('fetchAdminArticleList error:', error)
  } finally {
    tableLoading.value = false
  }
}

const refreshAll = async () => {
  await Promise.all([fetchSummary(), fetchList()])
}

const handleSearch = async () => {
  pager.page = 1
  await fetchList()
}

const handleReset = async () => {
  query.keyword = ''
  query.author = ''
  query.isVisible = ''
  pager.page = 1
  await fetchList()
}

const handlePageChange = async (page: number) => {
  pager.page = page
  await fetchList()
}

const handleSizeChange = async (size: number) => {
  pager.pageSize = size
  pager.page = 1
  await fetchList()
}

const handleToggleVisibility = async (row: AdminArticleItem) => {
  const targetVisible: 0 | 1 = row.is_visible === 1 ? 0 : 1
  toggleLoadingMap[row.id] = true

  try {
    await updateAdminArticleVisibilityApi({
      articleId: row.id,
      isVisible: targetVisible,
    })

    ElMessage.success(targetVisible === 1 ? '文章已显示' : '文章已隐藏')
    await refreshAll()
  } catch (error) {
    console.error('toggleArticleVisibility error:', error)
  } finally {
    toggleLoadingMap[row.id] = false
  }
}

onMounted(() => {
  refreshAll()
})
</script>

<style scoped>
.page {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.page-header h2 {
  margin: 0;
}

.page-header p {
  margin: 8px 0 0;
  color: #6b7280;
}

.metric-card {
  min-height: 122px;
}

.metric-title {
  font-size: 14px;
  color: #6b7280;
}

.metric-value {
  margin-top: 10px;
  font-size: 28px;
  font-weight: 700;
  color: #111827;
}

.metric-desc {
  margin-top: 8px;
  font-size: 12px;
  color: #94a3b8;
}

.success {
  color: #16a34a;
}

.warning {
  color: #dc2626;
}

.table-card {
  margin-top: 2px;
}

.panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  flex-wrap: wrap;
}

.panel-title {
  font-size: 16px;
  font-weight: 600;
  color: #111827;
}

.panel-actions {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  flex: 1;
  justify-content: flex-end;
}

.article-cell {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  max-width: 100%;
}

.article-cover {
  width: 64px;
  height: 64px;
  border-radius: 10px;
  flex-shrink: 0;
  background: #f3f4f6;
  overflow: hidden;
}

.article-cover--empty {
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  color: #94a3b8;
  border: 1px dashed #d1d5db;
}

.article-main {
  min-width: 0;
  flex: 1;
  overflow: hidden;
}

.article-title {
  font-size: 15px;
  font-weight: 600;
  color: #111827;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  max-width: 100%;
}

.article-excerpt {
  margin-top: 6px;
  color: #6b7280;
  line-height: 1.5;
  font-size: 13px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  max-width: 100%;
}

.article-meta {
  margin-top: 8px;
  display: flex;
  align-items: center;
  gap: 10px;
  color: #94a3b8;
  font-size: 12px;
}

.author-cell {
  display: flex;
  align-items: center;
  gap: 10px;
}

.author-name {
  color: #111827;
  font-weight: 600;
  font-size: 14px;
}

.stats-cell {
  display: flex;
  flex-direction: column;
  gap: 6px;
  color: #4b5563;
  font-size: 13px;
  line-height: 1.6;
}

.pager {
  display: flex;
  justify-content: flex-end;
  margin-top: 14px;
  padding-top: 14px;
  border-top: 1px solid #f3f4f6;
}

@media (max-width: 1200px) {
  .panel-header {
    flex-direction: column;
    align-items: stretch;
  }
  
  .panel-actions {
    justify-content: flex-start;
  }
}
</style>

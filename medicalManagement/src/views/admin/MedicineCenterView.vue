<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>药品信息与库存管理中心</h2>
      <p>覆盖药品档案、库存预警、上架审核及供应商同步的全流程管理。</p>
    </el-card>

    <el-row :gutter="16" v-loading="summaryLoading">
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">在售药品数</div>
          <div class="metric-value">{{ summary.onSaleCount.toLocaleString() }}</div>
          <div class="metric-desc">已发布状态</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">待审核药品</div>
          <div class="metric-value warning">{{ summary.pendingAuditCount.toLocaleString() }}</div>
          <div class="metric-desc">待审核 -> 已发布</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">低库存预警</div>
          <div class="metric-value warning">{{ summary.lowStockCount.toLocaleString() }}</div>
          <div class="metric-desc">库存低于阈值</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">供应商同步异常</div>
          <div class="metric-value">{{ summary.supplierSyncAbnormalCount.toLocaleString() }}</div>
          <div class="metric-desc">需人工复核</div>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="table-card">
      <template #header>
        <div class="panel-header">
          <div class="panel-title">药品档案与库存</div>
          <div class="panel-actions">
            <el-input
              v-model="query.name"
              placeholder="按药品名称搜索"
              clearable
              style="width: 220px"
              @keyup.enter="handleSearch"
            />
            <el-select v-model="query.status" placeholder="上架状态" clearable style="width: 140px">
              <el-option v-for="item in statusOptions" :key="String(item.value)" :label="item.label" :value="item.value" />
            </el-select>
            <el-button type="primary" @click="handleSearch">查询</el-button>
            <el-button @click="handleReset">重置</el-button>
          </div>
        </div>
      </template>

      <el-table :data="rows" stripe v-loading="tableLoading">
        <el-table-column prop="name" label="药品名称" min-width="180" show-overflow-tooltip />
        <el-table-column prop="specification" label="规格" min-width="130" show-overflow-tooltip />
        <el-table-column prop="effect" label="功效" min-width="220" show-overflow-tooltip />
        <el-table-column label="库存量" width="110">
          <template #default="{ row }">
            <el-text :type="isLowStock(row) ? 'danger' : 'info'">{{ row.stock_quantity }}</el-text>
          </template>
        </el-table-column>
        <el-table-column label="上架状态" width="130">
          <template #default="{ row }">
            <el-tag :type="statusTagType(row.status)">{{ statusText(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="supplier_name" label="供应商" min-width="160" show-overflow-tooltip />
        <el-table-column label="操作" width="190" fixed="right">
          <template #default="{ row }">
            <el-popconfirm
              :title="Number(row.status) === 1 ? '确认下架该药品？' : '确认上架该药品？'"
              @confirm="handleToggleShelf(row)"
            >
              <template #reference>
                <el-button
                  link
                  :type="Number(row.status) === 1 ? 'danger' : 'primary'"
                  :loading="toggleLoadingMap[row.id] === true"
                  :disabled="Number(row.status) !== 1 && Number(row.audit_status) !== 1"
                >
                  {{ Number(row.status) === 1 ? '下架' : '上架' }}
                </el-button>
              </template>
            </el-popconfirm>
            <el-text v-if="Number(row.status) !== 1 && Number(row.audit_status) !== 1" type="warning" size="small">
              待审核
            </el-text>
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
  getMedicineCenterListApi,
  getMedicineCenterSummaryApi,
  updateMedicineShelfStatusApi,
  type MedicineCenterItem,
  type MedicineCenterSummary,
} from '@/api/modules/medicineCenter'

interface PageState {
  page: number
  pageSize: number
  total: number
}

const summaryLoading = ref(false)
const tableLoading = ref(false)

const summary = ref<MedicineCenterSummary>({
  onSaleCount: 0,
  pendingAuditCount: 0,
  lowStockCount: 0,
  supplierSyncAbnormalCount: 0,
})

const rows = ref<MedicineCenterItem[]>([])

const pager = reactive<PageState>({
  page: 1,
  pageSize: 10,
  total: 0,
})

const query = reactive<{
  name: string
  status: '' | 0 | 1 | 2
}>({
  name: '',
  status: '',
})

const statusOptions: Array<{ label: string; value: '' | 0 | 1 | 2 }> = [
  { label: '全部状态', value: '' },
  { label: '已上架', value: 1 },
  { label: '已下架', value: 0 },
  { label: '已售罄', value: 2 },
]

const toggleLoadingMap = reactive<Record<number, boolean>>({})

const statusText = (status: number) => {
  const parsed = Number(status)
  if (parsed === 1) return '已上架'
  if (parsed === 0) return '已下架'
  if (parsed === 2) return '已售罄'
  return '未知'
}

const statusTagType = (status: number) => {
  const parsed = Number(status)
  if (parsed === 1) return 'success'
  if (parsed === 2) return 'warning'
  return 'info'
}

const isLowStock = (row: MedicineCenterItem) => {
  return Number(row.stock_quantity) <= Number(row.min_stock_threshold || 0)
}

const fetchSummary = async () => {
  summaryLoading.value = true
  try {
    const data = await getMedicineCenterSummaryApi()
    if (data) {
      summary.value = data
    }
  } catch (error) {
    console.error('fetchMedicineCenterSummary error:', error)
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
      name?: string
      status?: number
    } = {
      page: pager.page,
      pageSize: pager.pageSize,
    }

    const name = query.name.trim()
    if (name) {
      params.name = name
    }

    if (query.status !== '') {
      params.status = query.status
    }

    const data = await getMedicineCenterListApi(params)
    if (data) {
      rows.value = data.rows || []
      pager.total = data.total || 0
    }
  } catch (error) {
    console.error('fetchMedicineCenterList error:', error)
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
  query.name = ''
  query.status = ''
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

const handleToggleShelf = async (row: MedicineCenterItem) => {
  const targetStatus: 0 | 1 = Number(row.status) === 1 ? 0 : 1

  if (targetStatus === 1 && Number(row.audit_status) !== 1) {
    ElMessage.warning('该药品未审核通过，暂不能上架')
    return
  }

  toggleLoadingMap[row.id] = true
  try {
    await updateMedicineShelfStatusApi({
      medicineId: row.id,
      status: targetStatus,
    })

    ElMessage.success(targetStatus === 1 ? '上架成功' : '下架成功')
    await refreshAll()
  } catch (error) {
    console.error('toggleShelf error:', error)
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
}

.pager {
  display: flex;
  justify-content: flex-end;
  margin-top: 14px;
}
</style>

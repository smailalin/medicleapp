<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>药品出库与入库</h2>
      <p>对药品库存进行入库、出库和流水追踪，确保库存数据实时可追溯。</p>
    </el-card>

    <el-row :gutter="16" v-loading="summaryLoading">
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">库存总量</div>
          <div class="metric-value">{{ summary.totalStock.toLocaleString() }}</div>
          <div class="metric-desc">当前系统总库存</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">今日入库</div>
          <div class="metric-value success">{{ summary.todayIn.toLocaleString() }}</div>
          <div class="metric-desc">当日累计入库数量</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">今日出库</div>
          <div class="metric-value danger">{{ summary.todayOut.toLocaleString() }}</div>
          <div class="metric-desc">当日累计出库数量</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">低库存药品</div>
          <div class="metric-value warning">{{ summary.lowStockCount.toLocaleString() }}</div>
          <div class="metric-desc">库存低于预警阈值</div>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="panel-header">
          <div class="panel-title">药品库存列表</div>
          <div class="panel-actions">
            <el-input
              v-model="stockQuery.name"
              placeholder="按药品名称搜索"
              clearable
              style="width: 220px"
              @keyup.enter="handleSearchStock"
            />
            <el-button type="primary" @click="handleSearchStock">查询</el-button>
            <el-button @click="resetStockFilter">重置</el-button>
          </div>
        </div>
      </template>

      <el-table :data="stockRows" stripe v-loading="stockLoading">
        <el-table-column prop="name" label="药品名称" min-width="180" />
        <el-table-column prop="specification" label="规格" min-width="170" />
        <el-table-column prop="manufacturer" label="厂家" min-width="180" show-overflow-tooltip />
        <el-table-column prop="stock_quantity" label="库存" width="100" />
        <el-table-column prop="min_stock_threshold" label="预警值" width="100" />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="stockStatusTag(row)">{{ stockStatusText(row) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="最近更新" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.updated_at) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" :disabled="!canOperate(row)" @click="openOperateDialog(row, 'IN')">
              入库
            </el-button>
            <el-button link type="danger" :disabled="!canOperate(row)" @click="openOperateDialog(row, 'OUT')">
              出库
            </el-button>
            <el-text v-if="!canOperate(row)" type="warning" size="small">未建库存档案</el-text>
          </template>
        </el-table-column>
      </el-table>

      <div class="pager">
        <el-pagination
          v-model:current-page="stockPager.page"
          v-model:page-size="stockPager.pageSize"
          :total="stockPager.total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @current-change="fetchStockList"
          @size-change="handleStockSizeChange"
        />
      </div>
    </el-card>

    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="panel-header">
          <div class="panel-title">出入库流水</div>
          <div class="panel-actions records-filter">
            <el-input
              v-model="recordQuery.name"
              placeholder="药品名称"
              clearable
              style="width: 180px"
            />
            <el-select v-model="recordQuery.changeType" clearable placeholder="类型" style="width: 120px">
              <el-option label="入库" value="IN" />
              <el-option label="出库" value="OUT" />
            </el-select>
            <el-date-picker
              v-model="recordQuery.dateRange"
              type="daterange"
              range-separator="至"
              start-placeholder="开始日期"
              end-placeholder="结束日期"
              value-format="YYYY-MM-DD"
            />
            <el-button type="primary" @click="handleSearchRecords">查询</el-button>
            <el-button @click="resetRecordFilter">重置</el-button>
          </div>
        </div>
      </template>

      <el-table :data="recordRows" stripe v-loading="recordLoading">
        <el-table-column prop="medicine_name" label="药品名称" min-width="170" />
        <el-table-column prop="specification" label="规格" min-width="150" />
        <el-table-column label="类型" width="100">
          <template #default="{ row }">
            <el-tag :type="row.change_type === 'IN' ? 'success' : 'danger'">
              {{ row.change_type === 'IN' ? '入库' : '出库' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="change_quantity" label="数量" width="90" />
        <el-table-column label="库存变化" width="180">
          <template #default="{ row }">
            {{ row.before_stock }} -> {{ row.after_stock }}
          </template>
        </el-table-column>
        <el-table-column label="来源" width="120">
          <template #default="{ row }">
            {{ sourceLabelMap[row.source_type] || row.source_type }}
          </template>
        </el-table-column>
        <el-table-column prop="biz_no" label="业务单号" min-width="140" show-overflow-tooltip />
        <el-table-column prop="operator_name" label="操作人" width="120" />
        <el-table-column prop="remark" label="备注" min-width="180" show-overflow-tooltip />
        <el-table-column label="操作时间" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.created_at) }}
          </template>
        </el-table-column>
      </el-table>

      <div class="pager">
        <el-pagination
          v-model:current-page="recordPager.page"
          v-model:page-size="recordPager.pageSize"
          :total="recordPager.total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @current-change="fetchRecordList"
          @size-change="handleRecordSizeChange"
        />
      </div>
    </el-card>

    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="520px">
      <el-form ref="operateFormRef" :model="operateForm" :rules="operateRules" label-width="96px">
        <el-form-item label="药品名称">
          <el-input :model-value="selectedMedicine?.name || ''" disabled />
        </el-form-item>
        <el-form-item label="当前库存">
          <el-input :model-value="String(selectedMedicine?.stock_quantity ?? 0)" disabled />
        </el-form-item>
        <el-form-item label="操作数量" prop="changeQuantity">
          <el-input-number v-model="operateForm.changeQuantity" :min="1" :max="999999" controls-position="right" />
        </el-form-item>
        <el-form-item label="来源类型" prop="sourceType">
          <el-select v-model="operateForm.sourceType" placeholder="请选择来源">
            <el-option
              v-for="option in currentSourceOptions"
              :key="option.value"
              :label="option.label"
              :value="option.value"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="业务单号">
          <el-input v-model="operateForm.bizNo" maxlength="64" placeholder="可选，例如采购单号" />
        </el-form-item>
        <el-form-item label="备注">
          <el-input v-model="operateForm.remark" type="textarea" :rows="3" maxlength="255" show-word-limit />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="submitLoading" @click="submitOperate">确认</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, reactive, ref } from 'vue'
import dayjs from 'dayjs'
import { ElMessage, type FormInstance, type FormRules } from 'element-plus'
import {
  getMedicineStockListApi,
  getMedicineStockRecordsApi,
  getMedicineStockSummaryApi,
  operateMedicineStockApi,
  type MedicineStockItem,
  type MedicineStockRecord,
  type MedicineStockSummary,
  type StockChangeType,
} from '@/api/modules/medicineStock'

interface PageState {
  page: number
  pageSize: number
  total: number
}

interface OperateFormState {
  changeType: StockChangeType
  changeQuantity: number
  sourceType: string
  bizNo: string
  remark: string
}

const sourceLabelMap: Record<string, string> = {
  manual: '手工调整',
  purchase: '采购入库',
  return: '退货入库',
  dispense: '发药出库',
  damage: '报损出库',
  adjustment: '盘点调整',
}

const sourceOptionsIn = [
  { label: '采购入库', value: 'purchase' },
  { label: '退货入库', value: 'return' },
  { label: '盘点调整', value: 'adjustment' },
  { label: '手工调整', value: 'manual' },
]

const sourceOptionsOut = [
  { label: '发药出库', value: 'dispense' },
  { label: '报损出库', value: 'damage' },
  { label: '盘点调整', value: 'adjustment' },
  { label: '手工调整', value: 'manual' },
]

const summaryLoading = ref(false)
const stockLoading = ref(false)
const recordLoading = ref(false)
const submitLoading = ref(false)

const summary = ref<MedicineStockSummary>({
  totalStock: 0,
  todayIn: 0,
  todayOut: 0,
  lowStockCount: 0,
})

const stockRows = ref<MedicineStockItem[]>([])
const recordRows = ref<MedicineStockRecord[]>([])

const stockPager = reactive<PageState>({
  page: 1,
  pageSize: 10,
  total: 0,
})

const recordPager = reactive<PageState>({
  page: 1,
  pageSize: 10,
  total: 0,
})

const stockQuery = reactive({
  name: '',
})

const recordQuery = reactive<{
  name: string
  changeType: '' | StockChangeType
  dateRange: string[]
}>({
  name: '',
  changeType: '',
  dateRange: [],
})

const dialogVisible = ref(false)
const selectedMedicine = ref<MedicineStockItem | null>(null)
const operateFormRef = ref<FormInstance>()
const operateForm = reactive<OperateFormState>({
  changeType: 'IN',
  changeQuantity: 1,
  sourceType: 'purchase',
  bizNo: '',
  remark: '',
})

const currentSourceOptions = computed(() => {
  return operateForm.changeType === 'IN' ? sourceOptionsIn : sourceOptionsOut
})

const dialogTitle = computed(() => {
  return operateForm.changeType === 'IN' ? '药品入库' : '药品出库'
})

const operateRules: FormRules<OperateFormState> = {
  changeQuantity: [
    { required: true, message: '请输入操作数量', trigger: 'blur' },
    {
      validator: (_rule, value, callback) => {
        if (!Number.isInteger(value) || value <= 0) {
          callback(new Error('数量必须是正整数'))
          return
        }
        if (
          operateForm.changeType === 'OUT' &&
          selectedMedicine.value &&
          value > Number(selectedMedicine.value.stock_quantity)
        ) {
          callback(new Error('出库数量不能大于当前库存'))
          return
        }
        callback()
      },
      trigger: 'blur',
    },
  ],
  sourceType: [{ required: true, message: '请选择来源类型', trigger: 'change' }],
}

const formatDateTime = (value?: string | null) => {
  if (!value) return '-'
  return dayjs(value).format('YYYY-MM-DD HH:mm:ss')
}

const canOperate = (row: MedicineStockItem) => Number(row.has_stock_profile) === 1

const isLowStock = (row: MedicineStockItem) => {
  return Number(row.stock_quantity) <= Number(row.min_stock_threshold || 0)
}

const stockStatusText = (row: MedicineStockItem) => {
  if (!canOperate(row)) return '未建档'
  return isLowStock(row) ? '低库存' : '正常'
}

const stockStatusTag = (row: MedicineStockItem) => {
  if (!canOperate(row)) return 'warning'
  return isLowStock(row) ? 'danger' : 'success'
}

const fetchSummary = async () => {
  summaryLoading.value = true
  try {
    const data = await getMedicineStockSummaryApi()
    if (data) {
      summary.value = data
    }
  } catch (error) {
    console.error('fetchSummary error:', error)
  } finally {
    summaryLoading.value = false
  }
}

const fetchStockList = async () => {
  stockLoading.value = true
  try {
    const data = await getMedicineStockListApi({
      page: stockPager.page,
      pageSize: stockPager.pageSize,
      name: stockQuery.name.trim() || undefined,
    })
    if (data) {
      stockRows.value = data.rows || []
      stockPager.total = data.total || 0
    }
  } catch (error) {
    console.error('fetchStockList error:', error)
  } finally {
    stockLoading.value = false
  }
}

const fetchRecordList = async () => {
  recordLoading.value = true
  try {
    const data = await getMedicineStockRecordsApi({
      page: recordPager.page,
      pageSize: recordPager.pageSize,
      name: recordQuery.name.trim() || undefined,
      changeType: recordQuery.changeType || undefined,
      startDate: recordQuery.dateRange?.[0] || undefined,
      endDate: recordQuery.dateRange?.[1] || undefined,
    })
    if (data) {
      recordRows.value = data.rows || []
      recordPager.total = data.total || 0
    }
  } catch (error) {
    console.error('fetchRecordList error:', error)
  } finally {
    recordLoading.value = false
  }
}

const refreshAll = async () => {
  await Promise.all([fetchSummary(), fetchStockList(), fetchRecordList()])
}

const handleSearchStock = async () => {
  stockPager.page = 1
  await fetchStockList()
}

const resetStockFilter = async () => {
  stockQuery.name = ''
  stockPager.page = 1
  await fetchStockList()
}

const handleSearchRecords = async () => {
  recordPager.page = 1
  await fetchRecordList()
}

const resetRecordFilter = async () => {
  recordQuery.name = ''
  recordQuery.changeType = ''
  recordQuery.dateRange = []
  recordPager.page = 1
  await fetchRecordList()
}

const handleStockSizeChange = async (size: number) => {
  stockPager.pageSize = size
  stockPager.page = 1
  await fetchStockList()
}

const handleRecordSizeChange = async (size: number) => {
  recordPager.pageSize = size
  recordPager.page = 1
  await fetchRecordList()
}

const openOperateDialog = (row: MedicineStockItem, changeType: StockChangeType) => {
  selectedMedicine.value = row
  operateForm.changeType = changeType
  operateForm.changeQuantity = 1
  operateForm.sourceType = changeType === 'IN' ? 'purchase' : 'dispense'
  operateForm.bizNo = ''
  operateForm.remark = ''
  dialogVisible.value = true

  nextTick(() => {
    operateFormRef.value?.clearValidate()
  })
}

const submitOperate = async () => {
  if (!selectedMedicine.value || !operateFormRef.value) return

  await operateFormRef.value.validate()

  submitLoading.value = true
  try {
    await operateMedicineStockApi({
      medicineId: selectedMedicine.value.id,
      changeType: operateForm.changeType,
      changeQuantity: operateForm.changeQuantity,
      sourceType: operateForm.sourceType,
      bizNo: operateForm.bizNo,
      remark: operateForm.remark,
    })

    ElMessage.success(`${operateForm.changeType === 'IN' ? '入库' : '出库'}成功`)
    dialogVisible.value = false
    await refreshAll()
  } catch (error) {
    console.error('submitOperate error:', error)
  } finally {
    submitLoading.value = false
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
  color: #d97706;
}

.danger {
  color: #dc2626;
}

.panel-card {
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

.records-filter {
  flex-wrap: wrap;
  justify-content: flex-end;
}

.pager {
  display: flex;
  justify-content: flex-end;
  margin-top: 14px;
}
</style>

<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>药品发货管理</h2>
      <p>查看用户药品订单，处理发货操作</p>
    </el-card>

    <el-row :gutter="16" v-loading="summaryLoading">
      <el-col :span="4">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">待支付订单</div>
          <div class="metric-value">{{ summary.unpaidCount }}</div>
          <div class="metric-desc">等待用户支付</div>
        </el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">已支付订单</div>
          <div class="metric-value warning">{{ summary.paidCount }}</div>
          <div class="metric-desc">待发货</div>
        </el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">已发货订单</div>
          <div class="metric-value success">{{ summary.shippedCount }}</div>
          <div class="metric-desc">待配送</div>
        </el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">配送中订单</div>
          <div class="metric-value" style="color: #165dff">{{ summary.deliveringCount }}</div>
          <div class="metric-desc">配送中</div>
        </el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">已完成订单</div>
          <div class="metric-value">{{ summary.completedCount }}</div>
          <div class="metric-desc">已完成</div>
        </el-card>
      </el-col>
      <el-col :span="4">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">总订单数</div>
          <div class="metric-value">{{ summary.totalCount }}</div>
          <div class="metric-desc">所有药品订单</div>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="panel-header">
          <div class="panel-title">药品订单列表</div>
          <div class="panel-actions">
            <el-select v-model="queryParams.status" placeholder="订单状态" clearable style="width: 140px">
              <el-option label="待支付" value="0" />
              <el-option label="已支付" value="1" />
              <el-option label="已发货" value="2" />
              <el-option label="配送中" value="3" />
              <el-option label="已完成" value="4" />
              <el-option label="已取消" value="-1" />
            </el-select>
            <el-button type="primary" @click="handleSearch">查询</el-button>
            <el-button @click="resetFilter">重置</el-button>
          </div>
        </div>
      </template>

      <el-table :data="orderList" stripe v-loading="loading">
        <el-table-column prop="order_no" label="订单号" min-width="180" />
        <el-table-column label="收货人" min-width="120">
          <template #default="{ row }">
            <div>{{ row.receiver_name }}</div>
            <div class="sub-text">{{ row.phone }}</div>
          </template>
        </el-table-column>
        <el-table-column label="收货地址" min-width="250">
          <template #default="{ row }">
            {{ row.province }}{{ row.city }}{{ row.district }}{{ row.street_address }}
          </template>
        </el-table-column>
        <el-table-column prop="total_price" label="订单金额" width="100">
          <template #default="{ row }">
            ¥{{ row.total_price }}
          </template>
        </el-table-column>
        <el-table-column label="订单状态" width="100">
          <template #default="{ row }">
            <el-tag :type="getStatusTagType(row.status)">{{ getStatusText(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="下单时间" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.created_at) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="showOrderDetail(row)">详情</el-button>
            <el-button 
              link 
              type="success" 
              v-if="row.status == '1'" 
              @click="openShipDialog(row)"
            >
              发货
            </el-button>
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
          @current-change="fetchOrderList"
          @size-change="handleSizeChange"
        />
      </div>
    </el-card>

    <el-dialog v-model="shipDialogVisible" title="发货" width="500px">
      <el-form :model="shipForm" label-width="100px">
        <el-form-item label="订单号">
          <el-input v-model="shipForm.orderNo" disabled />
        </el-form-item>
        <el-form-item label="收货人">
          <el-input v-model="shipForm.receiverName" disabled />
        </el-form-item>
        <el-form-item label="收货地址">
          <el-input v-model="shipForm.address" disabled type="textarea" :rows="2" />
        </el-form-item>
        <el-form-item label="快递公司">
          <el-select v-model="shipForm.expressCompany" placeholder="请选择快递公司" style="width: 100%">
            <el-option label="顺丰速运" value="顺丰速运" />
            <el-option label="中通快递" value="中通快递" />
            <el-option label="圆通快递" value="圆通快递" />
            <el-option label="韵达快递" value="韵达快递" />
            <el-option label="申通快递" value="申通快递" />
            <el-option label="邮政EMS" value="邮政EMS" />
            <el-option label="京东物流" value="京东物流" />
          </el-select>
        </el-form-item>
        <el-form-item label="快递单号">
          <el-input v-model="shipForm.expressNo" placeholder="请输入快递单号" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="shipDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleShip" :loading="shipLoading">确认发货</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="detailDialogVisible" title="订单详情" width="600px">
      <el-descriptions :column="2" border>
        <el-descriptions-item label="订单号">{{ currentOrder?.order_no }}</el-descriptions-item>
        <el-descriptions-item label="订单状态">
          <el-tag :type="getStatusTagType(currentOrder?.status)">{{ getStatusText(currentOrder?.status) }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="收货人">{{ currentOrder?.receiver_name }}</el-descriptions-item>
        <el-descriptions-item label="联系电话">{{ currentOrder?.phone }}</el-descriptions-item>
        <el-descriptions-item label="收货地址" :span="2">
          {{ currentOrder?.province }}{{ currentOrder?.city }}{{ currentOrder?.district }}{{ currentOrder?.street_address }}
        </el-descriptions-item>
        <el-descriptions-item label="订单金额">¥{{ currentOrder?.total_price }}</el-descriptions-item>
        <el-descriptions-item label="下单时间">{{ formatDateTime(currentOrder?.created_at) }}</el-descriptions-item>
        <el-descriptions-item label="支付时间" v-if="currentOrder?.pay_time">
          {{ formatDateTime(currentOrder?.pay_time) }}
        </el-descriptions-item>
        <el-descriptions-item label="发货时间" v-if="currentOrder?.ship_time">
          {{ formatDateTime(currentOrder?.ship_time) }}
        </el-descriptions-item>
        <el-descriptions-item label="快递公司" v-if="currentOrder?.express_company">
          {{ currentOrder?.express_company }}
        </el-descriptions-item>
        <el-descriptions-item label="快递单号" v-if="currentOrder?.express_no">
          {{ currentOrder?.express_no }}
        </el-descriptions-item>
      </el-descriptions>

      <div class="order-items-title">药品清单</div>
      <el-table :data="currentOrder?.items || []" stripe size="small">
        <el-table-column prop="drug_code" label="药品编码" width="120" />
        <el-table-column label="药品名称" min-width="150">
          <template #default="{ row }">
            <div>{{ row.name || row.description || row.drug_code }}</div>
          </template>
        </el-table-column>
        <el-table-column prop="specification" label="规格" width="120" />
        <el-table-column prop="unit_price" label="单价" width="80">
          <template #default="{ row }">¥{{ row.unit_price }}</template>
        </el-table-column>
        <el-table-column prop="num" label="数量" width="60" />
        <el-table-column label="小计" width="80">
          <template #default="{ row }">¥{{ (row.unit_price * row.num).toFixed(2) }}</template>
        </el-table-column>
      </el-table>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import request from '@/utils/request'

interface OrderItem {
  id: number
  order_no: string
  drug_code: string
  num: number
  unit_price: number
  specification: string
  description: string
}

interface Order {
  id: number
  order_no: string
  user_id: string
  total_price: number
  receiver_name: string
  phone: string
  province: string
  city: string
  district: string
  street_address: string
  status: string
  created_at: string
  pay_time: string | null
  ship_time: string | null
  express_company: string | null
  express_no: string | null
  items: OrderItem[]
}

const summaryLoading = ref(false)
const loading = ref(false)
const shipLoading = ref(false)

const summary = reactive({
  unpaidCount: 0,
  paidCount: 0,
  shippedCount: 0,
  deliveringCount: 0,
  completedCount: 0,
  totalCount: 0
})

const queryParams = reactive({
  status: ''
})

const pager = reactive({
  page: 1,
  pageSize: 10,
  total: 0
})

const orderList = ref<Order[]>([])

const shipDialogVisible = ref(false)
const detailDialogVisible = ref(false)
const currentOrder = ref<Order | null>(null)

const shipForm = reactive({
  orderNo: '',
  receiverName: '',
  address: '',
  expressCompany: '',
  expressNo: ''
})

const formatDateTime = (dateStr: string | null | undefined) => {
  if (!dateStr) return '-'
  const date = new Date(dateStr)
  return date.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit'
  })
}

const getStatusText = (status: string | undefined) => {
  const statusMap: Record<string, string> = {
    '0': '待支付',
    '1': '已支付',
    '2': '已发货',
    '3': '配送中',
    '4': '已完成',
    '-1': '已取消'
  }
  return statusMap[status || ''] || '未知'
}

const getStatusTagType = (status: string | undefined) => {
  const typeMap: Record<string, string> = {
    '0': 'info',
    '1': 'primary',
    '2': 'success',
    '3': 'warning',
    '4': 'success',
    '-1': 'danger'
  }
  return typeMap[status || ''] || 'info'
}

const fetchSummary = async () => {
  summaryLoading.value = true
  try {
    const [unpaidRes, paidRes, shippedRes, deliveringRes, completedRes, totalRes] = await Promise.all([
      request.get('/drugorder/list', { params: { status: '0', pageSize: 1 } }),
      request.get('/drugorder/list', { params: { status: '1', pageSize: 1 } }),
      request.get('/drugorder/list', { params: { status: '2', pageSize: 1 } }),
      request.get('/drugorder/list', { params: { status: '3', pageSize: 1 } }),
      request.get('/drugorder/list', { params: { status: '4', pageSize: 1 } }),
      request.get('/drugorder/list', { params: { pageSize: 1 } })
    ])
    
    summary.unpaidCount = (unpaidRes as any)?.total || 0
    summary.paidCount = (paidRes as any)?.total || 0
    summary.shippedCount = (shippedRes as any)?.total || 0
    summary.deliveringCount = (deliveringRes as any)?.total || 0
    summary.completedCount = (completedRes as any)?.total || 0
    summary.totalCount = (totalRes as any)?.total || 0
  } catch (error) {
    console.error('获取统计数据失败:', error)
  } finally {
    summaryLoading.value = false
  }
}

const fetchOrderList = async () => {
  loading.value = true
  try {
    const res = await request.get('/drugorder/list', {
      params: {
        status: queryParams.status || undefined,
        page: pager.page,
        pageSize: pager.pageSize
      }
    })
    
    orderList.value = (res as any)?.list || []
    pager.total = (res as any)?.total || 0
  } catch (error) {
    console.error('获取订单列表失败:', error)
    ElMessage.error('获取订单列表失败')
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  pager.page = 1
  fetchOrderList()
}

const resetFilter = () => {
  queryParams.status = ''
  pager.page = 1
  fetchOrderList()
}

const handleSizeChange = () => {
  pager.page = 1
  fetchOrderList()
}

const showOrderDetail = (order: Order) => {
  currentOrder.value = order
  detailDialogVisible.value = true
}

const openShipDialog = (order: Order) => {
  shipForm.orderNo = order.order_no
  shipForm.receiverName = order.receiver_name
  shipForm.address = `${order.province}${order.city}${order.district}${order.street_address}`
  shipForm.expressCompany = ''
  shipForm.expressNo = ''
  shipDialogVisible.value = true
}

const handleShip = async () => {
  if (!shipForm.expressCompany) {
    ElMessage.warning('请选择快递公司')
    return
  }
  if (!shipForm.expressNo) {
    ElMessage.warning('请输入快递单号')
    return
  }

  shipLoading.value = true
  try {
    await request.post('/drugorder/ship', {
      orderNo: shipForm.orderNo,
      expressCompany: shipForm.expressCompany,
      expressNo: shipForm.expressNo
    })

    ElMessage.success('发货成功')
    shipDialogVisible.value = false
    fetchOrderList()
    fetchSummary()
  } catch (error) {
    console.error('发货失败:', error)
    ElMessage.error('发货失败')
  } finally {
    shipLoading.value = false
  }
}

onMounted(() => {
  fetchSummary()
  fetchOrderList()
})
</script>

<style scoped>
.page {
  padding: 0;
}

.page-header {
  margin-bottom: 16px;
}

.page-header h2 {
  margin: 0 0 8px 0;
  font-size: 20px;
  font-weight: 600;
}

.page-header p {
  margin: 0;
  color: #86909c;
  font-size: 14px;
}

.metric-card {
  text-align: center;
  padding: 16px;
}

.metric-title {
  font-size: 14px;
  color: #86909c;
  margin-bottom: 8px;
}

.metric-value {
  font-size: 28px;
  font-weight: 600;
  color: #1d2129;
}

.metric-value.success {
  color: #00b42a;
}

.metric-value.warning {
  color: #ff7d00;
}

.metric-value.danger {
  color: #f53f3f;
}

.metric-desc {
  font-size: 12px;
  color: #c9cdd4;
  margin-top: 4px;
}

.panel-card {
  margin-top: 16px;
}

.panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.panel-title {
  font-size: 16px;
  font-weight: 500;
}

.panel-actions {
  display: flex;
  gap: 8px;
}

.pager {
  margin-top: 16px;
  display: flex;
  justify-content: flex-end;
}

.sub-text {
  font-size: 12px;
  color: #86909c;
}

.order-items-title {
  margin: 20px 0 12px;
  font-size: 15px;
  font-weight: 500;
}
</style>

<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>订单取消审核</h2>
      <p>处理用户提交的订单取消申请</p>
    </el-card>

    <el-card shadow="never" class="panel-card">
      <template #header>
        <div class="panel-header">
          <div class="panel-title">取消申请列表</div>
          <div class="panel-actions">
            <el-button type="primary" @click="handleRefresh">刷新</el-button>
          </div>
        </div>
      </template>

      <el-table :data="cancelList" stripe v-loading="loading">
        <el-table-column prop="order_no" label="订单号" min-width="180" />
        <el-table-column label="订单类型" width="100">
          <template #default="{ row }">
            <el-tag :type="row.orderType === 'drug' ? 'success' : 'primary'">
              {{ row.orderType === 'drug' ? '药品订单' : '问诊订单' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="用户信息" min-width="150">
          <template #default="{ row }">
            <div>{{ row.user_name || row.real_name || row.receiver_name }}</div>
            <div class="sub-text">{{ row.phone || row.user_phone }}</div>
          </template>
        </el-table-column>
        <el-table-column prop="total_price" label="订单金额" width="100">
          <template #default="{ row }">
            ¥{{ row.total_price || row.price }}
          </template>
        </el-table-column>
        <el-table-column label="申请时间" width="180">
          <template #default="{ row }">
            {{ formatDateTime(row.created_at) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="showOrderDetail(row)">详情</el-button>
            <el-button link type="success" @click="approveCancel(row)">同意</el-button>
            <el-button link type="danger" @click="rejectCancel(row)">拒绝</el-button>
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
          @current-change="fetchCancelList"
          @size-change="handleSizeChange"
        />
      </div>
    </el-card>

    <el-dialog v-model="detailDialogVisible" title="订单详情" width="600px">
      <el-descriptions :column="2" border>
        <el-descriptions-item label="订单号">{{ currentOrder?.order_no }}</el-descriptions-item>
        <el-descriptions-item label="订单类型">
          <el-tag :type="currentOrder?.orderType === 'drug' ? 'success' : 'primary'">
            {{ currentOrder?.orderType === 'drug' ? '药品订单' : '问诊订单' }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="用户">{{ currentOrder?.user_name || currentOrder?.real_name || currentOrder?.receiver_name }}</el-descriptions-item>
        <el-descriptions-item label="联系电话">{{ currentOrder?.phone || currentOrder?.user_phone }}</el-descriptions-item>
        <el-descriptions-item label="订单金额">¥{{ currentOrder?.total_price || currentOrder?.price }}</el-descriptions-item>
        <el-descriptions-item label="申请时间">{{ formatDateTime(currentOrder?.created_at) }}</el-descriptions-item>
        <el-descriptions-item label="收货地址" :span="2" v-if="currentOrder?.orderType === 'drug'">
          {{ currentOrder?.province }}{{ currentOrder?.city }}{{ currentOrder?.district }}{{ currentOrder?.street_address }}
        </el-descriptions-item>
      </el-descriptions>

      <div class="order-items-title" v-if="currentOrder?.orderType === 'drug'">药品清单</div>
      <el-table :data="currentOrder?.items || []" stripe size="small" v-if="currentOrder?.orderType === 'drug'">
        <el-table-column prop="drug_code" label="药品编码" width="120" />
        <el-table-column label="药品名称" min-width="150">
          <template #default="{ row }">
            <div>{{ row.description || row.drug_name }}</div>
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
import { ElMessage, ElMessageBox } from 'element-plus'
import request from '@/utils/request'

interface CancelOrder {
  id: number
  order_no: string
  orderType: 'drug' | 'consult'
  user_name: string
  real_name: string
  receiver_name: string
  phone: string
  user_phone: string
  total_price: number
  price: number
  created_at: string
  province: string
  city: string
  district: string
  street_address: string
  items: any[]
}

const loading = ref(false)
const cancelList = ref<CancelOrder[]>([])
const detailDialogVisible = ref(false)
const currentOrder = ref<CancelOrder | null>(null)

const pager = reactive({
  page: 1,
  pageSize: 10,
  total: 0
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

const fetchCancelList = async () => {
  loading.value = true
  try {
    const res = await request.get('/drugorder/cancelRequests', {
      params: {
        page: pager.page,
        pageSize: pager.pageSize
      }
    })
    
    cancelList.value = (res as any)?.list || []
    pager.total = (res as any)?.total || 0
  } catch (error) {
    console.error('获取取消申请列表失败:', error)
    ElMessage.error('获取取消申请列表失败')
  } finally {
    loading.value = false
  }
}

const handleRefresh = () => {
  fetchCancelList()
}

const handleSizeChange = () => {
  pager.page = 1
  fetchCancelList()
}

const showOrderDetail = async (order: CancelOrder) => {
  currentOrder.value = order
  
  if (order.orderType === 'drug' && !order.items) {
    try {
      const res = await request.get('/drugorder/list', {
        params: { orderNo: order.order_no }
      })
      const orderDetail = (res as any)?.list?.[0]
      if (orderDetail) {
        currentOrder.value = { ...currentOrder.value, items: orderDetail.items || [] }
      }
    } catch (error) {
      console.error('获取订单详情失败:', error)
    }
  }
  
  detailDialogVisible.value = true
}

const approveCancel = async (order: CancelOrder) => {
  try {
    await ElMessageBox.confirm(
      `确定要同意取消订单 ${order.order_no} 吗？同意后退货入库，订单状态变为已取消。`,
      '同意取消',
      {
        confirmButtonText: '同意',
        cancelButtonText: '取消',
        type: 'success'
      }
    )
    
    await request.post('/drugorder/approveCancel', {
      orderNo: order.order_no,
      orderType: order.orderType
    })
    
    ElMessage.success('已同意取消订单')
    fetchCancelList()
  } catch (error: any) {
    if (error !== 'cancel') {
      console.error('同意取消失败:', error)
      ElMessage.error('同意取消失败')
    }
  }
}

const rejectCancel = async (order: CancelOrder) => {
  try {
    await ElMessageBox.confirm(
      `确定要拒绝取消订单 ${order.order_no} 吗？拒绝后订单将恢复正常状态。`,
      '拒绝取消',
      {
        confirmButtonText: '拒绝',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )
    
    await request.post('/drugorder/rejectCancel', {
      orderNo: order.order_no,
      orderType: order.orderType
    })
    
    ElMessage.success('已拒绝取消申请')
    fetchCancelList()
  } catch (error: any) {
    if (error !== 'cancel') {
      console.error('拒绝取消失败:', error)
      ElMessage.error('拒绝取消失败')
    }
  }
}

onMounted(() => {
  fetchCancelList()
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

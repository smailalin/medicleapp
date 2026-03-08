<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <div class="header-content">
        <div>
          <h2>实时业务数据监控板</h2>
          <p>聚合问诊、药品订单、活跃用户等核心指标，为运营提供实时决策支持。</p>
        </div>
        <div class="header-action">
          <el-date-picker
            v-model="selectedDate"
            type="date"
            placeholder="选择日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            :clearable="false"
            @change="fetchData"
          />
        </div>
      </div>
    </el-card>

    <el-row :gutter="16" class="section-gap" v-loading="loading">
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">今日总流水</div>
          <div class="metric-value">¥ {{ metrics.totalRevenue.toLocaleString() }}</div>
          <div class="metric-desc">问诊 + 药品订单</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">今日成交单数</div>
          <div class="metric-value">{{ metrics.totalOrders.toLocaleString() }}</div>
          <div class="metric-desc">支付成功订单</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">DAU</div>
          <div class="metric-value">{{ metrics.dau.toLocaleString() }}</div>
          <div class="metric-desc">活跃用户规模</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">退款率</div>
          <div class="metric-value warning">{{ metrics.refundRate }}</div>
          <div class="metric-desc">基于取消订单估算</div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="16" class="section-gap">
      <el-col :span="16">
        <el-card shadow="never">
          <template #header>类目销售排行 Top 10（静态预留）</template>
          <el-table :data="topSales" stripe>
            <el-table-column prop="name" label="项目名称" />
            <el-table-column prop="type" label="类型" />
            <el-table-column prop="count" label="成交量" />
            <el-table-column prop="amount" label="成交额" />
          </el-table>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card shadow="never">
          <template #header>异常监控告警（静态预留）</template>
          <el-timeline>
            <el-timeline-item timestamp="09:40" type="warning">咨询响应超时率 > 8%</el-timeline-item>
            <el-timeline-item timestamp="10:25" type="danger">退款率短时升高</el-timeline-item>
            <el-timeline-item timestamp="11:10" type="primary">数据回落至正常阈值</el-timeline-item>
          </el-timeline>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import dayjs from 'dayjs'
import { getDashboardMetricsApi, type DashboardMetrics } from '@/api/modules/dashboard'
import { ElMessage } from 'element-plus'

const selectedDate = ref(dayjs().format('YYYY-MM-DD'))
const loading = ref(false)
const metrics = ref<DashboardMetrics>({
  totalRevenue: 0,
  totalOrders: 0,
  dau: 0,
  refundRate: '0%'
})

const fetchData = async () => {
  if (!selectedDate.value) return
  loading.value = true
  try {
    const data = await getDashboardMetricsApi(selectedDate.value)
    // request.ts returns data.data directly if code is 200
    if (data) {
      metrics.value = data
    }
  } catch (error) {
    console.error('Fetch dashboard data error:', error)
    // ElMessage is already called in request.ts interceptor for non-200 codes
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  fetchData()
})

const topSales = [
  { name: '感冒灵颗粒', type: '药品', count: 328, amount: '¥ 26,200' },
  { name: '图文问诊服务', type: '服务', count: 260, amount: '¥ 20,800' },
  { name: '血压管理套餐', type: '服务', count: 198, amount: '¥ 19,305' },
]
</script>

<style scoped>
.page {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.page-header .header-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.page-header h2 {
  margin: 0;
}

.page-header p {
  margin: 8px 0 0;
  color: #6b7280;
}

.section-gap {
  margin: 0;
}

.metric-card {
  min-height: 130px;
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
</style>

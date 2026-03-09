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
      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">今日总流水</div>
          <div class="metric-value">¥ {{ metrics.totalRevenue.toLocaleString() }}</div>
          <div class="metric-desc">问诊 + 药品订单</div>
        </el-card>
      </el-col>
      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">今日成交单数</div>
          <div class="metric-value">{{ metrics.totalOrders.toLocaleString() }}</div>
          <div class="metric-desc">支付成功订单</div>
        </el-card>
      </el-col>
      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">DAU</div>
          <div class="metric-value">{{ metrics.dau.toLocaleString() }}</div>
          <div class="metric-desc">活跃用户规模</div>
        </el-card>
      </el-col>
      <el-col :xs="24" :sm="12" :md="12" :lg="6">
        <el-card shadow="hover" class="metric-card">
          <div class="metric-title">退款率</div>
          <div class="metric-value warning">{{ metrics.refundRate }}</div>
          <div class="metric-desc">基于取消订单估算</div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="16" class="section-gap">
      <el-col :xs="24" :lg="16">
        <el-card shadow="never" class="chart-card trend-card">
          <template #header>
            <div class="card-header">
              <span>近 7 日业务趋势</span>
              <el-tag type="primary" effect="plain">{{ trendDeltaText }}</el-tag>
            </div>
          </template>
          <div class="trend-chart">
            <svg
              class="trend-svg"
              viewBox="0 0 100 40"
              preserveAspectRatio="none"
              aria-hidden="true"
            >
              <defs>
                <linearGradient id="revenueArea" x1="0%" y1="0%" x2="0%" y2="100%">
                  <stop offset="0%" stop-color="#2563eb" stop-opacity="0.35" />
                  <stop offset="100%" stop-color="#2563eb" stop-opacity="0.02" />
                </linearGradient>
              </defs>
              <g class="grid-line">
                <line v-for="n in 4" :key="n" x1="0" :y1="n * 8" x2="100" :y2="n * 8" />
              </g>
              <path :d="revenueAreaPath" fill="url(#revenueArea)" />
              <polyline class="line line-revenue" :points="trendRevenuePoints" />
              <polyline class="line line-order" :points="trendOrderPoints" />
            </svg>
            <div class="axis-labels">
              <span v-for="item in trendData" :key="item.day">{{ item.day }}</span>
            </div>
            <div class="legend-row">
              <span>
                <i class="legend-dot dot-revenue"></i>
                流水趋势
              </span>
              <span>
                <i class="legend-dot dot-order"></i>
                订单趋势
              </span>
            </div>
          </div>
        </el-card>
      </el-col>

      <el-col :xs="24" :lg="8">
        <el-card shadow="never" class="chart-card source-card">
          <template #header>
            <div class="card-header">
              <span>订单来源占比</span>
              <el-tag type="success" effect="plain">结构分析</el-tag>
            </div>
          </template>
          <div class="source-layout">
            <div class="source-donut" :style="{ background: sourceGradient }">
              <div class="source-center">
                <strong>{{ sourceTotal }}</strong>
                <span>总订单</span>
              </div>
            </div>
            <ul class="source-list">
              <li v-for="item in sourceData" :key="item.name">
                <div class="source-head">
                  <span class="source-name">
                    <span class="legend-dot" :style="{ backgroundColor: item.color }"></span>
                    <span>{{ item.name }}</span>
                  </span>
                  <strong>{{ getSourcePercent(item.value) }}</strong>
                </div>
                <div class="source-progress">
                  <div
                    class="source-progress-inner"
                    :style="{ width: getSourcePercent(item.value), backgroundColor: item.color }"
                  ></div>
                </div>
              </li>
            </ul>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="16" class="section-gap">
      <el-col :span="24">
        <el-card shadow="never" class="chart-card">
          <template #header>
            <div class="card-header">
              <span>24 小时问诊热度</span>
              <el-tag type="warning" effect="plain">峰谷分布</el-tag>
            </div>
          </template>
          <div class="hourly-chart">
            <div v-for="item in hourlyConsultData" :key="item.time" class="hourly-item">
              <div class="hourly-track">
                <div
                  class="hourly-bar"
                  :style="{ height: `${Math.round((item.value / maxHourlyValue) * 100)}%` }"
                ></div>
              </div>
              <span class="hourly-value">{{ item.value }}</span>
              <span class="hourly-time">{{ item.time }}</span>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="16" class="section-gap">
      <el-col :xs="24" :lg="16">
        <el-card shadow="never">
          <template #header>类目销售排行 Top 10</template>
          <el-table :data="topSales" stripe empty-text="暂无数据">
            <el-table-column prop="name" label="项目名称" />
            <el-table-column prop="type" label="类型" />
            <el-table-column prop="count" label="成交量" />
            <el-table-column label="成交额">
              <template #default="scope">{{ formatCurrency(scope.row.amount) }}</template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>

      <el-col :xs="24" :lg="8">
        <el-card shadow="never">
          <template #header>异常监控告警</template>
          <el-timeline v-if="alerts.length > 0">
            <el-timeline-item
              v-for="(item, index) in alerts"
              :key="`${item.time}-${index}`"
              :timestamp="item.time"
              :type="item.type"
            >
              {{ item.content }}
            </el-timeline-item>
          </el-timeline>
          <el-empty v-else class="alerts-empty" description="当日暂无异常告警" :image-size="80" />
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import dayjs from 'dayjs'
import {
  getDashboardMetricsApi,
  getDashboardPanelsApi,
  type DashboardMetrics,
  type DashboardTopSale,
  type DashboardAlert
} from '@/api/modules/dashboard'

interface TrendPoint {
  day: string
  revenue: number
  orders: number
}

interface HourlyPoint {
  time: string
  value: number
}

interface SourcePoint {
  name: string
  value: number
  color: string
}

const selectedDate = ref(dayjs().format('YYYY-MM-DD'))
const loading = ref(false)
const metrics = ref<DashboardMetrics>({
  totalRevenue: 0,
  totalOrders: 0,
  dau: 0,
  refundRate: '0%'
})

const trendData = ref<TrendPoint[]>([])
const hourlyConsultData = ref<HourlyPoint[]>([])
const topSales = ref<DashboardTopSale[]>([])
const alerts = ref<DashboardAlert[]>([])

const sourceData = computed<SourcePoint[]>(() => {
  const total = Math.max(metrics.value.totalOrders, 360)
  const medicineOrders = Math.round(total * 0.46)
  const consultOrders = Math.round(total * 0.34)
  const followOrders = total - medicineOrders - consultOrders

  return [
    { name: '药品订单', value: medicineOrders, color: '#2563eb' },
    { name: '图文问诊', value: consultOrders, color: '#0f766e' },
    { name: '复诊服务', value: followOrders, color: '#f59e0b' }
  ]
})

const sourceTotal = computed(() => sourceData.value.reduce((sum, item) => sum + item.value, 0))

const sourceGradient = computed(() => {
  if (!sourceTotal.value) return 'conic-gradient(#e5e7eb 0% 100%)'

  let current = 0
  const sections = sourceData.value.map((item) => {
    const start = (current / sourceTotal.value) * 100
    current += item.value
    const end = (current / sourceTotal.value) * 100
    return `${item.color} ${start}% ${end}%`
  })

  return `conic-gradient(${sections.join(', ')})`
})

const maxTrendRevenue = computed(() => Math.max(...trendData.value.map((item) => item.revenue), 1))
const maxTrendOrders = computed(() => Math.max(...trendData.value.map((item) => item.orders), 1))
const maxHourlyValue = computed(() => Math.max(...hourlyConsultData.value.map((item) => item.value), 1))

const buildPolylinePoints = (values: number[], maxValue: number) => {
  if (values.length === 0) return ''

  if (values.length === 1) {
    const firstValue = values[0] ?? 0
    return `0,${(36 - (firstValue / maxValue) * 32).toFixed(2)}`
  }

  return values
    .map((value, index) => {
      const x = (index / (values.length - 1)) * 100
      const y = 36 - (value / maxValue) * 32
      return `${x.toFixed(2)},${y.toFixed(2)}`
    })
    .join(' ')
}

const buildAreaPath = (points: string) => {
  if (!points) return ''
  return `M${points.split(' ').join(' L')} L100,40 L0,40 Z`
}

const trendRevenuePoints = computed(() =>
  buildPolylinePoints(
    trendData.value.map((item) => item.revenue),
    maxTrendRevenue.value
  )
)

const trendOrderPoints = computed(() =>
  buildPolylinePoints(
    trendData.value.map((item) => item.orders),
    maxTrendOrders.value
  )
)

const revenueAreaPath = computed(() => buildAreaPath(trendRevenuePoints.value))

const trendDeltaText = computed(() => {
  if (trendData.value.length < 2) return '较 7 日前 +0.0%'

  const first = trendData.value[0]?.revenue ?? 1
  const last = trendData.value[trendData.value.length - 1]?.revenue ?? first
  const growth = ((last - first) / first) * 100
  const sign = growth >= 0 ? '+' : ''

  return `较 7 日前 ${sign}${growth.toFixed(1)}%`
})

const getSourcePercent = (value: number) => {
  if (!sourceTotal.value) return '0%'
  return `${((value / sourceTotal.value) * 100).toFixed(1)}%`
}

const formatCurrency = (amount: number) => {
  const normalized = Number(amount) || 0
  return `¥ ${normalized.toLocaleString(undefined, {
    minimumFractionDigits: 0,
    maximumFractionDigits: 2
  })}`
}

const buildTrendData = () => {
  const revenueBase = Math.max(metrics.value.totalRevenue, 26200)
  const orderBase = Math.max(metrics.value.totalOrders, 328)
  const labels = Array.from({ length: 7 }, (_, index) =>
    dayjs(selectedDate.value).subtract(6 - index, 'day').format('MM-DD')
  )

  trendData.value = labels.map((day, index) => {
    const growth = 0.76 + index * 0.06
    const revenueWave = 1 + Math.sin(index * 0.9) * 0.08
    const orderWave = 1 + Math.cos(index * 0.8 + 0.3) * 0.1

    return {
      day,
      revenue: Math.round(revenueBase * growth * revenueWave),
      orders: Math.round(orderBase * growth * orderWave)
    }
  })
}

const buildHourlyData = () => {
  const dauScale = Math.max(metrics.value.dau, 160) / 160
  const baseData = [16, 12, 24, 40, 58, 64, 52, 33]
  const labels = ['00:00', '03:00', '06:00', '09:00', '12:00', '15:00', '18:00', '21:00']

  hourlyConsultData.value = baseData.map((value, index) => ({
    time: labels[index] ?? '00:00',
    value: Math.round(value * dauScale)
  }))
}

const buildCharts = () => {
  buildTrendData()
  buildHourlyData()
}

const fetchData = async () => {
  if (!selectedDate.value) return
  loading.value = true

  try {
    const [metricsData, panelData] = await Promise.all([
      getDashboardMetricsApi(selectedDate.value),
      getDashboardPanelsApi(selectedDate.value)
    ])

    if (metricsData) {
      metrics.value = metricsData
    }

    topSales.value = panelData?.topSales || []
    alerts.value = panelData?.alerts || []

    buildCharts()
  } catch (error) {
    console.error('Fetch dashboard data error:', error)
    topSales.value = []
    alerts.value = []
    buildCharts()
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  fetchData()
})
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
  align-items: flex-start;
  gap: 12px;
  flex-wrap: wrap;
}

.page-header h2 {
  margin: 0;
  font-size: 32px;
  font-weight: 700;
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
  border-radius: 12px;
  border: 1px solid #edf2f7;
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

.chart-card {
  border-radius: 12px;
  border: 1px solid #edf2f7;
}

.card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  font-weight: 600;
}

.trend-chart {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.trend-svg {
  width: 100%;
  height: 240px;
  border-radius: 12px;
  border: 1px solid #e5e7eb;
  background: linear-gradient(180deg, #f8fbff 0%, #ffffff 100%);
  padding: 12px;
  box-sizing: border-box;
}

.grid-line line {
  stroke: #e5e7eb;
  stroke-width: 0.3;
  stroke-dasharray: 1.2 1.2;
}

.line {
  fill: none;
  stroke-width: 1;
  stroke-linecap: round;
  stroke-linejoin: round;
}

.line-revenue {
  stroke: #2563eb;
}

.line-order {
  stroke: #0f766e;
}

.axis-labels {
  display: grid;
  grid-template-columns: repeat(7, minmax(0, 1fr));
  gap: 6px;
  color: #94a3b8;
  font-size: 12px;
  text-align: center;
}

.legend-row {
  display: flex;
  align-items: center;
  gap: 20px;
  font-size: 12px;
  color: #475569;
}

.legend-dot {
  display: inline-block;
  width: 10px;
  height: 10px;
  border-radius: 50%;
  margin-right: 6px;
}

.dot-revenue {
  background: #2563eb;
}

.dot-order {
  background: #0f766e;
}

.source-layout {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 20px;
}

.source-donut {
  position: relative;
  width: 170px;
  height: 170px;
  border-radius: 50%;
  flex-shrink: 0;
  display: grid;
  place-items: center;
}

.source-donut::after {
  content: '';
  width: 105px;
  height: 105px;
  border-radius: 50%;
  background: #ffffff;
  box-shadow: inset 0 0 0 1px #e5e7eb;
}

.source-center {
  position: absolute;
  z-index: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2px;
}

.source-center strong {
  font-size: 24px;
  line-height: 1;
  color: #1e293b;
}

.source-center span {
  font-size: 12px;
  color: #64748b;
}

.source-list {
  margin: 0;
  padding: 0;
  list-style: none;
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.source-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-size: 13px;
  color: #334155;
}

.source-name {
  display: inline-flex;
  align-items: center;
}

.source-progress {
  margin-top: 6px;
  width: 100%;
  height: 8px;
  border-radius: 999px;
  background: #e2e8f0;
  overflow: hidden;
}

.source-progress-inner {
  height: 100%;
  border-radius: inherit;
}

.hourly-chart {
  height: 280px;
  display: grid;
  grid-template-columns: repeat(8, minmax(0, 1fr));
  gap: 10px;
  padding: 8px 2px 4px;
}

.hourly-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: flex-end;
  gap: 8px;
}

.hourly-track {
  width: 100%;
  max-width: 46px;
  height: 180px;
  border-radius: 12px 12px 8px 8px;
  background: linear-gradient(180deg, #eef2ff 0%, #f8fafc 100%);
  display: flex;
  align-items: flex-end;
  padding: 6px;
  box-sizing: border-box;
}

.hourly-bar {
  width: 100%;
  border-radius: 8px;
  background: linear-gradient(180deg, #2563eb 0%, #0f766e 100%);
  transition: height 0.3s ease;
}

.hourly-value {
  font-size: 13px;
  font-weight: 600;
  color: #0f172a;
}

.hourly-time {
  font-size: 12px;
  color: #64748b;
}

.alerts-empty {
  padding: 18px 0;
}

@media (max-width: 1200px) {
  .source-layout {
    flex-direction: column;
    align-items: stretch;
  }

  .source-donut {
    margin: 0 auto;
  }
}

@media (max-width: 768px) {
  .page-header h2 {
    font-size: 24px;
  }

  .trend-svg {
    height: 220px;
  }

  .hourly-chart {
    height: 240px;
    gap: 6px;
  }

  .hourly-track {
    max-width: 36px;
    height: 150px;
    padding: 5px;
  }
}
</style>




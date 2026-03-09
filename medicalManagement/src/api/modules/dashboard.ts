import request from '@/utils/request'

export interface DashboardMetrics {
  totalRevenue: number
  totalOrders: number
  dau: number
  refundRate: string
}

export interface DashboardTopSale {
  name: string
  type: string
  count: number
  amount: number
}

export interface DashboardAlert {
  time: string
  type: 'primary' | 'success' | 'warning' | 'danger' | 'info'
  content: string
}

export interface DashboardPanels {
  topSales: DashboardTopSale[]
  alerts: DashboardAlert[]
}

/**
 * 获取仪表盘核心指标
 * @param date 查询日期 YYYY-MM-DD
 */
export const getDashboardMetricsApi = (date: string) => {
  return request<DashboardMetrics>({
    url: '/admin/dashboard/metrics',
    method: 'get',
    params: { date }
  })
}

/**
 * 获取仪表盘图二板块数据（Top10 + 告警）
 * @param date 查询日期 YYYY-MM-DD
 */
export const getDashboardPanelsApi = (date: string) => {
  return request<DashboardPanels>({
    url: '/admin/dashboard/panels',
    method: 'get',
    params: { date }
  })
}

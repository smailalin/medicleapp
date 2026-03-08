import request from '@/utils/request'

export interface DashboardMetrics {
  totalRevenue: number
  totalOrders: number
  dau: number
  refundRate: string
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

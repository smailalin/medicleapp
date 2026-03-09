import request from '@/utils/request'

export type StockChangeType = 'IN' | 'OUT'

export interface MedicineStockSummary {
  totalStock: number
  todayIn: number
  todayOut: number
  lowStockCount: number
}

export interface MedicineStockItem {
  id: number
  name: string
  specification: string | null
  manufacturer: string | null
  unit: string | null
  status: number
  stock_quantity: number
  min_stock_threshold: number
  price: number | null
  updated_at: string | null
  has_stock_profile: number
}

export interface MedicineStockRecord {
  id: number
  medicine_id: number
  medicine_name: string
  specification: string | null
  change_type: StockChangeType
  change_quantity: number
  before_stock: number
  after_stock: number
  source_type: string
  biz_no: string | null
  remark: string | null
  operator_admin_id: number | null
  operator_name: string | null
  created_at: string
}

export interface PagedResult<T> {
  total: number
  page: number
  pageSize: number
  rows: T[]
}

export interface StockListParams {
  page?: number
  pageSize?: number
  name?: string
}

export interface StockRecordParams {
  page?: number
  pageSize?: number
  medicineId?: number
  name?: string
  changeType?: StockChangeType
  startDate?: string
  endDate?: string
}

export interface OperateStockPayload {
  medicineId: number
  changeType: StockChangeType
  changeQuantity: number
  sourceType: string
  bizNo?: string
  remark?: string
}

export const getMedicineStockSummaryApi = () => {
  return request<MedicineStockSummary>({
    url: '/admin/medicine-stock/summary',
    method: 'get',
  })
}

export const getMedicineStockListApi = (params: StockListParams) => {
  return request<PagedResult<MedicineStockItem>>({
    url: '/admin/medicine-stock/list',
    method: 'get',
    params,
  })
}

export const getMedicineStockRecordsApi = (params: StockRecordParams) => {
  return request<PagedResult<MedicineStockRecord>>({
    url: '/admin/medicine-stock/records',
    method: 'get',
    params,
  })
}

export const operateMedicineStockApi = (data: OperateStockPayload) => {
  return request({
    url: '/admin/medicine-stock/operate',
    method: 'post',
    data,
  })
}

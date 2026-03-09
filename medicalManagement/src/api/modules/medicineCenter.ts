import request from '@/utils/request'

export interface MedicineCenterSummary {
  onSaleCount: number
  pendingAuditCount: number
  lowStockCount: number
  supplierSyncAbnormalCount: number
}

export interface MedicineCenterItem {
  id: number
  name: string
  specification: string | null
  effect: string
  stock_quantity: number
  min_stock_threshold: number
  status: number
  audit_status: number
  supplier_id: number | null
  supplier_name: string
  updated_at: string | null
}

export interface MedicineCenterPagedResult {
  total: number
  page: number
  pageSize: number
  rows: MedicineCenterItem[]
}

export interface MedicineCenterListParams {
  page?: number
  pageSize?: number
  name?: string
  status?: number
}

export interface UpdateMedicineShelfPayload {
  medicineId: number
  status: 0 | 1
}

export const getMedicineCenterSummaryApi = () => {
  return request<MedicineCenterSummary>({
    url: '/admin/medicine-center/summary',
    method: 'get',
  })
}

export const getMedicineCenterListApi = (params: MedicineCenterListParams) => {
  return request<MedicineCenterPagedResult>({
    url: '/admin/medicine-center/list',
    method: 'get',
    params,
  })
}

export const updateMedicineShelfStatusApi = (data: UpdateMedicineShelfPayload) => {
  return request<{ medicineId: number; medicineName: string; status: number }>({
    url: '/admin/medicine-center/shelf',
    method: 'patch',
    data,
  })
}

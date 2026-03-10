import request from '@/utils/request'
import type { ApiResponse } from '@/utils/request'

export type Gender = 'male' | 'female' | ''
export type AgeGroup = 'adult' | 'child' | 'elder'

export interface BmiRecordPayload {
  height: number
  weight: number
  bmi?: number
  gender?: Gender | null
  ageGroup: AgeGroup
  status?: string
}

export interface BmiRecordItem {
  id: number
  height: number
  weight: number
  bmi: number
  gender: Gender | null
  ageGroup: AgeGroup
  status: string | null
  createdAt: string
}

export function createBmiRecord(data: BmiRecordPayload) {
  return request<ApiResponse>({
    url: '/bmi/records',
    method: 'post',
    data,
  })
}

export function getBmiHistory(limit = 10) {
  return request<ApiResponse<BmiRecordItem[]>>({
    url: '/bmi/records',
    method: 'get',
    params: { limit },
  })
}

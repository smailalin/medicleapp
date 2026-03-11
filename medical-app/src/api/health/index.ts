import request from '@/utils/request'
import type { HealthBasicInfo, VisitRecord, MedicationRecord } from '@/types/health'

// Basic Info
export const getHealthBasicInfoApi = (patient_id: number) => {
  return request.get<HealthBasicInfo>(`/health/basic/${patient_id}`)
}

export const saveHealthBasicInfoApi = (data: HealthBasicInfo) => {
  return request.post('/health/basic/save', data)
}

// Visit Records
export const getVisitRecordsApi = (patient_id: number) => {
  return request.get<VisitRecord[]>(`/health/visit/${patient_id}`)
}

export const addVisitRecordApi = (data: VisitRecord) => {
  return request.post('/health/visit/add', data)
}

// Medication Records
export const getMedicationRecordsApi = (patient_id: number) => {
  return request.get<MedicationRecord[]>(`/health/medication/${patient_id}`)
}

export const addMedicationRecordApi = (data: MedicationRecord) => {
  return request.post('/health/medication/add', data)
}

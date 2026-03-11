export type HealthBasicInfo = {
  id?: number
  patient_id: number
  height?: number
  weight?: number
  blood_type?: string
  allergy_history?: string
  past_medical_history?: string
  family_history?: string
  surgery_history?: string
  blood_pressure_sys?: number
  blood_pressure_dia?: number
  blood_sugar_fasting?: number
  bmi?: number
  bmi_status?: string
  bmi_tag?: 'blue' | 'green' | 'red'
  bp_status?: string
  bp_tag?: 'green' | 'red'
  bs_status?: string
  bs_tag?: 'green' | 'red'
  created_at?: string
  updated_at?: string
}

export type VisitRecord = {
  id?: number
  patient_id: number
  hospital: string
  department: string
  doctor: string
  diagnosis: string
  chief_complaint: string
  visit_date: string
}

export type MedicationRecord = {
  id?: number
  patient_id: number
  drug_name: string
  dosage: string
  usage_method: string
  start_time: string
  end_time: string
  adverse_reactions: string
}

<template>
  <div class="health-record-page">
    <cp-nav-bar title="健康档案" />

    <!-- 患者选择器 -->
    <div class="patient-selector" v-if="userFamilyFiles.length > 0">
      <div
        v-for="item in userFamilyFiles"
        :key="item.id"
        class="patient-item"
        :class="{ active: activePatientId === Number(item.id) }"
        @click="selectPatient(item.id)"
      >
        {{ item.real_name }}
      </div>
    </div>

    <div class="page-body" v-if="activePatientId">
      <!-- 1. 基本信息概览卡片 -->
      <section class="record-card basic-info-card">
        <div class="card-header">
          <h3>基本信息维护</h3>
          <van-button size="small" plain round type="primary" @click="showEditBasic = true">
            编辑
          </van-button>
        </div>

        <div class="info-grid">
          <div class="info-item">
            <span class="label">身高</span>
            <span class="value">{{ basicInfo.height || '--' }} <small>cm</small></span>
          </div>
          <div class="info-item">
            <span class="label">体重</span>
            <span class="value">{{ basicInfo.weight || '--' }} <small>kg</small></span>
          </div>
          <div class="info-item">
            <span class="label">血型</span>
            <span class="value">{{ basicInfo.blood_type || '--' }}</span>
          </div>
          <div class="info-item bmi-item">
            <span class="label">BMI 指数</span>
            <div class="value-wrap">
              <span class="value" :class="{ 'text-red': basicInfo.bmi_tag === 'red' }">
                {{ basicInfo.bmi || '--' }}
              </span>
              <van-tag v-if="basicInfo.bmi_status" :type="basicInfo.bmi_tag === 'red' ? 'danger' : 'primary'" round>
                {{ basicInfo.bmi_status }}
              </van-tag>
            </div>
          </div>
        </div>

        <div class="alert-section" v-if="basicInfo.bp_status || basicInfo.bs_status">
          <div class="alert-item" v-if="basicInfo.bp_status">
            <van-icon name="warning-o" :class="{ 'icon-red': basicInfo.bp_tag === 'red' }" />
            <span>血压: {{ basicInfo.blood_pressure_sys }}/{{ basicInfo.blood_pressure_dia }} mmHg</span>
            <van-tag :type="basicInfo.bp_tag === 'red' ? 'danger' : 'success'" plain>{{ basicInfo.bp_status }}</van-tag>
          </div>
          <div class="alert-item" v-if="basicInfo.bs_status">
            <van-icon name="warning-o" :class="{ 'icon-red': basicInfo.bs_tag === 'red' }" />
            <span>空腹血糖: {{ basicInfo.blood_sugar_fasting }} mmol/L</span>
            <van-tag :type="basicInfo.bs_tag === 'red' ? 'danger' : 'success'" plain>{{ basicInfo.bs_status }}</van-tag>
          </div>
        </div>

        <div class="history-details">
          <van-cell title="过敏史" :label="basicInfo.allergy_history || '无'" />
          <van-cell title="既往病史" :label="basicInfo.past_medical_history || '无'" />
          <van-cell title="家族病史" :label="basicInfo.family_history || '无'" />
          <van-cell title="手术史" :label="basicInfo.surgery_history || '无'" />
        </div>
      </section>

      <!-- 2. 既往记录 Tabs -->
      <van-tabs v-model:active="activeTab" sticky offset-top="46px">
        <van-tab title="就诊记录">
          <div class="list-container">
            <div class="list-header">
              <van-button icon="plus" type="primary" size="small" round @click="showAddVisit = true">
                添加记录
              </van-button>
            </div>
            <van-empty v-if="visitRecords.length === 0" description="暂无就诊记录" />
            <div v-else class="record-list">
              <div v-for="item in visitRecords" :key="item.id" class="record-item" @click="viewVisit(item)">
                <div class="item-head">
                  <span class="date">{{ item.visit_date }}</span>
                  <span class="hospital">{{ item.hospital }}</span>
                </div>
                <div class="item-body">
                  <div class="dept">{{ item.department }} · {{ item.doctor }}</div>
                  <div class="diagnosis van-ellipsis">诊断：{{ item.diagnosis }}</div>
                </div>
              </div>
            </div>
          </div>
        </van-tab>

        <van-tab title="用药记录">
          <div class="list-container">
            <div class="list-header">
              <van-button icon="plus" type="primary" size="small" round @click="showAddMed = true">
                添加记录
              </van-button>
            </div>
            <van-empty v-if="medicationRecords.length === 0" description="暂无用药记录" />
            <div v-else class="record-list">
              <div v-for="item in medicationRecords" :key="item.id" class="record-item" @click="viewMed(item)">
                <div class="item-head">
                  <span class="date">{{ item.start_time }} ~ {{ item.end_time || '至今' }}</span>
                </div>
                <div class="item-body">
                  <div class="drug-name">{{ item.drug_name }}</div>
                  <div class="usage">{{ item.dosage }} · {{ item.usage_method }}</div>
                </div>
              </div>
            </div>
          </div>
        </van-tab>
      </van-tabs>
    </div>

    <!-- 弹窗：编辑基本信息 -->
    <van-popup v-model:show="showEditBasic" position="bottom" round :style="{ height: '80%' }">
      <div class="popup-header">
        <h3>修改基本信息</h3>
        <van-icon name="cross" @click="showEditBasic = false" />
      </div>
      <van-form @submit="onSaveBasic">
        <van-cell-group inset>
          <van-field v-model="basicForm.height" label="身高" placeholder="单位 cm" type="number" />
          <van-field v-model="basicForm.weight" label="体重" placeholder="单位 kg" type="number" />
          <van-field v-model="basicForm.blood_type" label="血型" placeholder="如 A, B, AB, O" />
          <van-field v-model="basicForm.blood_pressure_sys" label="收缩压" placeholder="单位 mmHg" type="digit" />
          <van-field v-model="basicForm.blood_pressure_dia" label="舒张压" placeholder="单位 mmHg" type="digit" />
          <van-field v-model="basicForm.blood_sugar_fasting" label="空腹血糖" placeholder="单位 mmol/L" type="number" />
          <van-field v-model="basicForm.allergy_history" label="过敏史" type="textarea" rows="2" placeholder="无过敏史请填无" />
          <van-field v-model="basicForm.past_medical_history" label="既往病史" type="textarea" rows="2" placeholder="无请填无" />
          <van-field v-model="basicForm.family_history" label="家族病史" type="textarea" rows="2" placeholder="无请填无" />
          <van-field v-model="basicForm.surgery_history" label="手术史" type="textarea" rows="2" placeholder="无请填无" />
        </van-cell-group>
        <div style="margin: 16px;">
          <van-button round block type="primary" native-type="submit">保存</van-button>
        </div>
      </van-form>
    </van-popup>

    <!-- 弹窗：添加就诊记录 -->
    <van-popup v-model:show="showAddVisit" position="bottom" round :style="{ height: '70%' }">
      <div class="popup-header">
        <h3>添加就诊记录</h3>
        <van-icon name="cross" @click="showAddVisit = false" />
      </div>
      <van-form @submit="onAddVisit">
        <van-cell-group inset>
          <van-field v-model="visitForm.hospital" label="医院" placeholder="请输入医院名称" required />
          <van-field v-model="visitForm.department" label="科室" placeholder="请输入科室" required />
          <van-field v-model="visitForm.doctor" label="医生" placeholder="请输入医生姓名" />
          <van-field v-model="visitForm.visit_date" label="就诊日期" placeholder="YYYY-MM-DD" required @click="showDatePicker = true" readonly />
          <van-field v-model="visitForm.chief_complaint" label="主诉" type="textarea" rows="2" placeholder="请输入主诉" required />
          <van-field v-model="visitForm.diagnosis" label="诊断" type="textarea" rows="2" placeholder="请输入诊断结果" required />
        </van-cell-group>
        <div style="margin: 16px;">
          <van-button round block type="primary" native-type="submit">提交</van-button>
        </div>
      </van-form>
    </van-popup>

    <!-- 弹窗：添加用药记录 -->
    <van-popup v-model:show="showAddMed" position="bottom" round :style="{ height: '70%' }">
      <div class="popup-header">
        <h3>添加用药记录</h3>
        <van-icon name="cross" @click="showAddMed = false" />
      </div>
      <van-form @submit="onAddMed">
        <van-cell-group inset>
          <van-field v-model="medForm.drug_name" label="药品名称" placeholder="请输入药品名称" required />
          <van-field v-model="medForm.dosage" label="剂量" placeholder="如 1片/次" required />
          <van-field v-model="medForm.usage_method" label="用法" placeholder="如 每日三次，饭后" required />
          <van-field v-model="medForm.start_time" label="开始时间" placeholder="YYYY-MM-DD" required @click="showStartPicker = true" readonly />
          <van-field v-model="medForm.end_time" label="结束时间" placeholder="YYYY-MM-DD (选填)" @click="showEndPicker = true" readonly />
          <van-field v-model="medForm.adverse_reactions" label="不良反应" type="textarea" rows="2" placeholder="如有请填写" />
        </van-cell-group>
        <div style="margin: 16px;">
          <van-button round block type="primary" native-type="submit">提交</van-button>
        </div>
      </van-form>
    </van-popup>

    <!-- 详情弹窗 -->
    <van-dialog v-model:show="showDetail" :title="detailTitle" show-cancel-button :show-confirm-button="false" cancel-button-text="关闭">
      <div class="detail-content">
        <div v-for="(val, key) in detailData" :key="key" class="detail-row">
          <span class="label">{{ key }}:</span>
          <span class="value">{{ val }}</span>
        </div>
      </div>
    </van-dialog>

    <!-- 日期选择器 -->
    <van-calendar v-model:show="showDatePicker" @confirm="onConfirmDate" :min-date="minDate" :max-date="maxDate" />
    <van-calendar v-model:show="showStartPicker" @confirm="onConfirmStartDate" :min-date="minDate" :max-date="maxDate" />
    <van-calendar v-model:show="showEndPicker" @confirm="onConfirmEndDate" :min-date="minDate" :max-date="maxDate" />
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useUserStore } from '@/stores'
import { showToast, showLoadingToast } from 'vant'
import {
  getHealthBasicInfoApi, saveHealthBasicInfoApi,
  getVisitRecordsApi, addVisitRecordApi,
  getMedicationRecordsApi, addMedicationRecordApi
} from '@/api/health'
import type { HealthBasicInfo, VisitRecord, MedicationRecord } from '@/types/health'

const userStore = useUserStore()
const userFamilyFiles = computed(() => userStore.userFamilyFiles)
const activePatientId = ref<number | null>(null)

const basicInfo = ref<HealthBasicInfo>({ patient_id: 0 })
const visitRecords = ref<VisitRecord[]>([])
const medicationRecords = ref<MedicationRecord[]>([])

const activeTab = ref(0)
const showEditBasic = ref(false)
const showAddVisit = ref(false)
const showAddMed = ref(false)
const showDetail = ref(false)
const detailTitle = ref('')
const detailData = ref<any>({})

const basicForm = ref<any>({})
const visitForm = ref<any>({})
const medForm = ref<any>({})

// 日期选择相关
const showDatePicker = ref(false)
const showStartPicker = ref(false)
const showEndPicker = ref(false)
const minDate = new Date(1900, 0, 1)
const maxDate = new Date()

const formatDate = (date: Date) => {
  return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`
}

const onConfirmDate = (date: Date) => {
  visitForm.value.visit_date = formatDate(date)
  showDatePicker.value = false
}
const onConfirmStartDate = (date: Date) => {
  medForm.value.start_time = formatDate(date)
  showStartPicker.value = false
}
const onConfirmEndDate = (date: Date) => {
  medForm.value.end_time = formatDate(date)
  showEndPicker.value = false
}

onMounted(async () => {
  await userStore.getFamilyFiles()
  if (userFamilyFiles.value.length > 0) {
    selectPatient(Number(userFamilyFiles.value[0].id))
  }
})

const selectPatient = (id: any) => {
  activePatientId.value = Number(id)
  fetchData()
}

const fetchData = async () => {
  if (!activePatientId.value) return
  const id = activePatientId.value

  const loading = showLoadingToast({ message: '加载中...', forbidClick: true })
  try {
    const [basic, visits, meds] = await Promise.all([
      getHealthBasicInfoApi(id),
      getVisitRecordsApi(id),
      getMedicationRecordsApi(id)
    ])

    basicInfo.value = basic.data || { patient_id: id }
    visitRecords.value = visits.data
    medicationRecords.value = meds.data

    // Init forms
    basicForm.value = { ...basicInfo.value }
    visitForm.value = { patient_id: id }
    medForm.value = { patient_id: id }
  } catch {
    showToast('数据加载失败')
  } finally {
    loading.close()
  }
}

const onSaveBasic = async () => {
  try {
    await saveHealthBasicInfoApi(basicForm.value)
    showToast('保存成功')
    showEditBasic.value = false
    fetchData()
  } catch {
    showToast('保存失败')
  }
}

const onAddVisit = async () => {
  try {
    await addVisitRecordApi(visitForm.value)
    showToast('添加成功')
    showAddVisit.value = false
    fetchData()
  } catch {
    showToast('添加失败')
  }
}

const onAddMed = async () => {
  try {
    await addMedicationRecordApi(medForm.value)
    showToast('添加成功')
    showAddMed.value = false
    fetchData()
  } catch {
    showToast('添加失败')
  }
}

const viewVisit = (item: VisitRecord) => {
  detailTitle.value = '就诊详情'
  detailData.value = {
    '就诊日期': item.visit_date,
    '医院': item.hospital,
    '科室': item.department,
    '医生': item.doctor,
    '主诉': item.chief_complaint,
    '诊断': item.diagnosis
  }
  showDetail.value = true
}

const viewMed = (item: MedicationRecord) => {
  detailTitle.value = '用药详情'
  detailData.value = {
    '药品名称': item.drug_name,
    '剂量': item.dosage,
    '用法': item.usage_method,
    '开始时间': item.start_time,
    '结束时间': item.end_time || '至今',
    '不良反应': item.adverse_reactions || '无'
  }
  showDetail.value = true
}
</script>

<style scoped lang="less">
.health-record-page {
  min-height: 100vh;
  background-color: #f6f7f9;
}

.patient-selector {
  display: flex;
  overflow-x: auto;
  padding: 12px 16px;
  background: #fff;
  gap: 12px;
  &::-webkit-scrollbar { display: none; }

  .patient-item {
    padding: 6px 16px;
    background: #f0f2f5;
    border-radius: 20px;
    font-size: 14px;
    white-space: nowrap;
    color: #666;
    &.active {
      background: #e1f5f2;
      color: #16c2a3;
      font-weight: 600;
    }
  }
}

.page-body {
  padding: 12px;
}

.record-card {
  background: #fff;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.04);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
  h3 { margin: 0; font-size: 16px; font-weight: 600; }
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 16px;
  margin-bottom: 16px;

  .info-item {
    display: flex;
    flex-direction: column;
    .label { font-size: 12px; color: #999; margin-bottom: 4px; }
    .value { font-size: 16px; font-weight: 500; color: #333; }
    small { font-size: 12px; font-weight: normal; color: #999; }
  }

  .bmi-item {
    .value-wrap {
      display: flex;
      align-items: center;
      gap: 8px;
    }
  }
}

.text-red { color: #ff4d4f !important; }
.icon-red { color: #ff4d4f; }

.alert-section {
  background: #fff1f0;
  border: 1px solid #ffa39e;
  border-radius: 8px;
  padding: 10px;
  margin-bottom: 16px;

  .alert-item {
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 13px;
    color: #333;
    &:not(:last-child) { margin-bottom: 6px; }
    .van-icon { font-size: 16px; }
  }
}

.history-details {
  :deep(.van-cell) {
    padding: 10px 0;
    &::after { left: 0; right: 0; }
  }
}

.list-container {
  padding: 12px;
}

.list-header {
  display: flex;
  justify-content: flex-end;
  margin-bottom: 12px;
}

.record-list {
  .record-item {
    background: #fff;
    border-radius: 8px;
    padding: 12px;
    margin-bottom: 10px;
    .item-head {
      display: flex;
      justify-content: space-between;
      margin-bottom: 8px;
      .date { font-size: 12px; color: #999; }
      .hospital { font-size: 12px; color: #16c2a3; font-weight: 500; }
    }
    .item-body {
      .dept { font-size: 14px; font-weight: 500; color: #333; margin-bottom: 4px; }
      .diagnosis, .drug-name { font-size: 13px; color: #666; }
      .usage { font-size: 12px; color: #999; margin-top: 4px; }
    }
  }
}

.popup-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px;
  border-bottom: 1px solid #f0f0f0;
  h3 { margin: 0; font-size: 16px; }
}

.detail-content {
  padding: 16px;
  .detail-row {
    margin-bottom: 12px;
    display: flex;
    .label { color: #999; width: 80px; flex-shrink: 0; font-size: 14px; }
    .value { color: #333; font-size: 14px; line-height: 1.4; }
  }
}
</style>

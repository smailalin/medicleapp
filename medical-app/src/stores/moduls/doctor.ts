import { defineStore } from 'pinia'
import type { DoctorList } from '@/types/doctor'
import { ref } from 'vue'
// 引入患者信息类型
import type { patientInfoType } from '@/types/doctor'
import type { userFamilyFiles } from '@/types/user'
// 获取推荐关注医生列表 引入关注api
import { getRecommendDoctors, followDoctor } from '@/api/doctor'
export const useDoctorStore = defineStore(
  'doctor',
  () => {
    // 推荐关注的医生列表
    const doctorList = ref<DoctorList[]>([])
    // 获取推荐关注的医生列表
    const getDoctors = async () => {
      const res = await getRecommendDoctors()
      console.log(res)
      doctorList.value = res.data
    }
    // 关注医生接口
    const addfollowDoctor = async (id: string) => {
      const res = await followDoctor(id)

      // 根据返回结果更新本地医生列表的关注状态
      if (res.code === 200) {
        const doctor = doctorList.value.find((item) => item.user_id === id)
        if (doctor) {
          doctor.isFollowing = res.data.isFollowing
        }
      }
    }

    // 患者病情信息
    const patientInfo = ref({} as patientInfoType)

    // 选中患者信息
    const currentUserinfo = ref({} as userFamilyFiles)

    // 获取患者病情信息
    const setPatientInfo = async (info: any) => {
      patientInfo.value = info
    }

    const setcurrentUserinfo = async (data: any) => {
      // 创建数据副本，避免修改原始 store 数据
      const userCopy = { ...data }
      currentUserinfo.value = userCopy
    }
    const inquiryCategory = ref()
    // 设置选择问诊医生的值
    const setInquiryCategory = (category: number) => {
      inquiryCategory.value = category
    }

    // 支付成功清空所有的缓存
    const deleteAllCache = () => {
      patientInfo.value = {}
      currentUserinfo.value = {}
      inquiryCategory.value = undefined
    }

    return {
      doctorList,
      getDoctors,
      addfollowDoctor,
      patientInfo,
      setPatientInfo,
      inquiryCategory,
      setInquiryCategory,
      currentUserinfo,
      setcurrentUserinfo,
      deleteAllCache,
    }
  },
  {
    persist: {
      // 使用更具描述性的键名
      key: 'medical-app-doctor',
    },
  },
)

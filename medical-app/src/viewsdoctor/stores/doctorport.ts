import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { DoctorWaitingUser, DoctorAcceptedSession } from '@/types/doctor'
import {
  getDoctorConsultList,
  getAcceptSessions,
  acceptSession as acceptSessionApi,
} from '@/viewsdoctor/api/doctorport'

export const useDoctorPortStore = defineStore(
  'doctorport',
  () => {
    const waitingUsers = ref<DoctorWaitingUser[]>([])
    const acceptedSessions = ref<DoctorAcceptedSession[]>([])

    const hasWaitingUsers = computed(() => waitingUsers.value.length > 0)
    const hasAcceptedSessions = computed(() => acceptedSessions.value.length > 0)

    const fetchWaitingUsers = async () => {
      const res = await getDoctorConsultList()
      waitingUsers.value = Array.isArray(res.data) ? res.data : []
    }

    const fetchAcceptedSessions = async () => {
      const res = await getAcceptSessions()
      console.log(res)
      acceptedSessions.value = Array.isArray(res.data) ? res.data : []
    }

    const acceptSession = async (order_no: string) => {
      const res = await acceptSessionApi(order_no)
      await fetchWaitingUsers()
      await fetchAcceptedSessions()
      return res
    }

    return {
      waitingUsers,
      acceptedSessions,
      hasWaitingUsers,
      hasAcceptedSessions,
      fetchWaitingUsers,
      fetchAcceptedSessions,
      acceptSession,
    }
  },
  {
    persist: {
      key: 'medical-app-doctorport',
      pick: ['waitingUsers', 'acceptedSessions'],
    },
  },
)

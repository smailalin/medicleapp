import { getHistory } from '@/api/ai'
import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useAiStore = defineStore(
  'ai',
  () => {
    const sessionList = ref([])

    const fetchHistory = async () => {
      const res = await getHistory()
      console.log(res)
      sessionList.value = res.data
    }

    return {
      sessionList,
      fetchHistory,
    }
  },
  {
    persist: {
      // 使用更具描述性的键名
      key: 'medical-app-ai',
    },
  },
)

import { defineStore } from 'pinia'
import { ref } from 'vue'
import { getUserSessions } from '@/api/room'

export const useRoomStore = defineStore(
  'room',
  () => {
    const roomList = ref<any[]>([])

    // 获取个人咨询列表
    const getRoomList = async () => {
      const res = await getUserSessions()
      roomList.value = res.data
      console.log(res)
    }

    // 更新某个房间的状态
    const updateRoomStatus = (orderNo: string, status: string) => {
      const room = roomList.value.find((item) => item.order_no === orderNo)
      if (room) {
        room.status = status
      }
    }

    return {
      roomList,
      getRoomList,
      updateRoomStatus,
    }
  },
  {
    persist: {
      key: 'medical-app-room',
    },
  },
)

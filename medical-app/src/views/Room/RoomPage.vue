<template>
  <div class="room-page">
    <cp-nav-bar :htitle="htitle"></cp-nav-bar>
    <room-status v-if="currentOrder" :order="currentOrder"></room-status>

    <!-- 可滚动的聊天内容区域 -->
    <div class="chat-body">
      <room-message
        ref="roomMessageRef"
        v-if="currentOrder"
        :order="currentOrder"
        :messageList="messageList"
      ></room-message>
    </div>

    <room-action
      v-if="currentOrder"
      :order="currentOrder"
      @send-message="onSendMessage"
    ></room-action>
  </div>
</template>

<script setup lang="ts">
import RoomStatus from './components/RoomStatus.vue'
import RoomAction from './components/RoomAction.vue'
import RoomMessage from './components/RoomMessage.vue'
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { getconsultationinfo, getChatMessages } from '@/api/room'
import { useUserStore } from '@/stores'
import { on, emit, off } from '@/utils/socket'
import { onUnmounted } from 'vue'
const route = useRoute()
const userStore = useUserStore()
const roomMessageRef = ref<any>()

const currentOrder = ref<any>({
  session_id: (route.query.id || '') as string,
  order_no: (route.query.order_no || route.query.orderId || '') as string,
  status: '',
})
const messageList = ref<any[]>([])

const fetchOrderInfo = async () => {
  if (!currentOrder.value.order_no) return

  try {
    const res = (await getconsultationinfo(
      currentOrder.value.order_no,
      userStore.userInfo?.user_id,
    )) as any
    console.log('问诊详情返回:', res)
    if (res.code === 200 && res.data) {
      currentOrder.value = {
        ...currentOrder.value,
        ...res.data,
      }
      if ((res.data as any).doctor_name) {
        htitle.value = (res.data as any).doctor_name
      }

      if ((res.data as any).session_id) {
        const session = await getChatMessages((res.data as any).session_id)
        console.log('消息返回:', session)
        // 获取消息数据
        let messages = (session.data as any) || []
        // 对消息数据按照时间戳进行从小到大排序，解决聊天时间显示顺序错误问题
        messages.sort((a: any, b: any) => {
          const timeA = new Date(a.created_at || a.time).getTime()
          const timeB = new Date(b.created_at || b.time).getTime()
          return timeA - timeB
        })
        messageList.value = messages
      }
    }
  } catch (error) {
    console.error('获取信息失败:', error)
  }
}

onMounted(async () => {
  // 1. 立即加入房间，确保不漏掉任何实时消息
  if (currentOrder.value.order_no) {
    const room = String(currentOrder.value.order_no).trim()
    emit('joinChat', room)
    console.log('[Socket] 患者端立即尝试加入房间:', room)
  }

  // 2. 然后获取历史记录和订单信息
  await fetchOrderInfo()

  // 监听新消息
  on('receiveMessage', (msg: any) => {
    console.log('收到实时消息:', msg)
    // 避免重复推送
    const isDuplicate = messageList.value.some(m => (m.message_id || m.id) === (msg.message_id || msg.id))
    if (!isDuplicate) {
      messageList.value.push(msg)
    }
  })
})

const onSendMessage = (msg: any) => {
  if (!msg) return
  // 立即推送到本地列表，实现即时显示
  // 对于自己发送的消息，通过 API 返回的结果通常带有 message_id，而 Socket 也会广播同一条消息
  // 我们通过 message_id 进行去重
  const id = msg.message_id || msg.id
  if (!id) {
    messageList.value.push(msg)
    return
  }

  const isDuplicate = messageList.value.some(m => (m.message_id || m.id) === id)
  if (!isDuplicate) {
    messageList.value.push(msg)
  }
}

onUnmounted(() => {
  off('receiveMessage')
})
const htitle = ref('问诊室')
</script>

<style lang="less" scoped>
.room-page {
  height: 100vh;
  background-color: var(--cp-bg);
  padding-top: 46px;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
}

.chat-body {
  flex: 1;
  overflow-y: auto;
  padding: 0 10px 80px;
  margin-top: 44px;
}
</style>

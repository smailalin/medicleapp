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
      @send-message="roomMessageRef?.getMessages()"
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
const messageList = ref([])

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
        messageList.value = (session.data as any) || []
      }
    }
  } catch (error) {
    console.error('获取信息失败:', error)
  }
}

onMounted(async () => {
  await fetchOrderInfo()
  // 加入房间
  if (currentOrder.value.order_no) {
    emit('joinChat', currentOrder.value.order_no)
  }

  // 监听新消息
  on('receiveMessage', (msg: any) => {
    console.log('收到实时消息:', msg)
    // 根据具体后端结构 push，通常后端返回的是一个消息对象
    messageList.value.push(msg as never)
  })
})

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

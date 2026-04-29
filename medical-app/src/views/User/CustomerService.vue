<template>
  <div class="customer-service">
    <cp-nav-bar htitle="人工客服" />

    <div class="chat-container" ref="chatContainerRef">
      <div class="msg-list">
        <div v-if="currentTicket && currentTicket.status === '待处理'" class="waiting-notice">
          <van-notice-bar
            left-icon="info-o"
            background="#fff7cc"
            color="#ed6a0c"
          >
            等待人工客服接入中，请耐心等待...
          </van-notice-bar>
        </div>

        <div v-if="currentTicket && currentTicket.status === '处理中'" class="connected-notice">
          <van-notice-bar
            left-icon="success"
            background="#e8f7e8"
            color="#07c160"
          >
            客服已接入，您可以开始咨询
          </van-notice-bar>
        </div>



        <div 
          v-for="msg in messages" 
          :key="msg.id" 
          class="msg-item"
          :class="msg.sender_type === 'USER' ? 'user' : 'service'"
        >
          <van-image 
            v-if="msg.sender_type !== 'USER'" 
            round 
            width="40" 
            height="40" 
            :src="kefuAvatar" 
          />
          <div class="content">
            {{ msg.content }}
          </div>
          <van-image 
            v-if="msg.sender_type === 'USER'" 
            round 
            width="40" 
            height="40" 
            :src="userStore.userInfo?.avatar || '/images/user.jpg'" 
          />
        </div>

        <div v-if="messages.length === 0 && !currentTicket" class="empty-state">
          <van-empty description="暂无消息记录" />
        </div>
      </div>
    </div>

    <div class="input-area">
      <div v-if="!currentTicket" class="apply-btn-wrap">
        <van-button block type="primary" round @click="handleApplyHuman" :loading="applying">
          转人工客服
        </van-button>
      </div>

      <div v-else-if="currentTicket.status === '待处理'" class="waiting-input">
        <van-field
          v-model="inputText"
          placeholder="等待客服接入后可发送消息..."
          :border="false"
          disabled
        >
          <template #extra>
            <van-button size="small" type="primary" class="send-btn" disabled>发送</van-button>
          </template>
        </van-field>
        <div class="waiting-tip">
          <van-icon name="clock-o" /> 等待人工客服接入中...
        </div>
      </div>

      <van-field
        v-else-if="currentTicket.status === '处理中'"
        v-model="inputText"
        placeholder="请输入您要咨询的问题..."
        :border="false"
        @keyup.enter="handleSend"
      >
        <template #extra>
          <van-button
            size="small"
            type="primary"
            class="send-btn"
            @click="handleSend"
            :disabled="!inputText.trim() || sending"
            :loading="sending"
          >发送</van-button>
        </template>
      </van-field>

      <div v-else class="ended-tip">
        <van-icon name="passed" /> 本次会话已结束
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, nextTick } from 'vue'
import { useUserStore } from '@/stores'
import { showToast, showLoadingToast, closeToast } from 'vant'
import { io, Socket } from 'socket.io-client'
import {
  createTicketApi,
  getCurrentTicketApi,
  getTicketMessagesApi,
  sendTicketMessageApi,
  type Ticket,
  type TicketMessage
} from '@/api/customerService'
import { connect, on, off, emit } from '@/utils/socket'
import kefuAvatar from '@/assets/kefu.png'

const userStore = useUserStore()
const inputText = ref('')
const currentTicket = ref<Ticket | null>(null)
const messages = ref<TicketMessage[]>([])
const applying = ref(false)
const sending = ref(false)
const chatContainerRef = ref<HTMLElement | null>(null)

const scrollToBottom = () => {
  nextTick(() => {
    if (chatContainerRef.value) {
      chatContainerRef.value.scrollTop = chatContainerRef.value.scrollHeight
    }
  })
}

const fetchMessages = async () => {
  if (!currentTicket.value || !currentTicket.value.id) {
    console.error('Invalid ticket or ticket ID:', currentTicket.value)
    return
  }
  try {
    const response = await getTicketMessagesApi({ ticketId: currentTicket.value.id })
    const data = response?.data
    if (data) {
      messages.value = data as TicketMessage[]
      scrollToBottom()
    }
  } catch (err) {
    console.error('Fetch messages error:', err)
  }
}

const checkCurrentTicket = async () => {
  showLoadingToast({ message: '加载中...', forbidClick: true, duration: 0 })
  try {
    const response = await getCurrentTicketApi()
    const data = response?.data
    if (data) {
      currentTicket.value = data as Ticket
      await fetchMessages()
      // 如果工单已接入但无客服消息，显示欢迎语
      if (currentTicket.value.status === '处理中' && !messages.value.some(m => m.sender_type !== 'USER')) {
        const welcomeMsg: TicketMessage = {
          id: `welcome_${Date.now()}`,
          ticket_id: currentTicket.value.id,
          sender_id: 0,
          sender_type: 'SERVICE',
          content: '你好，请问有什么可以帮您的？',
          created_at: new Date().toISOString()
        }
        messages.value.push(welcomeMsg)
      }
      joinTicketRoom()
    }
  } catch (err) {
    console.error('Check current ticket error:', err)
  } finally {
    closeToast()
  }
}

const handleApplyHuman = async () => {
  if (applying.value) return
  applying.value = true
  
  try {
    const response = await createTicketApi({
      type: '咨询',
      title: '用户咨询',
      content: '您好，我需要人工客服帮助'
    })
    const data = response?.data
    if (data) {
      currentTicket.value = data as Ticket
      showToast('已提交申请，请等待客服接入')
      joinTicketRoom()
    }
  } catch (err: any) {
    console.error('Apply human service error:', err)
    showToast(err.message || '申请失败')
  } finally {
    applying.value = false
  }
}

const joinTicketRoom = () => {
  if (!currentTicket.value) return
  
  connect()
  
  const roomName = `ticket_${currentTicket.value.id}`
  emit('joinChat', roomName)
  
  on('receiveTicketMessage', (msg: any) => {
    if (msg.ticketId === currentTicket.value?.id || msg.ticket_id === currentTicket.value?.id) {
      const newMsg: TicketMessage = {
        id: msg.id || Date.now(),
        ticket_id: msg.ticketId || msg.ticket_id,
        sender_id: msg.sender_id,
        sender_type: msg.sender_type,
        content: msg.content,
        created_at: msg.created_at
      }
      
      const exists = messages.value.some(m => m.id === newMsg.id)
      if (!exists) {
        messages.value.push(newMsg)
        scrollToBottom()
      }
    }
  })

  on('ticketAccessed', (data: any) => {
    if (data.ticketId === currentTicket.value?.id && currentTicket.value) {
      currentTicket.value.status = '处理中'
      // 插入客服欢迎消息
      const welcomeMsg: TicketMessage = {
        id: `welcome_${Date.now()}`,
        ticket_id: currentTicket.value.id,
        sender_id: 0,
        sender_type: 'SERVICE',
        content: '你好，请问有什么可以帮您的？',
        created_at: new Date().toISOString()
      }
      messages.value.push(welcomeMsg)
      scrollToBottom()
      showToast('客服已接入，您可以开始咨询')
    }
  })

  on('ticketResolved', (data: any) => {
    if (data.ticketId === currentTicket.value?.id && currentTicket.value) {
      currentTicket.value.status = '已解决'
      showToast('本次会话已结束')
    }
  })
}

const handleSend = async () => {
  if (!inputText.value.trim() || !currentTicket.value || sending.value) return

  if (currentTicket.value.status !== '处理中') {
    showToast('客服尚未接入，请等待人工客服接入')
    return
  }

  const content = inputText.value.trim()
  inputText.value = ''
  sending.value = true

  try {
    await sendTicketMessageApi({
      ticketId: currentTicket.value.id,
      content
    })
  } catch (err: any) {
    console.error('Send message error:', err)
    showToast(err.message || '发送失败')
    inputText.value = content
  } finally {
    sending.value = false
  }
}

onMounted(() => {
  checkCurrentTicket()
})

onUnmounted(() => {
  if (currentTicket.value) {
    const roomName = `ticket_${currentTicket.value.id}`
    emit('leaveRoom', roomName)
  }
  off('receiveTicketMessage')
  off('ticketAccessed')
  off('ticketResolved')
})

defineOptions({
  name: 'CustomerService'
})
</script>

<style scoped lang="less">
.customer-service {
  background-color: #f6f7f9;
  min-height: 100vh;
  display: flex;
  flex-direction: column;

  .chat-container {
    flex: 1;
    overflow-y: auto;
    padding: 15px;

    .waiting-notice,
    .connected-notice {
      margin-bottom: 15px;
    }

    .msg-list {
      .msg-item {
        display: flex;
        margin-bottom: 15px;
        align-items: flex-start;

        .content {
          max-width: 70%;
          padding: 10px 15px;
          font-size: 14px;
          line-height: 1.5;
          word-break: break-word;
        }

        &.service {
          .content {
            background-color: #fff;
            color: #333;
            margin-left: 10px;
            border-radius: 0 15px 15px 15px;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
          }
        }

        &.user {
          justify-content: flex-end;
          .content {
            background-color: #16c2a3;
            color: #fff;
            margin-right: 10px;
            border-radius: 15px 0 15px 15px;
          }
        }
      }
    }

    .empty-state {
      padding-top: 100px;
    }
  }

  .input-area {
    padding: 10px 15px;
    background-color: #fff;
    border-top: 1px solid #eee;

    .apply-btn-wrap {
      padding: 5px 0;
    }

    .waiting-input {
      .waiting-tip {
        text-align: center;
        font-size: 12px;
        color: #999;
        margin-top: 8px;
        
        .van-icon {
          vertical-align: middle;
          margin-right: 4px;
        }
      }
    }

    .ended-tip {
      text-align: center;
      font-size: 14px;
      color: #999;
      padding: 10px 0;
      
      .van-icon {
        vertical-align: middle;
        margin-right: 4px;
      }
    }
  }
}

:deep(.van-field__control) {
  background-color: #f6f7f9;
  padding: 8px 12px;
  border-radius: 20px;
}

.send-btn {
  background-color: #16c2a3;
  border: none;
  padding: 0 15px;
}
</style>

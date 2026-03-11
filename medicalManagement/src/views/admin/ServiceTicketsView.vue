<template>
  <div class="chat-container">
    <!-- 左侧工单列表 -->
    <div class="aside">
      <div class="aside-header">
        <h3>客服工单 ({{ waitingTickets.length }})</h3>
        <el-button :icon="Refresh" circle size="small" @click="fetchWaitingTickets" :loading="loading" />
      </div>
      <div class="ticket-list" v-loading="loading">
        <div 
          v-for="ticket in waitingTickets" 
          :key="ticket.id" 
          class="ticket-item"
          :class="{ active: activeTicket?.id === ticket.id }"
          @click="selectTicket(ticket)"
        >
          <el-avatar :size="40" :src="ticket.user_avatar" />
          <div class="ticket-info">
            <div class="ticket-top">
              <span class="username">{{ ticket.user_name }}</span>
              <span class="time">{{ dayjs(ticket.created_at).format('HH:mm') }}</span>
            </div>
            <div class="ticket-bottom">
              <div class="ticket-title-wrap">
                <div class="ticket-title">
                  <el-tag
                    size="small"
                    :type="getStatusTagType(ticket.status)"
                    plain
                    style="margin-right: 4px;"
                  >
                    {{ getStatusText(ticket.status) }}
                  </el-tag>
                  {{ ticket.title }}
                </div>
                <div class="ticket-type">
                  <el-tag size="small" :type="getTypeTag(ticket.type)">{{ ticket.type }}</el-tag>
                </div>
              </div>
              <div class="ticket-actions-sidebar">
                <el-button 
                  v-if="ticket.status === '待处理'" 
                  type="primary" 
                  size="small" 
                  @click.stop="handleAccess(ticket)"
                >接入</el-button>
                <el-button 
                  v-if="ticket.status === '处理中'" 
                  type="danger" 
                  size="small" 
                  plain
                  @click.stop="handleResolve(ticket)"
                >结束</el-button>
              </div>
            </div>
          </div>
        </div>
        <el-empty v-if="waitingTickets.length === 0" description="暂无相关工单" :image-size="60" />
      </div>
    </div>

    <!-- 右侧聊天区域 -->
    <div class="main">
      <template v-if="activeTicket">
        <div class="chat-header">
          <div class="user-info">
            <el-avatar :size="32" :src="activeTicket.user_avatar" />
            <span class="username">{{ activeTicket.user_name }}</span>
            <el-tag size="small" effect="plain">{{ activeTicket.type }}</el-tag>
          </div>
          <div class="actions">
            <el-button v-if="activeTicket.status === '待处理'" type="primary" size="small" @click="handleAccess">接入工单</el-button>
            <el-button v-else-if="activeTicket.status === '处理中'" type="success" size="small" plain disabled>正在受理</el-button>
            <el-button v-else type="info" size="small" plain disabled>会话已结束</el-button>
          </div>
        </div>

        <!-- 聊天记录区域 -->
        <div 
          class="message-list" 
          ref="messageListRef" 
          @scroll="handleScroll"
        >
          <!-- 初始工单内容 -->
          <div class="message-item system-notice">
            <div class="notice-content">
              【{{ activeTicket.type }}】{{ activeTicket.content }}
            </div>
            <div class="message-time">{{ dayjs(activeTicket.created_at).format('MM-DD HH:mm') }}</div>
          </div>

          <div v-if="hasMore" class="load-more">
            <el-link type="primary" :underline="false" @click="loadMoreMessages" :loading="messageLoading">查看更多历史记录</el-link>
          </div>
          
          <div 
            v-for="msg in messages" 
            :key="msg.id" 
            class="message-item"
            :class="{ 'message-mine': msg.sender_type === 'ADMIN' }"
          >
            <el-avatar :size="36" :src="msg.sender_type === 'ADMIN' ? adminAvatar : activeTicket.user_avatar" />
            <div class="message-content">
              <div class="message-text">{{ msg.content }}</div>
              <div class="message-time">{{ dayjs(msg.created_at).format('MM-DD HH:mm') }}</div>
            </div>
          </div>
        </div>

        <!-- 输入区域 -->
        <div class="input-area" :class="{ disabled: !canSendCurrentTicket }">
          <div class="toolbar">
            <el-popover
              placement="top-start"
              :width="380"
              trigger="click"
              popper-class="emoji-popover-dark"
            >
              <template #reference>
                <div class="tool-btn" title="表情">
                  <span style="font-size: 20px;">😀</span>
                </div>
              </template>
              <div class="emoji-picker-dark">
                <div class="emoji-header">最近使用</div>
                <div class="emoji-grid" style="margin-bottom: 20px;">
                  <span class="emoji-item" @click="addEmoji('🤔')">🤔</span>
                  <span class="emoji-item" @click="addEmoji('🤣')">🤣</span>
                  <span class="emoji-item" @click="addEmoji('😂')">😂</span>
                  <span class="emoji-item" @click="addEmoji('😅')">😅</span>
                  <span class="emoji-item" @click="addEmoji('😉')">😉</span>
                  <span class="emoji-item" @click="addEmoji('😊')">😊</span>
                </div>
                <div class="emoji-header">所有表情</div>
                <div class="emoji-grid-scroll">
                  <div class="emoji-grid">
                    <span 
                      v-for="emoji in emojiList" 
                      :key="emoji" 
                      class="emoji-item" 
                      @click="addEmoji(emoji)"
                    >{{ emoji }}</span>
                  </div>
                </div>
              </div>
            </el-popover>
            <div 
              v-if="activeTicket.status === '处理中'" 
              class="tool-btn-text" 
              @click="handleResolve()"
            >
              结束会话
            </div>
          </div>
          <el-input
            v-model="inputText"
            ref="inputRef"
            type="textarea"
            :rows="3"
            placeholder="请输入消息内容..."
            :disabled="!canSendCurrentTicket"
            @keyup.enter.native="handleSend"
          />
          <div class="input-footer">
            <span class="tip">按 Enter 发送</span>
            <el-button type="primary" :disabled="!inputText.trim() || !canSendCurrentTicket" @click="handleSend">发送</el-button>
          </div>
        </div>
      </template>
      
      <div v-else class="empty-state">
        <el-empty description="选择左侧工单开始交流" />
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, nextTick, computed } from 'vue'
import { Refresh } from '@element-plus/icons-vue'
import dayjs from 'dayjs'
import { io, Socket } from 'socket.io-client'
import {
  getWaitingTicketsApi,
  accessTicketApi,
  getTicketMessagesApi,
  sendMessageApi,
  resolveTicketApi,
  type Ticket,
  type TicketMessage
} from '@/api/modules/customerService'
import { useUserStore } from '@/stores/user'
import { ElMessage, ElMessageBox } from 'element-plus'

const STATUS_PENDING = '待处理'
const STATUS_PROCESSING = '处理中'
const STATUS_RESOLVED = '已解决'
const STATUS_CLOSED = '已关闭'

const userStore = useUserStore()
const adminAvatar = computed(() => userStore.userInfo.avatar || '')

const waitingTickets = ref<Ticket[]>([])
const activeTicket = ref<Ticket | null>(null)
const messages = ref<TicketMessage[]>([])
const loading = ref(false)
const messageLoading = ref(false)
const inputText = ref('')
const hasMore = ref(true)
const offset = ref(0)
const limit = 20

const canSendCurrentTicket = computed(() => activeTicket.value?.status === STATUS_PROCESSING)

const messageListRef = ref<HTMLElement | null>(null)
const inputRef = ref<any>(null)
let socket: Socket | null = null

const emojiList = [
  '😀', '🤣', '😂', '😁', '😅', '😉', '😊', '😋', '😎', '😍', '😘', '🥰', '😗', '😙', '😚', '☺️', '🙂', '🤩', '🤔', '🤨', '😐', '😑', '😶', '🙄', '😏', '😣', '😥', '😮', '🤐', '😯', '😪', '😫', '🥱', '😴', '😌', '😛', '😜', '😝', '🤤', '😒', '😓', '😔', '😕', '🙃', '🤑', '😲', '☹️', '🙁', '😖', '😞', '😟', '😤', '😢', '😭', '😦', '😧', '😨', '🤯', '😬', '😰', '😱', '🥵', '🥶', '😳', '🤪', '😵', '😡', '😠', '🤬', '😷', '🤒', '🤕', '🤢', '🤮', '🤧', '😇', '🥳', '🥺', '🤠', '🤡', '🤥', '🤫', '🤭', '🧐', '🤓', '😈', '👿', '👹', '👺', '💀', '👻', '👽', '👾', '🤖', '💩', '😺', '😸', '😹', '😻', '😼', '😽', '🙀', '😿', '😾'
]

const addEmoji = (emoji: string) => {
  const input = inputRef.value?.$el.querySelector('textarea')
  if (!input) {
    inputText.value += emoji
    return
  }

  const start = input.selectionStart
  const end = input.selectionEnd
  const text = inputText.value
  inputText.value = text.substring(0, start) + emoji + text.substring(end)

  nextTick(() => {
    input.focus()
    input.setSelectionRange(start + emoji.length, start + emoji.length)
  })
}

// 结束会话
const handleResolve = async (ticket?: Ticket) => {
  const target = ticket || activeTicket.value
  if (!target) return

  try {
    await ElMessageBox.confirm(
      '确定要结束本次会话吗？结束会话后将无法再发送消息。',
      '提示',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning',
      }
    )

    await resolveTicketApi(target.id)
    target.status = STATUS_RESOLVED
    if (activeTicket.value?.id === target.id) {
      activeTicket.value.status = STATUS_RESOLVED
    }

    ElMessage.success('会话已结束')
    fetchWaitingTickets()
  } catch (error) {
    if (error !== 'cancel') {
      console.error('Resolve ticket error:', error)
      ElMessage.error('操作失败')
    }
  }
}

// 获取工单列表（含已结束）
const fetchWaitingTickets = async () => {
  loading.value = true
  try {
    const currentActiveId = activeTicket.value?.id
    const data = await getWaitingTicketsApi()

    waitingTickets.value = (data || []) as any

    if (currentActiveId) {
      const latestActive = waitingTickets.value.find(ticket => ticket.id === currentActiveId)
      if (latestActive) {
        activeTicket.value = latestActive
      } else if (activeTicket.value?.id === currentActiveId) {
        activeTicket.value = null
        messages.value = []
      }
    }
  } catch (error) {
    console.error('Fetch tickets error:', error)
  } finally {
    loading.value = false
  }
}

// 选择工单
const selectTicket = async (ticket: Ticket) => {
  if (activeTicket.value?.id === ticket.id) return

  // 离开旧房间
  if (activeTicket.value && socket) {
    socket.emit('leaveRoom', `ticket_${activeTicket.value.id}`)
  }

  activeTicket.value = ticket
  messages.value = []
  offset.value = 0
  hasMore.value = true

  // 加入新房间
  if (socket) {
    socket.emit('joinChat', `ticket_${ticket.id}`)
  }

  // 加载初始消息 (20条)
  await loadMoreMessages()
  scrollToBottom()
}

// 接入工单
const handleAccess = async (ticket?: Ticket) => {
  const target = ticket || activeTicket.value
  if (!target) return

  try {
    await accessTicketApi(target.id)
    ElMessage.success('已接入工单')

    // 更新本地状态
    target.status = STATUS_PROCESSING

    // 如果是侧边栏点击接入，顺便选中它
    if (ticket) {
      selectTicket(ticket)
    }

    fetchWaitingTickets()
  } catch (error) {
    console.error('Access ticket error:', error)
  }
}

// 加载更多消息
const loadMoreMessages = async () => {
  if (!activeTicket.value || messageLoading.value) return

  messageLoading.value = true
  try {
    const data = await getTicketMessagesApi({
      ticketId: activeTicket.value.id,
      offset: offset.value,
      limit
    }) as any

    if (data) {
      if (data.length < limit) {
        hasMore.value = false
      }

      // 记录当前高度以便滚动补偿
      const oldScrollHeight = messageListRef.value?.scrollHeight || 0

      messages.value = [...data, ...messages.value]
      offset.value += data.length

      // 如果是加载历史消息，需要保持滚动位置
      if (offset.value > limit) {
        await nextTick()
        if (messageListRef.value) {
          messageListRef.value.scrollTop = messageListRef.value.scrollHeight - oldScrollHeight
        }
      }
    }
  } catch (error) {
    console.error('Load messages error:', error)
  } finally {
    messageLoading.value = false
  }
}

// 发送消息
const handleSend = async () => {
  if (!inputText.value.trim() || !activeTicket.value || !canSendCurrentTicket.value) return

  const content = inputText.value.trim()
  inputText.value = ''

  try {
    await sendMessageApi({
      ticketId: activeTicket.value.id,
      content
    })
  } catch (error) {
    ElMessage.error('消息发送失败')
    inputText.value = content
  }
}

// 处理滚动加载更多
const handleScroll = (e: Event) => {
  const target = e.target as HTMLElement
  if (target.scrollTop === 0 && hasMore.value && !messageLoading.value) {
    loadMoreMessages()
  }
}

// 滚动到底部
const scrollToBottom = async () => {
  await nextTick()
  if (messageListRef.value) {
    messageListRef.value.scrollTop = messageListRef.value.scrollHeight
  }
}

// 初始化 Socket
const initSocket = () => {
  const token = userStore.token
  if (!token) return

  socket = io(`http://${import.meta.env.VITE_DB_HOST || 'localhost'}:${import.meta.env.VITE_PORT || 3000}`, {
    auth: { token }
  })

  socket.on('connect', () => {
    console.log('Admin Socket connected')
  })

  // 监听新消息
  socket.on('receiveTicketMessage', (data: any) => {
    if (activeTicket.value && Number(data.ticketId) === activeTicket.value.id) {
      messages.value.push({
        id: Date.now(), // 临时ID
        ticket_id: Number(data.ticketId),
        sender_id: data.sender_id,
        sender_type: data.sender_type,
        content: data.content,
        created_at: data.created_at
      })
      scrollToBottom()
    }
  })

  // 监听会话结束
  socket.on('ticketResolved', (data: any) => {
    const ticketId = Number(data?.ticketId)
    if (!ticketId) return

    const ticket = waitingTickets.value.find(item => item.id === ticketId)
    if (ticket) {
      ticket.status = STATUS_RESOLVED
    }

    if (activeTicket.value?.id === ticketId) {
      activeTicket.value.status = STATUS_RESOLVED
    }
  })

  // 监听新工单到达
  socket.on('newTicketArrived', (data: any) => {
    ElMessage.info('有新的客服工单')
    fetchWaitingTickets()
  })

  // 监听工单被接入
  socket.on('ticketAccessed', (data: any) => {
    const ticketId = Number(data?.ticketId)
    if (!ticketId) return

    const ticket = waitingTickets.value.find(item => item.id === ticketId)
    if (ticket && ticket.status === STATUS_PENDING) {
      ticket.status = STATUS_PROCESSING
    }
  })
}

const getTypeTag = (type: string) => {
  const map: Record<string, string> = {
    '咨询': '',
    '纠纷': 'danger',
    '投诉': 'warning',
    '建议': 'success'
  }
  return map[type] || ''
}

const getStatusTagType = (status: Ticket['status']) => {
  const map: Record<Ticket['status'], string> = {
    [STATUS_PENDING]: 'warning',
    [STATUS_PROCESSING]: 'success',
    [STATUS_RESOLVED]: 'info',
    [STATUS_CLOSED]: 'danger',
  }

  return map[status] || 'info'
}

const getStatusText = (status: Ticket['status']) => {
  const map: Record<Ticket['status'], string> = {
    [STATUS_PENDING]: '待接入',
    [STATUS_PROCESSING]: '受理中',
    [STATUS_RESOLVED]: '已解决',
    [STATUS_CLOSED]: '已关闭',
  }

  return map[status] || status
}

onMounted(() => {
  fetchWaitingTickets()
  initSocket()
})

onUnmounted(() => {
  if (socket) {
    socket.disconnect()
  }
})
</script>

<style scoped>
.chat-container {
  display: flex;
  height: calc(100vh - 120px);
  background: #fff;
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 4px 12px rgba(0,0,0,0.05);
}

.aside {
  width: 300px;
  border-right: 1px solid #f0f0f0;
  display: flex;
  flex-direction: column;
}

.aside-header {
  padding: 16px;
  border-bottom: 1px solid #f0f0f0;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.aside-header h3 {
  margin: 0;
  font-size: 16px;
}

.ticket-list {
  flex: 1;
  overflow-y: auto;
}

.ticket-item {
  padding: 16px;
  display: flex;
  gap: 12px;
  cursor: pointer;
  transition: background 0.2s;
  border-bottom: 1px solid #fafafa;
}

.ticket-item:hover {
  background: #f9fafb;
}

.ticket-item.active {
  background: #f0f7ff;
}

.ticket-info {
  flex: 1;
  min-width: 0;
}

.ticket-top {
  display: flex;
  justify-content: space-between;
  margin-bottom: 4px;
}

.ticket-bottom {
  display: flex;
  justify-content: space-between;
  align-items: flex-end;
  gap: 8px;
}

.ticket-title-wrap {
  flex: 1;
  min-width: 0;
}

.username {
  font-weight: 600;
  font-size: 14px;
}

.time {
  font-size: 12px;
  color: #9ca3af;
}

.ticket-title {
  font-size: 13px;
  color: #4b5563;
  margin-bottom: 6px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.ticket-actions-sidebar {
  flex-shrink: 0;
}

.main {
  flex: 1;
  display: flex;
  flex-direction: column;
  background: #f9fafb;
}

.chat-header {
  height: 60px;
  background: #fff;
  padding: 0 16px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-bottom: 1px solid #f0f0f0;
}

.user-info {
  display: flex;
  align-items: center;
  gap: 8px;
}

.message-list {
  flex: 1;
  padding: 20px;
  overflow-y: auto;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.load-more {
  text-align: center;
  margin-bottom: 10px;
}

.message-item {
  display: flex;
  gap: 12px;
  align-items: flex-start;
  max-width: 80%;
}

.message-mine {
  align-self: flex-end;
  flex-direction: row-reverse;
}

.message-content {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.message-mine .message-content {
  align-items: flex-end;
}

.message-text {
  background: #fff;
  padding: 10px 14px;
  border-radius: 8px;
  font-size: 14px;
  color: #1f2937;
  box-shadow: 0 2px 4px rgba(0,0,0,0.02);
  line-height: 1.5;
}

.message-mine .message-text {
  background: #409eff;
  color: #fff;
}

.message-time {
  font-size: 11px;
  color: #9ca3af;
}

.system-notice {
  align-self: center;
  max-width: 90%;
  flex-direction: column;
  align-items: center;
  gap: 4px;
}

.notice-content {
  background: #f3f4f6;
  color: #6b7280;
  padding: 8px 16px;
  border-radius: 16px;
  font-size: 13px;
  line-height: 1.4;
  text-align: center;
}

.input-area {
  padding: 16px;
  background: #fff;
  border-top: 1px solid #f0f0f0;
}

.toolbar {
  display: flex;
  gap: 12px;
  margin-bottom: 8px;
}

.tool-btn {
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  width: 32px;
  height: 32px;
  border-radius: 4px;
  transition: background 0.2s;
}

.tool-btn:hover {
  background: #f3f4f6;
}

.tool-btn-text {
  cursor: pointer;
  display: flex;
  align-items: center;
  font-size: 13px;
  color: #616161;
  padding: 0 8px;
  border-radius: 4px;
  transition: all 0.2s;
  user-select: none;
}

.tool-btn-text:hover {
  background: #fef2f2;
  color: #ef4444;
}

/* Emoji Picker Dark Theme */
.emoji-picker-dark {
  background: #2c2c2c;
  color: #fff;
  border-radius: 8px;
  padding: 12px;
}

.emoji-header {
  font-size: 12px;
  color: #999;
  margin-bottom: 12px;
  padding-left: 4px;
}

.emoji-grid-scroll {
  max-height: 250px;
  overflow-y: auto;
}

/* Custom scrollbar */
.emoji-grid-scroll::-webkit-scrollbar {
  width: 6px;
}
.emoji-grid-scroll::-webkit-scrollbar-thumb {
  background: #444;
  border-radius: 3px;
}

.emoji-grid {
  display: grid;
  grid-template-columns: repeat(8, 1fr);
  gap: 10px;
}

.emoji-item {
  cursor: pointer;
  font-size: 24px;
  text-align: center;
  padding: 4px;
  border-radius: 6px;
  transition: all 0.2s;
}

.emoji-item:hover {
  background: #444;
  transform: scale(1.15);
}

.input-area.disabled {
  opacity: 0.6;
  background: #f3f4f6;
}

.input-footer {
  margin-top: 12px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.input-footer .tip {
  font-size: 12px;
  color: #9ca3af;
}

.empty-state {
  height: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
}
</style>

<style>
/* Global styles for the popover popper to ensure dark theme applies */
.el-popper.emoji-popover-dark {
  background: #2c2c2c !important;
  border: 1px solid #444 !important;
  padding: 0 !important;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3) !important;
  color: #fff !important;
}

.el-popper.emoji-popover-dark .el-popper__arrow::before {
  background: #2c2c2c !important;
  border: 1px solid #444 !important;
}
</style>


<template>
  <div class="message-detail-page">
    <cp-nav-bar
      :htitle="consultationInfo ? `${consultationInfo.real_name}的问诊` : '问诊对话'"
      :leftArrow="false"
    />

    <div class="chat-body">
      <div class="msg msg-illness" v-if="consultationInfo">
        <div class="consultation-status">
          <p class="status-primary">患者已提交问诊信息，请结合病情进行沟通与诊断</p>
          <p
            class="doctor-info"
            v-if="consultationInfo.doctor_name"
            style="margin-top: 5px; color: #16c2a3; font-size: 14px"
          >
            接诊医生：{{ consultationInfo.doctor_name }} {{ consultationInfo.doctor_title || '' }}
          </p>
        </div>

        <div class="patient van-hairline--bottom">
          <p style="font-weight: 700; font-size: 22px">
            {{ consultationInfo.real_name }}
            {{
              consultationInfo.gender === 'male' || consultationInfo.gender === '1' ? '男' : '女'
            }}
            {{ calculateAge(consultationInfo.birthday) }}岁
          </p>
        </div>

        <van-row class="consultation-details">
          <van-col span="6" class="label">病情描述</van-col>
          <van-col span="18" class="content">{{ consultationInfo.illness || '暂无' }}</van-col>

          <van-col span="6" class="label">病史</van-col>
          <van-col span="18" class="content">
            {{ consultationInfo.medical_history || '无病史' }}
          </van-col>

          <van-col span="6" class="label">过敏史</van-col>
          <van-col span="18" class="content">
            {{ consultationInfo.allergies || '无过敏史' }}
          </van-col>

          <van-col span="6" class="label">图片</van-col>
          <van-col span="18" class="content image-preview">
            <span
              v-if="getAttachments().length > 0"
              @click="onPreviewImage(getAttachments())"
              class="preview-link"
            >
              点击查看 ({{ getAttachments().length }}张)
            </span>
            <span v-else class="no-image">暂无图片</span>
          </van-col>
        </van-row>
      </div>

      <div class="msg-list" ref="msgListRef">
        <template v-for="msg in messages" :key="msg.message_id || msg.id">
          <!-- 我方消息 (医生) -->
          <div class="msg msg-to" v-if="msg.sender_type === 'DOCTOR' || msg.from === 'me'">
            <div class="content">
              <div class="time">{{ formatTime(msg.created_at || msg.time) }}</div>
              <div class="pao">{{ msg.content }}</div>
            </div>
            <van-image round :src="userStore.userInfo?.avatar || myAvatar" />
          </div>

          <!-- 对方消息 (患者) -->
          <div class="msg msg-from" v-else>
            <van-image round :src="consultationInfo?.avatar || peerAvatar" />
            <div class="content">
              <div class="time">{{ formatTime(msg.created_at || msg.time) }}</div>
              <div class="pao">{{ msg.content }}</div>
            </div>
          </div>
        </template>

        <div v-if="!messages.length" class="empty">暂无聊天记录，可以开始向患者发送消息</div>
      </div>
    </div>

    <div class="room-action" v-if="consultationInfo?.countdown > 0">
      <van-field
        v-model="inputText"
        type="text"
        class="input"
        :border="false"
        placeholder="咨询中..."
        autocomplete="off"
        @keyup.enter="sendText"
      >
        <template #button>
          <span v-if="inputText.trim()" class="send-text" @click="sendText">发送</span>
        </template>
      </van-field>
      <van-uploader :after-read="sendImage" :preview-image="false">
        <cp-icon name="consult-img" />
      </van-uploader>
    </div>
    <div class="room-action end-mask" v-else>
      <div class="end-text">问诊已结束</div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, nextTick, watch } from 'vue'
import { getconsultationinfo, getChatMessages, sendMessage } from './api/doctorport'
import { useRoute } from 'vue-router'
import { useUserStore } from '@/stores'
import { on, emit, off } from '@/utils/socket'
const route = useRoute()
const userStore = useUserStore()
const currentOrder = ref({
  order_no: route.query.order_no as string,
  session_id: route.query.session_id as string,
  user_id: route.query.user_id as string,
})

import { calculateAge } from '@/utils/calculateAge'

// 真实问诊信息
const consultationInfo = ref<any>(null)

// 聊天记录
const messages = ref<any[]>([])

const inputText = ref('')
const myAvatar = '/images/user.jpg'
const peerAvatar = '/images/user.jpg'

const formatTime = (time: string) => {
  if (!time) return ''
  return time.replace('T', ' ').slice(11, 16)
}

// 自动滚动到底部
const scrollToBottom = () => {
  nextTick(() => {
    const el = document.querySelector('.chat-body')
    if (el) {
      el.scrollTop = el.scrollHeight
    }
  })
}

// 监听消息列表变化，自动滚动
watch(
  () => messages.value.length,
  () => {
    scrollToBottom()
  },
  { immediate: true },
)

// 获取附件
const getAttachments = () => {
  if (!consultationInfo.value?.attachments) return []
  try {
    return JSON.parse(consultationInfo.value.attachments)
  } catch {
    return []
  }
}

const onPreviewImage = (pictures: string[]) => {
  console.log('预览图片', pictures)
}

const sendImage = (file: any) => {
  console.log('医生发送图片', file)
}

const sendText = async () => {
  if (!inputText.value.trim()) return

  const text = inputText.value
  inputText.value = ''

  try {
    const res = (await sendMessage({
      session_id: currentOrder.value.session_id,
      sender_type: 'DOCTOR',
      sender_id: userStore.userInfo?.user_id as string,
      content: text,
      message_type: 'TEXT',
    })) as any

    if (res.code === 200) {
      console.log('消息发送成功')
    }
  } catch {
    console.error('发送消息失败')
  }
}

onMounted(async () => {
  // 1. 获取基础信息
  const res = (await getconsultationinfo(
    currentOrder.value.order_no,
    currentOrder.value.user_id,
  )) as any
  if (res.code === 200) {
    consultationInfo.value = res.data
  }

  // 2. 获取聊天记录
  const res2 = (await getChatMessages(currentOrder.value.session_id)) as any
  if (res2.code === 200) {
    messages.value = res2.data
  }

  // 3. Socket 连接与监听
  if (currentOrder.value.order_no) {
    emit('joinChat', currentOrder.value.order_no)
  }

  on('receiveMessage', (msg: any) => {
    console.log('医生端收到新消息:', msg)
    messages.value.push(msg)
  })

  scrollToBottom()
})

onUnmounted(() => {
  off('receiveMessage')
})
</script>

<style scoped lang="less">
@import '@/styles/room.scss';

.message-detail-page {
  height: 100vh;
  display: flex;
  flex-direction: column;
  background-color: #f6f7f9;
  box-sizing: border-box;
  padding-top: 46px;

  :deep(.nav-bar) {
    margin-bottom: 0;
  }

  .chat-body {
    flex: 1;
    overflow-y: auto;
    padding: 0 10px 60px;
  }

  // 深度覆盖通用消息样式，使其更紧凑
  :deep(.msg) {
    padding: 15px 15px; // 减小垂直间距

    .content {
      max-width: 80%; // 适当增加最大宽度利用率

      .time {
        font-size: 11px;
        color: #bbb;
        margin-bottom: 2px;
      }

      .pao {
        padding: 8px 12px; // 显著减小气泡内边距
        font-size: 14px; // 略微缩小字号
        line-height: 1.4;
      }
    }

    &.msg-to {
      .pao {
        background-color: #16c2a3 !important;
        color: #fff !important;
      }
    }

    &.msg-from {
      .pao {
        background-color: #fff !important;
        color: #000 !important;
      }
    }

    > .van-image {
      width: 34px; // 略微缩小头像
      height: 34px;
    }

    &.msg-illness {
      margin: 10px 5px;
      padding: 12px;
      background-color: #fff;
      border-radius: 10px;
      box-shadow: 0 1px 4px rgba(0, 0, 0, 0.05);

      .patient {
        // padding-bottom: 8px;
        margin-bottom: 10px;
        > p {
          font-size: 18px !important; // 缩小标题
        }
      }

      .consultation-details {
        .label,
        .content {
          font-size: 13px;
          padding: 4px 0;
        }
      }
    }
  }

  // .msg-list {
  //   min-height: calc(100vh - 120px);
  // }

  .empty {
    margin-top: 60px;
    text-align: center;
    font-size: 13px;
    color: #999;
  }

  .room-action {
    position: fixed;
    left: 0;
    bottom: 0;
    width: 100%;
    height: 44px;
    background-color: #fff;
    display: flex;
    align-items: center;
    padding: 0 16px;
    z-index: 100;
    box-sizing: border-box;
    border-top: 1px solid #eee;

    .input {
      background-color: #f6f7f9;
      border: none;
      border-radius: 25px;
      flex: 1;
      margin-right: 10px;
      padding: 4px 15px;
      :deep(.van-field__control) {
        padding: 0;
      }
    }
    .send-text {
      color: #16c2a3;
      font-weight: 700;
      padding-left: 10px;
    }
    .cp-icon {
      width: 24px;
      height: 24px;
    }
    &.end-mask {
      justify-content: center;
      background-color: #f0f0f0;
      .end-text {
        color: #999;
        font-size: 14px;
        font-weight: 500;
      }
    }
  }
}
</style>

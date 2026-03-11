<script setup lang="ts">
import { ref, onMounted, nextTick, computed } from 'vue'
import { askAI } from '@/api/ai'
import { useUserStore } from '@/stores'
import { useAiStore } from '@/stores/moduls/ai'
const aiStore = useAiStore()
const userStore = useUserStore()
const avatar = computed(() => userStore.userInfo?.avatar)
interface Message {
  id: number
  role: 'user' | 'ai'
  content: string
  avatar?: string
}

const question = ref('')
const loading = ref(false)
const messageList = ref<Message[]>([
  {
    id: Date.now(),
    role: 'ai',
    content: '您好！我是您的 AI 健康助手。请告诉我您的身体状况或健康疑问，我会尽力为您提供建议。',
  },
])

const chatListRef = ref<HTMLElement | null>(null)

const scrollToBottom = async () => {
  await nextTick()
  if (chatListRef.value) {
    chatListRef.value.scrollTop = chatListRef.value.scrollHeight
  }
}

const handleSend = async () => {
  if (!question.value.trim() || loading.value) return

  const userMsg = question.value
  messageList.value.push({
    id: Date.now(),
    role: 'user',
    content: userMsg,
  })
  question.value = ''
  scrollToBottom()

  loading.value = true
  try {
    const res: any = await askAI(userMsg)
    if (res.code === 200) {
      messageList.value.push({
        id: Date.now(),
        role: 'ai',
        content: res.data.content,
      })
    }
  } catch (error) {
    console.error(error)
  } finally {
    loading.value = false
    scrollToBottom()
  }
}

const initHistory = async () => {
  await aiStore.fetchHistory()
  const history: Message[] = []
  aiStore.sessionList.forEach((item: any) => {
    history.push({
      id: item.id + 10000,
      role: 'user',
      content: item.user_question,
    })
    history.push({
      id: item.id + 20000,
      role: 'ai',
      content: item.ai_response,
    })
  })
  // Keep the greeting, then add history
  const welcomeMessage = messageList.value[0]
  messageList.value = [welcomeMessage, ...history]
  scrollToBottom()
}

onMounted(() => {
  initHistory()
})
</script>

<template>
  <div class="ai-page">
    <cp-nav-bar htitle="AI 智能问诊" :leftArrow="true" />

    <div class="chat-container" ref="chatListRef">
      <div v-for="item in messageList" :key="item.id" :class="['msg-wrapper', item.role]">
        <div class="avatar" v-if="item.role === 'ai'">
          <img
            src="@/assets/ai-avatar.png"
            alt="AI"
            @error="(e: any) => (e.target.src = 'https://img.yzcdn.cn/vant/cat.jpeg')"
          />
        </div>
        <div class="content-bubble">
          <div class="text" v-html="item.content.replace(/\n/g, '<br>')"></div>
        </div>
        <div class="avatar" v-if="item.role === 'user'">
          <img :src="avatar" alt="User" />
        </div>
      </div>

      <div v-if="loading" class="msg-wrapper ai">
        <div class="avatar">
          <img src="https://img.yzcdn.cn/vant/cat.jpeg" alt="AI" />
        </div>
        <div class="content-bubble thinking">
          <div class="dot-typing"></div>
        </div>
      </div>
    </div>
    <div class="input-area van-hairline--top">
      <div class="disclaimer">以上回答由 AI 助手生成，仅供参考，请以医生诊断为准</div>
      <van-field
        v-model="question"
        placeholder="写下您的健康问题..."
        :border="false"
        @keyup.enter="handleSend"
      >
        <template #button>
          <van-button
            type="primary"
            size="small"
            round
            :loading="loading"
            @click="handleSend"
            :disabled="!question.trim()"
          >
            发送
          </van-button>
        </template>
      </van-field>
    </div>
  </div>
</template>

<style scoped lang="less">
.ai-page {
  display: flex;
  flex-direction: column;
  height: 100vh;
  background-color: #f6f7f9;

  .chat-container {
    flex: 1;
    overflow-y: auto;
    padding: 20px 15px 140px; // 增加底部内边距，防止被输入框遮挡
    display: flex;
    flex-direction: column;
    gap: 20px;
    scroll-behavior: smooth;

    &::-webkit-scrollbar {
      width: 0;
    }
  }

  .msg-wrapper {
    display: flex;
    align-items: flex-start;
    gap: 10px;
    max-width: 85%;
    animation: fadeInUp 0.3s ease-out;

    &.user {
      align-self: flex-end;
      flex-direction: row;
      .content-bubble {
        background: linear-gradient(135deg, var(--cp-primary), #3cc5d9);
        color: #fff;
        border-radius: 4px 18px 18px 18px;
        box-shadow: 0 4px 12px rgba(22, 194, 194, 0.2);
      }
    }

    &.ai {
      align-self: flex-start;
      .content-bubble {
        background: #fff;
        color: #333;
        border-radius: 18px 4px 18px 18px;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
      }
    }

    .avatar {
      width: 36px;
      height: 36px;
      border-radius: 50%;
      overflow: hidden;
      flex-shrink: 0;
      img {
        width: 100%;
        height: 100%;
        object-fit: cover;
      }
    }

    .content-bubble {
      padding: 12px 16px;
      font-size: 15px;
      line-height: 1.6;
      word-break: break-word;
      overflow-wrap: break-word;
      min-width: 0;
      flex: 1;

      .text {
        color: black;
        white-space: pre-wrap;
        word-break: break-word;
      }

      &.thinking {
        padding: 18px 24px;
      }
    }
  }

  .input-area {
    position: fixed;
    bottom: 50px; // Stay above tab bar
    left: 0;
    right: 0;
    padding: 12px 15px 15px;
    background: #fff;
    z-index: 100;
    box-shadow: 0 -2px 10px rgba(0, 0, 0, 0.05);

    .disclaimer {
      font-size: 11px;
      color: #999;
      text-align: center;
      padding-bottom: 10px;
      line-height: 1.4;
    }

    .van-field {
      background: #f4f5f7;
      border-radius: 25px;
      padding: 5px 15px;
      
      :deep(.van-field__control) {
        font-size: 14px;
      }
    }
  }
}

/* Animations */
@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Dot Typing Animation */
.dot-typing {
  position: relative;
  left: -9999px;
  width: 10px;
  height: 10px;
  border-radius: 5px;
  background-color: var(--cp-primary);
  color: var(--cp-primary);
  box-shadow:
    9984px 0 0 0 var(--cp-primary),
    9999px 0 0 0 var(--cp-primary),
    10014px 0 0 0 var(--cp-primary);
  animation: dotTyping 1.5s infinite linear;
}

@keyframes dotTyping {
  0% {
    box-shadow:
      9984px 0 0 0 var(--cp-primary),
      9999px 0 0 0 var(--cp-primary),
      10014px 0 0 0 var(--cp-primary);
  }
  16.667% {
    box-shadow:
      9984px -10px 0 0 var(--cp-primary),
      9999px 0 0 0 var(--cp-primary),
      10014px 0 0 0 var(--cp-primary);
  }
  33.333% {
    box-shadow:
      9984px 0 0 0 var(--cp-primary),
      9999px 0 0 0 var(--cp-primary),
      10014px 0 0 0 var(--cp-primary);
  }
  50% {
    box-shadow:
      9984px 0 0 0 var(--cp-primary),
      9999px -10px 0 0 var(--cp-primary),
      10014px 0 0 0 var(--cp-primary);
  }
  66.667% {
    box-shadow:
      9984px 0 0 0 var(--cp-primary),
      9999px 0 0 0 var(--cp-primary),
      10014px 0 0 0 var(--cp-primary);
  }
  83.333% {
    box-shadow:
      9984px 0 0 0 var(--cp-primary),
      9999px 0 0 0 var(--cp-primary),
      10014px -10px 0 0 var(--cp-primary);
  }
  100% {
    box-shadow:
      9984px 0 0 0 var(--cp-primary),
      9999px 0 0 0 var(--cp-primary),
      10014px 0 0 0 var(--cp-primary);
  }
}
</style>

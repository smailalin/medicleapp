<template>
  <div class="prescribe-room-page">
    <cp-nav-bar htitle="在线开药"></cp-nav-bar>

    <div class="room-header" v-if="currentUser">
      <div class="patient-info">
        <div class="name-row">
          <span class="name">{{ currentUser.real_name }}</span>
          <span class="tag">
            {{ currentUser.gender === '1' ? '男' : '女' }} ·
            {{ calculateAge(currentUser.birthday) }}岁
          </span>
        </div>
        <div class="desc">系统医生将根据您的用药需求完成开方流程</div>
      </div>

      <div class="medicine-summary" v-if="selectedMedicines.length">
        <div class="title">已选药品（{{ selectedCount }}）</div>
        <div class="list">
          <div class="item" v-for="item in selectedMedicines" :key="item.id">
            <div class="left">
              <div class="m-name">{{ item.name }}</div>
              <div class="m-specs">{{ item.specs }}</div>
            </div>
            <div class="right">
              <div class="m-price">¥{{ item.price }}</div>
              <div class="m-qty">×{{ item.quantity }}</div>
            </div>
          </div>
        </div>
        <div class="total">合计：¥{{ totalPrice }}</div>
      </div>
    </div>

    <div class="chat-body">
      <template v-for="msg in messageList" :key="msg.id">
        <div v-if="msg.sender === 'USER'" class="msg msg-to">
          <div class="content">
            <div class="time">{{ msg.time }}</div>
            <div class="pao">{{ msg.content }}</div>
          </div>
          <van-image round :src="userAvatar" />
        </div>
        <div v-else class="msg msg-from">
          <van-image round :src="doctorAvatar" />
          <div class="content">
            <div class="time">{{ msg.time }}</div>
            <div class="pao">{{ msg.content }}</div>
          </div>
        </div>
      </template>
    </div>

    <div class="chat-input">
      <div class="tips" v-if="currentStep && currentStep.type === 'system'">
        {{ currentStep.hint }}
      </div>
      <div class="actions" v-if="currentStep && currentStep.type === 'system'">
        <van-button
          v-for="action in currentStep.actions"
          :key="action.key"
          type="primary"
          size="small"
          round
          class="action-btn"
          @click="handleAction(action.key)"
        >
          {{ action.label }}
        </van-button>
      </div>
      <div class="input-row" v-else>
        <van-field v-model="userInput" placeholder="请输入补充说明" clearable class="input-field" />
        <van-button type="primary" size="small" round class="send-btn" @click="sendUserText">
          发送
        </van-button>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useDoctorStore } from '@/stores'
import { useMedicineStore } from '@/stores'
import doctorAvatar from '@/assets/avatar-doctor.svg'
import { calculateAge } from '@/utils/calculateAge'

type SenderType = 'USER' | 'SYSTEM'

interface ChatMessage {
  id: number
  sender: SenderType
  time: string
  content: string
}

interface ScriptAction {
  key: string
  label: string
}

interface ScriptStep {
  key: string
  type: 'system' | 'input'
  message: string
  hint?: string
  actions?: ScriptAction[]
}

const doctorStore = useDoctorStore()
const medicineStore = useMedicineStore()
const router = useRouter()

const currentUser = computed(() => doctorStore.currentUserinfo)

const selectedMedicines = computed(() => {
  return Object.values(medicineStore.cart) as any[]
})

const selectedCount = computed(() => medicineStore.selectedCount)
const totalPrice = computed(() => medicineStore.totalPrice)

const userAvatar = '/images/user.jpg'

const messageList = ref<ChatMessage[]>([])
const userInput = ref('')
const currentStepIndex = ref(0)

const script: ScriptStep[] = [
  {
    key: 'greet',
    type: 'system',
    message: '您好，这里是系统医生，将为您完成本次在线开药流程。',
    hint: '请确认以上信息是否属实',
    actions: [
      { key: 'confirm_info', label: '信息无误，继续' },
      { key: 'info_error', label: '信息有误' },
    ],
  },
  {
    key: 'warn',
    type: 'system',
    message: '请您确认已仔细阅读药品说明书，如有不适请及时停药并就医。',
    hint: '请确认您已知晓用药风险',
    actions: [{ key: 'confirm_warn', label: '我已知晓' }],
  },
  {
    key: 'final',
    type: 'system',
    message: '本次开药完成，请耐心等待药品配送。如有问题可在订单中联系客服。',
    hint: '如需补充说明，可以在下方输入后发送',
    actions: [{ key: 'go_pay', label: '去支付' }],
  },
]

const currentStep = computed(() => script[currentStepIndex.value] || null)

const formatTime = () => {
  const now = new Date()
  const y = now.getFullYear()
  const m = String(now.getMonth() + 1).padStart(2, '0')
  const d = String(now.getDate()).padStart(2, '0')
  const hh = String(now.getHours()).padStart(2, '0')
  const mm = String(now.getMinutes()).padStart(2, '0')
  const ss = String(now.getSeconds()).padStart(2, '0')
  return `${y}-${m}-${d} ${hh}:${mm}:${ss}`
}

const appendSystemMessage = (content: string) => {
  messageList.value.push({
    id: messageList.value.length + 1,
    sender: 'SYSTEM',
    time: formatTime(),
    content,
  })
}

const appendUserMessage = (content: string) => {
  messageList.value.push({
    id: messageList.value.length + 1,
    sender: 'USER',
    time: formatTime(),
    content,
  })
}

const handleAction = (key: string) => {
  if (!currentStep.value) return

  const action = currentStep.value.actions?.find((item) => item.key === key)
  if (action) {
    appendUserMessage(action.label)
  }

  if (currentStep.value.key === 'greet') {
    if (key === 'confirm_info') {
      currentStepIndex.value = 1
      appendSystemMessage(script[1].message)
    }
    if (key === 'info_error') {
      appendSystemMessage('如需要修改信息，请返回上一页调整患者或药品后重新发起开药。')
    }
    return
  }

  if (currentStep.value.key === 'warn') {
    if (key === 'confirm_warn') {
      currentStepIndex.value = 2
      appendSystemMessage(script[2].message)
    }
  }

  if (currentStep.value.key === 'final') {
    if (key === 'go_pay') {
      router.replace({ name: 'drugorder' })
    }
    return
  }
}

const sendUserText = () => {
  if (!userInput.value.trim()) return
  appendUserMessage(userInput.value.trim())
  userInput.value = ''
}

onMounted(() => {
  if (script.length) {
    appendSystemMessage(script[0].message)
  }
})
</script>

<style scoped lang="less">
@import '@/styles/room.scss';

.prescribe-room-page {
  height: 100vh;
  background-color: var(--cp-bg);
  padding-top: 46px;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
}

.room-header {
  padding: 12px 12px 0;
}

.patient-info {
  background-color: #fff;
  border-radius: 12px;
  padding: 16px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.04);
  margin-bottom: 12px;

  .name-row {
    display: flex;
    align-items: center;
    font-size: 18px;
    font-weight: 600;
    color: #333;
    margin-bottom: 8px;

    .name {
      margin-right: 8px;
    }

    .tag {
      font-size: 14px;
      color: #666;
    }
  }

  .desc {
    font-size: 13px;
    color: #999;
  }
}

.medicine-summary {
  background-color: #fff;
  border-radius: 12px;
  padding: 12px 12px 14px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.04);

  .title {
    font-size: 14px;
    color: #333;
    font-weight: 500;
    margin-bottom: 8px;
  }

  .list {
    display: flex;
    overflow-x: auto;
    padding-bottom: 6px;
    margin-bottom: 6px;
    gap: 8px;

    .item {
      flex: 0 0 auto;
      min-width: 140px;
      max-width: 180px;
      background-color: #f7f8fa;
      border-radius: 8px;
      padding: 8px 10px;
      box-sizing: border-box;

      .left {
        .m-name {
          font-size: 14px;
          color: #333;
          font-weight: 500;
          margin-bottom: 4px;
        }

        .m-specs {
          font-size: 12px;
          color: #999;
        }
      }

      .right {
        margin-top: 6px;
        display: flex;
        justify-content: space-between;
        align-items: center;

        .m-price {
          font-size: 14px;
          color: #eb5757;
          font-weight: 500;
        }

        .m-qty {
          font-size: 12px;
          color: #666;
        }
      }
    }
  }

  .total {
    text-align: right;
    font-size: 14px;
    color: #333;
    font-weight: 500;
  }
}

.room-status {
  position: fixed;
  left: 0;
  top: 46px;
  height: 44px;
  width: 100%;
  background-color: #fff;
  font-size: 13px;
  z-index: 1;

  .chat {
    height: 100%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 15px;

    span:first-child {
      color: var(--cp-primary);
    }

    span:last-child {
      color: var(--cp-text2);
    }
  }
}

.chat-body {
  flex: 1;
  overflow-y: auto;
  padding: 8px 10px 20px;
  .content {
    .pao {
      background-color: #16c2a4;
      color: white;
    }
  }
}

.chat-input {
  padding: 8px 12px 12px;
  background-color: #fff;
  border-top: 1px solid #f2f3f5;
  box-sizing: border-box;

  .tips {
    text-align: center;
    font-size: 12px;
    color: #999;
    margin-bottom: 8px;
  }

  .actions {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 8px;

    .action-btn {
      width: 72%;
      max-width: 260px;
    }
  }

  .input-row {
    display: flex;
    align-items: center;
    margin-top: 8px;

    .input-field {
      flex: 1;
      margin-right: 8px;
    }

    .send-btn {
      flex-shrink: 0;
    }
  }
}
</style>

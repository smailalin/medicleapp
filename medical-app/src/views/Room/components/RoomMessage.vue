<template>
  <div class="room-message-container">
    <!-- 问诊信息卡片 -->
    <div class="msg msg-illness" v-if="order && order.real_name">
      <!-- 患者基本信息 -->
      <div class="patient van-hairline--bottom">
        <p style="font-weight: 700; font-size: 22px">
          {{ order.real_name }}
          {{ order.gender === 'female' || order.gender === 0 ? '女' : '男' }}
          {{ getAge(order.birthday) }}岁
        </p>
      </div>

      <!-- 问诊详细信息 -->
      <van-row class="consultation-details">
        <van-col span="6" class="label">病情描述</van-col>
        <van-col span="18" class="content">{{ order.illness || '暂无' }}</van-col>

        <van-col span="6" class="label">病史</van-col>
        <van-col span="18" class="content">{{ order.medical_history || '无病史' }}</van-col>

        <van-col span="6" class="label">过敏史</van-col>
        <van-col span="18" class="content">{{ order.allergies || '无过敏史' }}</van-col>

        <van-col span="6" class="label">图片</van-col>
        <van-col span="18" class="content image-preview">
          <div class="image-list-container" v-if="getAttachments().length > 0">
            <van-image
              v-for="(url, index) in getAttachments()"
              :key="index"
              :src="url"
              fit="cover"
              class="preview-image-item"
              @click="onPreviewImage(getAttachments(), index)"
            />
          </div>
          <span v-else class="no-image">暂无图片</span>
        </van-col>
      </van-row>
    </div>
    <!-- 动态消息列表 -->
    <template v-for="msg in messageList" :key="msg.message_id">
      <!-- 发送文字 (用户发送) -->
      <div class="msg msg-to" v-if="msg.sender_id === userStore.userInfo?.user_id">
        <div class="content">
          <div class="time" v-if="msg.created_at">{{ formatTime(msg.created_at) }}</div>

          <!-- 图片消息 -->
          <div v-if="msg.message_type === 'IMAGE'" class="image-msg">
            <van-image
              :src="msg.content"
              radius="8"
              @click="previewImage(msg.content)"
            />
          </div>

          <!-- 视频消息 -->
          <div v-else-if="msg.message_type === 'VIDEO'" class="image-msg">
             <video :src="msg.content" controls style="max-width: 150px; max-height: 200px; border-radius: 8px; display: block;"></video>
          </div>

          <!-- 文字消息 -->
          <div v-else class="pao">{{ msg.content }}</div>
        </div>
        <van-image round :src="userStore.userInfo?.avatar || avatar" />
      </div>

      <!-- 接收文字 (医生发送) -->
      <div class="msg msg-from" v-else>
        <van-image round :src="peerAvatar" />
        <div class="content">
          <div class="time" v-if="msg.created_at">{{ formatTime(msg.created_at) }}</div>

          <!-- 处方消息 -->
          <div v-if="msg.message_type === 'prescription' || msg.type === 'prescription'" class="prescription-card">
            <div class="card-head">
              <span class="title">电子处方</span>
              <span class="no">No.{{ parsePrescription(msg.content).prescription_no }}</span>
            </div>
            <div class="card-body">
              <p class="summary">{{ parsePrescription(msg.content).summary }}</p>
              <div class="footer">
                <van-button size="small" round type="primary" plain @click="goPrescriptionDetail(parsePrescription(msg.content).prescription_id)" style="margin-right: 8px;">
                  查看详情
                </van-button>
                <van-button size="small" round type="primary" @click="buyPrescription(parsePrescription(msg.content).prescription_id)">
                  立即购买
                </van-button>
              </div>
            </div>
          </div>

          <!-- 图片消息 -->
          <div v-else-if="msg.message_type === 'IMAGE'" class="image-msg">
            <van-image
              :src="msg.content"
              radius="8"
              @click="previewImage(msg.content)"
            />
          </div>

          <!-- 视频消息 -->
          <div v-else-if="msg.message_type === 'VIDEO'" class="image-msg">
             <video :src="msg.content" controls style="max-width: 150px; max-height: 200px; border-radius: 8px; display: block;"></video>
          </div>

          <!-- 普通文字消息 -->
          <div v-else class="pao">{{ msg.content }}</div>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { useUserStore } from '@/stores'
import { nextTick, watch, computed } from 'vue'
import { useRouter } from 'vue-router'
import { showImagePreview } from 'vant'

const props = defineProps<{
  order: any
  messageList: any[]
}>()

const userStore = useUserStore()
const avatar = '/images/user.jpg'
const router = useRouter()

// 计算对方的头像
const peerAvatar = computed(() => {
  // 如果当前登录的是医生（在用户端查看），对方就是患者
  if (userStore.userInfo?.role === '1') {
    return props.order?.avatar || avatar
  }
  // 否则对方是医生
  return props.order?.doctor_avatar || avatar
})

const parsePrescription = (content: string) => {
  try {
    return JSON.parse(content)
  } catch {
    return { prescription_no: '', summary: content }
  }
}

const goPrescriptionDetail = (id: string | number) => {
  // 跳转到开药订单页或处方详情页
  // 这里可以根据实际路由调整，假设有一个处方详情页
  router.push(`/user/medicine-order?prescription_id=${id}`)
}

const buyPrescription = (id: string | number) => {
  // 跳转到确认支付页 (药品订单页)
  router.push(`/drugorder?prescription_id=${id}`)
}

const previewImage = (url: string) => {
  showImagePreview([url])
}

const formatTime = (time: string) => {
  if (!time) return ''
  const t = time.replace('T', ' ')
  return t.slice(11, 16)
}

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
  () => props.messageList,
  () => {
    scrollToBottom()
  },
  { deep: true, immediate: true },
)

// 模拟计算年龄
const getAge = (birthday: string) => {
  if (!birthday) return ''
  const birthDate = new Date(birthday)
  const today = new Date()
  let age = today.getFullYear() - birthDate.getFullYear()
  const m = today.getMonth() - birthDate.getMonth()
  if (m < 0 || (m === 0 && today.getDate() < birthDate.getDate())) {
    age--
  }
  return age
}

// 预览图片
const onPreviewImage = (pictures: string[], index: number = 0) => {
  showImagePreview({
    images: pictures,
    startPosition: index
  })
}

// 解析附件图片
const getAttachments = () => {
  const att = props.order?.attachments
  if (!att) return []
  if (Array.isArray(att)) return att
  try {
    return JSON.parse(att)
  } catch {
    return []
  }
}

// 暴露方法保持接口一致
defineExpose({
  getMessages: () => {
    console.log('获取消息列表')
  },
})
</script>

<style lang="less" scoped>
@import '@/styles/room.scss';

.room-message-container {
  /* 移除所有高度限制,让内容自然撑开 */
  width: 100%;
}

.msg-to {
  .content {
    .pao {
      background-color: #16c2a3;
      color: white;
    }
  }
}

// 处方卡片样式
.prescription-card {
  background-color: #fff;
  border-radius: 8px;
  width: 240px;
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
  .card-head {
    background-color: #eaf8f6;
    padding: 8px 12px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    .title { color: #16c2a3; font-weight: bold; font-size: 14px; }
    .no { color: #999; font-size: 10px; }
  }
  .card-body {
    padding: 12px;
    .summary { font-size: 14px; color: #333; margin: 0 0 12px; line-height: 1.4; }
    .footer { display: flex; justify-content: flex-end; }
  }
}

// 图片消息样式
.room-message-container .image-msg {
  margin-top: 5px;
  :deep(.van-image) {
    max-width: 150px;
    max-height: 200px;
    display: block;
  }
}

// 问诊信息卡片样式
.msg-illness {
  background-color: #fff;
  border-radius: 8px;
  padding: 15px;
  margin-bottom: 20px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);

  .patient {
    padding-bottom: 12px;
    margin-bottom: 15px;
  }

  .consultation-details {
    .label {
      color: #666;
      font-size: 14px;
      padding: 8px 0;
      font-weight: 500;
    }

    .content {
      color: #333;
      font-size: 14px;
      padding: 8px 0;
      line-height: 1.6;
      word-break: break-all;
    }

    .image-preview {
      width: 100%;
      overflow: hidden;

      .image-list-container {
        display: flex;
        overflow-x: auto;
        gap: 8px;
        width: 100%;
        /* 隐藏滚动条但保持滚动功能 */
        &::-webkit-scrollbar {
          display: none;
        }
        scrollbar-width: none; /* Firefox */
      }

      .preview-image-item {
        width: calc((100% - 16px) / 3);
        height: 80px;
        flex-shrink: 0;
        border-radius: 4px;
        overflow: hidden;
      }

      .no-image {
        color: #999;
      }
    }
  }
}
</style>

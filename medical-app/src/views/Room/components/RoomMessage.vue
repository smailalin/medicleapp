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
    <!-- 动态消息列表 -->
    <template v-for="msg in messageList" :key="msg.message_id">
      <!-- 发送文字 (用户发送) -->
      <div class="msg msg-to" v-if="msg.sender_type === 'USER'">
        <div class="content">
          <div class="time" v-if="msg.created_at">{{ formatTime(msg.created_at) }}</div>
          <div class="pao">{{ msg.content }}</div>
        </div>
        <van-image round :src="userStore.userInfo?.avatar || avatar" />
      </div>

      <!-- 接收文字 (医生发送) -->
      <div class="msg msg-from" v-else>
        <van-image round :src="props.order.doctor_avatar || avatar" />
        <div class="content">
          <div class="time" v-if="msg.created_at">{{ formatTime(msg.created_at) }}</div>
          <div class="pao">{{ msg.content }}</div>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { useUserStore } from '@/stores'
import { nextTick, watch } from 'vue'

const props = defineProps<{
  order: any
  messageList: any[]
}>()

const userStore = useUserStore()
const avatar = '/images/user.jpg'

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
const onPreviewImage = (pictures: string[]) => {
  console.log('预览图片', pictures)
}

// 解析附件图片 (返回空供演示)
const getAttachments = () => []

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
      .preview-link {
        color: #1989fa;
        cursor: pointer;
        text-decoration: underline;

        &:active {
          opacity: 0.7;
        }
      }

      .no-image {
        color: #999;
      }
    }
  }
}
</style>

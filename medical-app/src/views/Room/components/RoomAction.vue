<script setup lang="ts">
import { computed, ref } from 'vue'
import { userSendMessage, uploadChatImage } from '@/api/room'
import { useUserStore } from '@/stores'
import { showToast, showLoadingToast } from 'vant'

const userStore = useUserStore()
const role = computed(() => {
  return userStore.userInfo?.role === '0' ? 'USER' : 'DOCTOR'
})
const render_id = userStore.userInfo?.user_id
const props = defineProps<{
  order: any
}>()

const emit = defineEmits<{
  (e: 'send-message', msg: any): void
}>()

const text = ref('')

const sendText = async () => {
  if (!text.value.trim()) return

  // 调用api
  const res = (await userSendMessage({
    session_id: props.order.session_id,
    sender_type: role.value,
    sender_id: render_id as string,
    message_type: 'TEXT',
    content: text.value,
  })) as any

  if (res.code === 200) {
    emit('send-message', res.data)
    text.value = ''
  }
}

const sendImage = async (file: any) => {
  if (!file || !file.file) return

  const loading = showLoadingToast({
    message: '正在发送图片...',
    forbidClick: true,
  })

  try {
    // 1. 上传图片到服务器
    const uploadRes = (await uploadChatImage(file.file)) as any
    if (uploadRes.code === 200) {
      const filename = uploadRes.data.filename

      // 2. 发送消息记录
      const sendRes = (await userSendMessage({
        session_id: props.order.session_id,
        sender_type: role.value,
        sender_id: render_id as string,
        message_type: 'IMAGE',
        content: filename, // 存储文件名，后台会处理成完整 URL 并广播
      })) as any

      if (sendRes.code === 200) {
        emit('send-message', sendRes.data)
      }
    } else {
      showToast(uploadRes.message || '图片上传失败')
    }
  } catch (err) {
    console.error('发送图片失败:', err)
    showToast('发送图片失败')
  } finally {
    loading.close()
  }
}

const sendVideo = async (file: any) => {
  if (!file || !file.file) return

  const loading = showLoadingToast({
    message: '正在发送视频...',
    forbidClick: true,
  })

  try {
    // 1. 上传视频到服务器 (复用图片上传接口)
    const uploadRes = (await uploadChatImage(file.file)) as any
    if (uploadRes.code === 200) {
      const filename = uploadRes.data.filename

      // 2. 发送消息记录
      const sendRes = (await userSendMessage({
        session_id: props.order.session_id,
        sender_type: role.value,
        sender_id: render_id as string,
        message_type: 'VIDEO',
        content: filename,
      })) as any

      if (sendRes.code === 200) {
        emit('send-message', sendRes.data)
      }
    } else {
      showToast(uploadRes.message || '视频上传失败')
    }
  } catch (err) {
    console.error('发送视频失败:', err)
    showToast('发送视频失败')
  } finally {
    loading.close()
  }
}
</script>
<template>
  <template v-if="order.countdown > 0">
    <div class="room-action">
      <van-field
        v-model="text"
        type="text"
        class="input"
        :border="false"
        placeholder="问医生"
        autocomplete="off"
        @keyup.enter="sendText"
      >
        <template #button>
          <span v-if="text.trim()" class="send-text" @click="sendText">发送</span>
        </template>
      </van-field>
      <van-uploader :after-read="sendImage" :preview-image="false">
        <cp-icon name="consult-img" />
      </van-uploader>
      <van-uploader :after-read="sendVideo" accept="video/*" :preview-image="false">
         <van-icon name="video-o" size="24" />
      </van-uploader>
    </div>
  </template>
  <template v-else>
    <div class="room-action end-mask">
      <div class="end-text">问诊已结束</div>
    </div>
  </template>
</template>
<style lang="less" scoped>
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
  z-index: 1;
  box-sizing: border-box;
  .input {
    background-color: var(--cp-bg);
    border: none;
    border-radius: 25px;
    flex: 1;
    margin-right: 10px;
    padding: 4px 15px;
    :deep(.van-field__control) {
      padding: 0;
    }
  }
  .send-btn {
    padding: 0 15px;
    border-radius: 15px;
  }
  .send-text {
    color: var(--cp-primary);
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
</style>

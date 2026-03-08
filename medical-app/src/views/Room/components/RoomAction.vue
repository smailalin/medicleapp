<script setup lang="ts">
import { computed, ref } from 'vue'
import { userSendMessage } from '@/api/room'
import { useUserStore } from '@/stores'
const userStore = useUserStore()
const role = computed(() => {
  return userStore.userInfo?.role === '0' ? 'USER' : 'DOCTOR'
})
const render_id = userStore.userInfo?.user_id
const props = defineProps<{
  order: any
}>()

const emit = defineEmits<{
  (e: 'send-message'): void
}>()

const text = ref('')

const sendText = async () => {
  if (!text.value.trim()) return

  // 仅在本地清空并触发事件（虽然静态展示下可能不会有实时反馈，但保留交互结构）
  console.log('用户发送消息：', text.value)
  // 调用api
  const res = await userSendMessage({
    session_id: props.order.session_id,
    sender_type: role.value,
    sender_id: render_id as string,
    message_type: 'TEXT',
    content: text.value,
  })
  console.log(res)
  text.value = ''
  emit('send-message')
}

const sendImage = (file: any) => {
  console.log('发送图片', file)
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

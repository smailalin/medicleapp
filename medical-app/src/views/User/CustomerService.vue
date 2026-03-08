<template>
  <div class="customer-service">
    <cp-nav-bar title="人工客服" />

    <!-- 消息区域 -->
    <div class="chat-container">
      <div class="msg-list">
        <!-- 客服消息 -->
        <div class="msg-item service">
          <van-image round width="40" height="40" src="/images/service-avatar.png" />
          <div class="content">
            您好！我是您的专属健康客服，请问有什么可以帮您的？
          </div>
        </div>

        <!-- 用户消息 -->
        <div class="msg-item user">
          <div class="content">
            我想咨询一下关于健康测试的问题。
          </div>
          <van-image round width="40" height="40" :src="userStore.userInfo?.avatar || '/images/user.jpg'" />
        </div>
      </div>
    </div>

    <!-- 底部输入框 -->
    <div class="input-area">
      <van-field
        v-model="inputText"
        placeholder="请输入您要咨询的问题..."
        :border="false"
      >
        <template #extra>
          <van-button size="small" type="primary" class="send-btn">发送</van-button>
        </template>
      </van-field>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useUserStore } from '@/stores'

const userStore = useUserStore()
const inputText = ref('')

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
    padding: 20px 15px;

    .msg-list {
      .msg-item {
        display: flex;
        margin-bottom: 20px;
        align-items: flex-start;

        .content {
          max-width: 70%;
          padding: 10px 15px;
          font-size: 14px;
          line-height: 1.5;
          position: relative;
        }

        &.service {
          .content {
            background-color: #fff;
            color: #333;
            margin-left: 10px;
            border-radius: 0 15px 15px 15px;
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
  }

  .input-area {
    padding: 10px 15px;
    background-color: #fff;
    border-top: 1px solid #ebedf0;

    .send-btn {
      background-color: #16c2a3;
      border: none;
      padding: 0 15px;
    }
  }
}

// 适配底部避让
:deep(.van-field__control) {
  background-color: #f6f7f9;
  padding: 8px 12px;
  border-radius: 20px;
}
</style>

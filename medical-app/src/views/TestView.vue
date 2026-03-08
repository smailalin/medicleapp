<template>
  <div class="header">
    <p>test</p>
    <div>{{ userStore.userInfo }}</div>
    <van-button type="primary" @click="sendapi">click</van-button>
    <img src="@/icons/consult/alipay.svg" alt="" srcset="" />
    <!-- 测试精灵图 -->
    <cp-svg name="login-eye-off"></cp-svg>
    <div @click="test">提示</div>
  </div>
</template>

<script setup lang="ts">
// 引入用户状态管理
import { useUserStore } from '@/stores'
import { showFailToast } from 'vant'

const userStore = useUserStore()

async function sendapi() {}
function test() {
  showFailToast('返回失败')
}
</script>

<style scoped lang="less">
@primary-color: #1da57a;

.header {
  height: 100px;
  background-color: @primary-color;
  max-width: 375px;
  margin: 0 auto;
  padding: 10px;
  box-sizing: border-box;
  overflow-wrap: break-word;
  word-break: break-all;
  font-size: 16px;
}
</style>

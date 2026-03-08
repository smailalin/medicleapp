<script setup lang="ts">
defineProps<{
  order: any
}>()
</script>
<template>
  <!-- 等待接诊状态 status 为 1 (假设 1 为待接诊) -->
  <div class="room-status" v-if="order.status === '待接入'">
    <div class="wait">已通知医生尽快接诊，24小时内医生未回复将自动退款</div>
  </div>

  <!-- 咨询中状态 status 为 2 (假设 2 为进行中) -->
  <div class="room-status" v-else-if="order.status === '接诊中'">
    <div class="chat">
      <span>{{ order.status }}</span>
      <span>
        剩余时间：
        <van-count-down v-if="order.countdown > 0" :time="order.countdown * 1000" />
        <span v-else>已到期</span>
      </span>
    </div>
  </div>

  <!-- 已结束状态 status 为 3 (假设 3 为已结束) -->
  <div class="room-status" v-else>
    <div class="end"><van-icon name="passed" /> 已结束</div>
  </div>
</template>
<style lang="less" scoped>
.room-status {
  position: fixed;
  left: 0;
  top: 46px;
  height: 44px;
  width: 100%;
  background-color: #fff;
  font-size: 13px;
  z-index: 1;
  .wait {
    padding: 0 15px;
    background-color: #eaf8f6;
    height: 100%;
    line-height: 44px;
    text-align: center;
    color: #16c2a3;
  }
  .chat {
    height: 100%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 15px;
    span {
      &:first-child {
        color: var(--cp-primary);
      }
      &:last-child {
        color: var(--cp-text2);
        width: 130px;
        .van-count-down {
          display: inline;
        }
      }
    }
  }
  .end {
    display: flex;
    align-items: center;
    height: 44px;
    padding: 0 15px;
    font-weight: 500;
    .van-icon {
      font-size: 14px;
      margin-right: 4px;
      position: relative;
      top: 1px;
    }
  }
}
</style>

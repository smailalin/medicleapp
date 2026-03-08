<template>
  <div class="follow-doctor">
    <div class="head">
      <h3>推荐关注</h3>
      <div class="more">
        <router-link to="/user/follow">查看更多</router-link>
      </div>
    </div>
    <div class="content">
      <!-- :width="(149 / 375) * width" 动态监视宽度 -->
      <van-swipe
        class="my-swipe"
        :width="(149 / 375) * width"
        indicator-color="white"
        :loop="false"
      >
        <van-swipe-item v-for="(item, index) in doctorList" :key="index">
          <FollowCard :doctor="item" />
        </van-swipe-item>
      </van-swipe>
    </div>
  </div>
</template>

<script setup lang="ts">
import FollowCard from './FollowCard.vue'
import { computed, onMounted, ref } from 'vue'

// 获取窗口宽度
const width = ref(window.innerWidth)

import { useDoctorStore } from '@/stores/moduls/doctor'
const doctorStore = useDoctorStore()
const doctorList = computed(() => doctorStore.doctorList)
onMounted(async () => {
  doctorStore.getDoctors()
})
</script>

<style scoped lang="less">
.follow-doctor {
  height: 249px;
  padding: 19.5px 15px 15px;
  .head {
    display: flex;
    justify-content: space-between;
    align-items: baseline;
    h3 {
      font-size: 13px;
      color: #121826;
      font-weight: 400;
    }
    .more a {
      font-size: 13px;
      color: #c3c3c5;
    }
  }
  .content {
    margin-top: 10.5px;
    /* 修改 follow-card 的样式 */
    .follow-card {
      flex-shrink: 0; /* 防止缩放 */
      width: 134px;
      height: 189px;
      /* 其他样式保持不变 */
    }
  }
}
</style>

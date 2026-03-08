<template>
  <div class="message-list-page">
    <cp-nav-bar htitle="消息中心" :leftArrow="true" />

    <div class="list">
      <div class="item" v-for="item in sessionList" :key="item.id">
        <div class="left">
          <van-image width="44" height="44" round :src="item.avatar || defaultAvatar" fit="cover" />
        </div>
        <div class="center">
          <div class="row">
            <span class="name">{{ item.real_name }}</span>
            <span class="tag"
              >{{ item.gender === 'male' || item.gender === '1' ? '男' : '女' }} ·
              {{ calculateAge(item.birthday) }}岁</span
            >
          </div>
          <div class="row">
            <span class="illness">{{ item.illness || '暂无病情描述' }}</span>
          </div>
          <div class="row meta">
            <span>订单号：{{ item.order_no }}</span>
            <span class="status">{{ item.status }}</span>
          </div>
          <div class="row meta">
            <span
              >接诊时间：{{
                item.start_time ? item.start_time.replace('T', ' ').slice(0, 19) : ''
              }}</span
            >
          </div>
        </div>
        <div class="right">
          <van-button
            size="small"
            type="primary"
            round
            @click="goDetail(item.id, item.order_no, item.user_id, item.session_id)"
            >进入会话</van-button
          >
        </div>
      </div>
      <div v-if="!sessionList.length" class="empty">当前暂无接诊用户</div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useDoctorPortStore } from './stores/doctorport'
import { calculateAge } from '@/utils/calculateAge'
const doctorPortStore = useDoctorPortStore()

const router = useRouter()
const defaultAvatar = '/images/user.jpg'

// 列表数据
const sessionList = computed(() => (doctorPortStore?.acceptedSessions as any) || [])
const goDetail = (id: number, order_no: string, user_id: string, session_id: string) => {
  router.push({
    path: '/doctor/messageDetail',
    query: {
      id,
      order_no,
      user_id,
      session_id,
    },
  })
}
onMounted(async () => {
  await doctorPortStore.fetchAcceptedSessions()
})
</script>

<style scoped lang="less">
.message-list-page {
  min-height: 100vh;
  background-color: #f6f6f6;
  padding-top: 35px;

  .list {
    padding: 12px 15px 20px;

    .item {
      display: flex;
      align-items: center;
      padding: 12px;
      margin-bottom: 12px;
      border-radius: 12px;
      background-color: #ffffff;
      box-shadow: 0 0 8px rgba(0, 0, 0, 0.02);

      .left {
        margin-right: 10px;
      }

      .center {
        flex: 1;

        .row {
          display: flex;
          align-items: center;
          justify-content: space-between;
          margin-bottom: 4px;

          .name {
            font-size: 15px;
            font-weight: 600;
            color: #121826;
          }

          .tag {
            margin-left: 8px;
            font-size: 12px;
            color: #888;
          }

          .illness {
            font-size: 13px;
            color: #555;
          }

          .status {
            font-size: 12px;
            color: #16c2a3;
          }
        }

        .meta {
          font-size: 11px;
          color: #999;
        }
      }

      .right {
        margin-left: 8px;
      }
    }

    .empty {
      margin-top: 40px;
      text-align: center;
      font-size: 13px;
      color: #999;
    }
  }
}
</style>

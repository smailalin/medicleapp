<template>
  <div class="waiting-list-page">
    <cp-nav-bar htitle="待接诊列表" :leftArrow="true" />

    <div class="list">
      <div class="item" v-for="user in waitingUsers" :key="user.id">
        <div class="left">
          <van-image width="44" height="44" round :src="user.avatar || defaultAvatar" fit="cover" />
        </div>
        <div class="center">
          <div class="row">
            <span class="name">{{ user.name }}</span>
            <span class="tag">{{ user.gender }} · {{ user.age }}岁</span>
          </div>
          <div class="row">
            <span class="illness">{{ user.illness }}</span>
          </div>
          <div class="row meta">
            <span>提交时间：{{ user.time }}</span>
            <span>排队序号：{{ user.order }}</span>
          </div>
        </div>
        <div class="right">
          <van-button size="small" type="primary" round @click="acceptSessionUser(user.order_no)"
            >开始接诊</van-button
          >
        </div>
      </div>
      <div v-if="!waitingUsers.length" class="empty">当前暂无待接诊患者</div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted } from 'vue'
import { useDoctorPortStore } from './stores/doctorport'
import { calculateAge } from '@/utils/calculateAge'

const defaultAvatar = '/images/user.jpg'
const doctorPortStore = useDoctorPortStore()

// 在页面组件进行基础的数据处理
const waitingUsers = computed(() => {
  return doctorPortStore.waitingUsers.map((item: any, index: number) => {
    // 处理性别
    const gender =
      item.gender === 'male' || item.gender === '1'
        ? '男'
        : item.gender === 'female' || item.gender === '2'
          ? '女'
          : '未知'

    // 处理年龄
    const age = item.birthday ? calculateAge(item.birthday) : 0

    // 返回页面需要的结构
    return {
      id: item.id,
      name: item.real_name || '',
      user_id: item.user_id,
      gender,
      age,
      illness: item.illness || '',
      time: item.order_created_at || item.consultation_created_at || '',
      order: `第 ${index + 1} 位`,
      avatar: item.avatar || null,
      order_no: item.order_no,
    }
  })
})

const acceptSessionUser = async (order_no: string) => {
  await doctorPortStore.acceptSession(order_no)
}

onMounted(async () => {
  await doctorPortStore.fetchWaitingUsers()
})
</script>

<style scoped lang="less">
.waiting-list-page {
  min-height: 100vh;
  background-color: #f6f6f6;

  .tip {
    margin: 12px 15px 0;
    padding: 10px 12px;
    font-size: 12px;
    line-height: 1.5;
    color: #16c2a3;
    background-color: #eaf8f6;
    border-radius: 8px;
  }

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

<template>
  <div class="notify-page">
    <div class="notify-header">
      <h1 class="title">消息</h1>
    </div>

    <div class="notify-list">
      <div class="notify-item" v-for="item in notifyList" :key="item.id">
        <div class="avatar-wrapper">
          <van-image
            class="avatar"
            width="44"
            height="44"
            round
            :src="item.avatar || defaultAvatar"
            fit="cover"
          />
        </div>

        <div class="content" @click="goRoom(item.id, item.order_no)">
          <div class="row">
            <span class="name">{{ item.doctor_username }}医生</span>
            <span class="time">{{ item.created_at }}</span>
          </div>
          <div class="row preview">
            <span class="text">{{ item.hospital_name }}-{{ item.title }}</span>
          </div>
        </div>
      </div>

      <!-- <div v-if="!notifyList.length" class="empty">暂无消息</div> -->
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, computed } from 'vue'
import { useRoomStore } from '@/stores'
const roomStore = useRoomStore()
import { useRouter } from 'vue-router'
const router = useRouter()
defineOptions({
  name: 'NotifyPage',
})

const defaultAvatar = '/images/user.jpg'

const notifyList = computed(() => roomStore.roomList)

function goRoom(id: string, order_no: string) {
  console.log('goRoom params:', { id })
  router.push({
    path: '/room',
    query: {
      id,
      order_no,
    },
  })
}

onMounted(() => {
  roomStore.getRoomList()
})
</script>

<style scoped lang="less">
.notify-page {
  min-height: 100vh;
  padding: 0 0 16px; /* 将顶部 padding 改为 0 */
  background-color: #f6f6f6;
}

.notify-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 16px 12px;
  background-color: #fff;
  color: rgb(75, 202, 201);
  border-bottom: 1px solid #f0f0f0;
}

.notify-header .title {
  margin: 0;
  font-size: 20px;
  font-weight: 600;
}

.notify-list {
  padding: 0 12px;
  background-color: #ffffff; /* 消息底色改为白色 */
}

.notify-item {
  display: flex;
  padding: 12px 4px;
  border-bottom: 1px solid #f0f0f0;
}

.notify-item:last-child {
  border-bottom: none;
}

.avatar-wrapper {
  margin-right: 10px;
}

.avatar {
  border-radius: 50%;
}

.badge :deep(.van-badge__wrapper) {
  overflow: visible;
}

.badge :deep(.van-badge__content) {
  top: 0;
  right: 0;
}

.content {
  flex: 1;
  overflow: hidden;
}

.row {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.name {
  font-size: 15px;
  font-weight: 600;
  color: #121826;
}

.time {
  margin-left: 8px;
  font-size: 11px;
  color: #999;
}

.preview {
  margin-top: 4px;
}

.text {
  font-size: 13px;
  color: rgb(134, 134, 134);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.empty {
  padding: 40px 0;
  text-align: center;
  font-size: 13px;
  color: #999;
}
</style>

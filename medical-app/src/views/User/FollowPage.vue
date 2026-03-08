<template>
  <div class="follow-page">
    <cp-nav-bar title="我的关注" />
    <van-list
      v-model:loading="loading"
      :finished="finished"
      finished-text="没有更多了"
      @load="onLoad"
    >
      <div v-if="list.length > 0" class="follow-list">
        <div
          v-for="item in list"
          :key="item.user_id"
          class="follow-item van-hairline--bottom"
          @click="goDetail(item)"
        >
          <van-image round width="50" height="50" :src="item.avatar" />
          <div class="info">
            <div class="name-row">
              <span class="name">{{ item.username }}</span>
              <van-tag v-if="item.role === '1'" type="primary" plain size="small">医生</van-tag>
            </div>
            <div class="desc">{{ item.hospital_name || '普通用户' }} {{ item.title || '' }}</div>
          </div>
          <van-button size="small" round class="followed-btn" @click.stop="onToggleFollow(item)">
            已关注
          </van-button>
        </div>
      </div>
      <van-empty v-else-if="!loading" description="暂无关注" />
    </van-list>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { getFollowDoctors } from '@/api/doctor'
import { followDoctor } from '@/api/doctor'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'

const router = useRouter()
const list = ref<any[]>([])
const loading = ref(false)
const finished = ref(false)

const onLoad = async () => {
  try {
    const res = await getFollowDoctors()
    if (res.code === 200) {
      list.value = res.data
      finished.value = true
    }
  } catch (error) {
    console.error('获取关注列表失败:', error)
  } finally {
    loading.value = false
  }
}

const goDetail = (item: any) => {
  if (item.role === '1') {
    router.push(`/doctor/detail/${item.user_id}`)
  } else {
    // 暂跳转到统一详情页
    router.push(`/doctor/detail/${item.user_id}`)
  }
}

const onToggleFollow = async (item: any) => {
  try {
    const res = await followDoctor(item.user_id)
    if (res.code === 200) {
      showToast(res.message)
      // 如果取消关注，从列表中移除
      if (!res.data.isFollowing) {
        list.value = list.value.filter((i) => i.user_id !== item.user_id)
      }
    }
  } catch (error) {
    console.error('取关失败:', error)
  }
}
</script>

<style scoped lang="less">
.follow-page {
  background-color: #fff;
  min-height: 100vh;
}
.follow-list {
  padding: 0 15px;
}
.follow-item {
  display: flex;
  align-items: center;
  padding: 15px 0;
  gap: 12px;

  .info {
    flex: 1;
    .name-row {
      display: flex;
      align-items: center;
      gap: 6px;
      margin-bottom: 4px;
      .name {
        font-size: 16px;
        font-weight: 500;
        color: #333;
      }
    }
    .desc {
      font-size: 13px;
      color: #999;
    }
  }

  .followed-btn {
    border: 1px solid #e5e5e5;
    background-color: #f5f5f5;
    color: #999;
    font-size: 12px;
    height: 28px;
    padding: 0 12px;
  }
}
</style>

<template>
  <div class="tabbar">
    <van-tabbar v-model="active" fixed v-if="roleList == '0'">
      <van-tabbar-item icon="home-o" to="/main/home">
        首页
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-index-active' : 'home-index-default'"></cp-svg>
        </template>
      </van-tabbar-item>
      <van-tabbar-item icon="search" to="/main/article">
        健康中心
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-article-active' : 'home-article-default'"></cp-svg>
        </template>
      </van-tabbar-item>
      <van-tabbar-item icon="search" to="/main/ai">
        AI问诊
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-article-active' : 'home-article-default'"></cp-svg>
        </template>
      </van-tabbar-item>
      <van-tabbar-item icon="friends-o" to="/main/notify">
        消息中心
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-notice-active' : 'home-notice-default'"></cp-svg>
        </template>
      </van-tabbar-item>
      <van-tabbar-item icon="setting-o" to="/main/user">
        我的
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-mine-active' : 'home-mine-default'"></cp-svg>
        </template>
      </van-tabbar-item>
    </van-tabbar>

    <van-tabbar v-model="active" fixed v-if="roleList == '1'">
      <van-tabbar-item icon="home-o" to="/Doctor/waitingList">
        待接诊
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-index-active' : 'home-index-default'"></cp-svg>
        </template>
      </van-tabbar-item>
      <van-tabbar-item icon="search" to="/Doctor/healthCenter">
        健康中心
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-article-active' : 'home-article-default'"></cp-svg>
        </template>
      </van-tabbar-item>
      <van-tabbar-item icon="friends-o" to="/Doctor/messageList">
        消息中心
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-notice-active' : 'home-notice-default'"></cp-svg>
        </template>
      </van-tabbar-item>
      <van-tabbar-item icon="setting-o" to="/Doctor/myPage">
        我的
        <template #icon="prop">
          <cp-svg :name="prop.active ? 'home-mine-active' : 'home-mine-default'"></cp-svg>
        </template>
      </van-tabbar-item>
    </van-tabbar>
  </div>
</template>

<script setup lang="ts">
import { ref, watch, computed, onMounted, toRaw } from 'vue'
import { useUserStore } from '@/stores'
const userStore = useUserStore()
const active = ref(Number(localStorage.getItem('active')) || 0)
// 动态渲染tabbar
const roleList = computed(() => userStore?.userInfo?.role)
watch(active, (newVal: number) => {
  localStorage.setItem('active', newVal.toString())
})
onMounted(() => {
  console.log(toRaw(userStore.userInfo))
  console.log(roleList.value)
})
</script>

<style scoped lang="less"></style>

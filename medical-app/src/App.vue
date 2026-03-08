<script setup lang="ts">
import { RouterView } from 'vue-router'
import { watch } from 'vue'
import { useUserStore, useArticleStore, useDepartmentStore, useAddressStore } from '@/stores'
import { useRoomStore } from '@/stores/moduls/room'
import { connect, disconnect } from '@/utils/socket'

const userStore = useUserStore()
const articleStore = useArticleStore()
const departmentStore = useDepartmentStore()
const addressStore = useAddressStore()
const roomStore = useRoomStore()

// 初始化全局数据
const initData = () => {
  // 1. 公共数据（无论角色都需要）
  userStore.getUserInfo()
  articleStore.loadMore()

  const role = userStore.userInfo?.role
  if (role === '1') {
    // 2. 只有医生执行的逻辑
  } else {
    userStore.getFamilyFiles()
    departmentStore.getDepartmentList()
    departmentStore.getsubDepartmentList()
    userStore.getFollowDoctors()
    addressStore.getUserAddressList()
    roomStore.getRoomList()
  }
  connect()
}

// 监听 token 变化
watch(
  () => userStore.userInfo?.token,
  (newToken) => {
    if (newToken) {
      // 有 token 且是刚登录或刷新页面，执行初始化
      initData()
    } else {
      // token 消失（登出），执行清理
      disconnect()
    }
  },
  { immediate: true },
)
</script>

<template>
  <RouterView />
</template>

<style scoped>
#app {
  max-width: 375px;
  margin: 0 auto;
  overflow-x: hidden;
}

header {
  line-height: 1.5;
  max-height: 100vh;
  max-width: 375px;
  margin: 0 auto;
}

.logo {
  display: block;
  margin: 0 auto 2rem;
}

nav {
  width: 100%;
  font-size: 12px;
  text-align: center;
  margin-top: 2rem;
}

nav a.router-link-exact-active {
  color: var(--color-text);
}

nav a.router-link-exact-active:hover {
  background-color: transparent;
}

nav a {
  display: inline-block;
  padding: 0 1rem;
  border-left: 1px solid var(--color-border);
}

nav a:first-of-type {
  border: 0;
}

@media (min-width: 1024px) {
  header {
    display: flex;
    place-items: center;
    padding-right: calc(var(--section-gap) / 2);
  }

  .logo {
    margin: 0 2rem 0 0;
  }

  header .wrapper {
    display: flex;
    place-items: flex-start;
    flex-wrap: wrap;
  }

  nav {
    text-align: left;
    margin-left: -1rem;
    font-size: 1rem;

    padding: 1rem 0;
    margin-top: 1rem;
  }
}
</style>

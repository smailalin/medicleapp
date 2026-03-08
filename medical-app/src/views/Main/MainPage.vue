<template>
  <router-view v-slot="{ Component }">
    <keep-alive :include="['HomePage', 'ArticlePage', 'NotifyPage', 'UserPage']">
      <component :is="Component" />
    </keep-alive>
  </router-view>
  <cp-tab-bar></cp-tab-bar>
</template>

<script setup lang="ts">
import { RouterView } from 'vue-router'
</script>

<style scoped lang="less">
.tab-bar {
  padding: 102.12px;
}
</style>

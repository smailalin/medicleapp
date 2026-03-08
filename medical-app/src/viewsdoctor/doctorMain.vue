<template>
  <div class="doctor-main-page">
    <router-view />
    <cp-tab-bar></cp-tab-bar>
  </div>
</template>

<script setup lang="ts">
import { RouterView } from 'vue-router'
</script>

<style scoped lang="less">
.doctor-main-page {
  padding-bottom: 50px;
}
</style>

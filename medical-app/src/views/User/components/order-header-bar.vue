<template>
  <van-tabbar v-model="active" :fixed="false">
    <van-tabbar-item name="home">待付款</van-tabbar-item>
    <van-tabbar-item name="search">待发货</van-tabbar-item>
    <van-tabbar-item name="friends">待收货</van-tabbar-item>
    <van-tabbar-item name="setting">全部</van-tabbar-item>
  </van-tabbar>
</template>

<script lang="ts" setup>
import { ref } from 'vue'
const active = ref(0)
</script>

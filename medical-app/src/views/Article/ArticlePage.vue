<template>
  <div class="article-page">
    <!-- 1. 顶部搜索栏 -->
    <div class="search-box">
      <van-search
        v-model="searchValue"
        shape="round"
        background="#fff"
        placeholder="搜索健康知识、疾病预防..."
      />
    </div>

    <!-- 2. 分类标签栏 -->
    <van-tabs v-model:active="activeTab" shrink sticky color="#16C2A3" title-active-color="#16C2A3">
      <van-tab v-for="tab in tabs" :key="tab.id" :title="tab.name" :name="tab.id"> </van-tab>
    </van-tabs>
    <ArticleItem></ArticleItem>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import ArticleItem from './ArticleItem.vue'

// 定义组件名称,用于 keep-alive 的 include 匹配
defineOptions({
  name: 'ArticlePage',
})

import { onActivated, nextTick } from 'vue'
import { onBeforeRouteLeave } from 'vue-router'

// 记录滚动位置
const scrollTop = ref(0)

// 使用路由守卫，在跳转前一刻保存位置（比 onDeactivated 更准）
onBeforeRouteLeave((to, from, next) => {
  scrollTop.value =
    window.pageYOffset || document.documentElement.scrollTop || document.body.scrollTop
  console.log('路由离开，保存准确滚动位置:', scrollTop.value)
  next()
})

onActivated(async () => {
  // 等待 DOM 更新完毕
  await nextTick()
  console.log('进入 ArticlePage, 准备恢复位置:', scrollTop.value)
  if (scrollTop.value > 0) {
    window.scrollTo({
      top: scrollTop.value,
      behavior: 'instant', // 瞬间到位
    })
  }
})

// 搜索关键词
const searchValue = ref('')

// 当前激活的标签
const activeTab = ref(0)

// 模拟标签数据
const tabs = [
  { id: 0, name: '全部' },
  { id: 1, name: '疾病预防' },
  { id: 2, name: '健康饮食' },
  { id: 3, name: '运动健身' },
  { id: 4, name: '心理健康' },
  { id: 5, name: '母婴护理' },
]
</script>

<style scoped lang="less">
.article-page {
  background-color: #f6f7f9;
  min-height: 100vh;
  margin-bottom: 50px;
  .search-box {
    padding: 0 10px;
    background-color: #fff;
  }

  // 深度选择器修改 vant tab 样式以匹配设计图
  :deep(.van-tabs__nav) {
    background-color: #f6f7f9;
  }
  :deep(.van-tab) {
    padding: 0 15px;
    color: #999;
  }
  :deep(.van-tab--active) {
    font-weight: 500;
  }
  :deep(.van-tabs__line) {
    bottom: 20px;
  }
}
</style>

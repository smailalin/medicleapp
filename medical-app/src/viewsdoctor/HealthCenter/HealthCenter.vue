<template>
  <div class="health-center-page">
    <cp-nav-bar title="健康中心" />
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

    <!-- 复用文章列表项组件 -->
    <ArticleItem />

    <!-- 悬浮加号按钮 -->
    <div class="publish-btn" @click="$router.push('/doctor/publishArticle')">
      <van-icon name="plus" />
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import ArticleItem from '@/views/Article/ArticleItem.vue'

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
.health-center-page {
  background-color: #f6f7f9;
  min-height: 100vh;
  padding-bottom: 60px;

  .search-box {
    padding: 0 10px;
    background-color: #fff;
  }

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

  .publish-btn {
    position: fixed;
    right: 20px;
    bottom: 80px;
    width: 50px;
    height: 50px;
    background-color: #16c2a3;
    border-radius: 50%;
    display: flex;
    justify-content: center;
    align-items: center;
    color: #fff;
    font-size: 24px;
    box-shadow: 0 4px 12px rgba(22, 194, 163, 0.4);
    z-index: 99;
    transition: transform 0.2s;

    &:active {
      transform: scale(0.9);
    }
  }
}
</style>

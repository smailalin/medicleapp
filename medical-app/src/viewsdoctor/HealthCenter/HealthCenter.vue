<template>
  <div class="health-center-page">
    <cp-nav-bar title="健康中心" />

    <div class="search-box">
      <van-search
        v-model="searchValue"
        shape="round"
        background="#fff"
        placeholder="搜索健康知识、疾病预防..."
      />
    </div>

    <van-tabs v-model:active="activeTab" shrink sticky color="#16C2A3" title-active-color="#16C2A3">
      <van-tab v-for="tab in tabs" :key="tab.id" :title="tab.name" :name="tab.id" />
    </van-tabs>

    <ArticleItem />

    <div class="publish-btn" @click="$router.push('/doctor/publishArticle')">
      <van-icon name="plus" />
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import ArticleItem from '@/views/Article/ArticleItem.vue'
import { getcategories } from '@/api/article'
import { useArticleStore } from '@/stores'

type TabItem = {
  id: number
  name: string
}

const articleStore = useArticleStore()
const searchValue = ref('')
const activeTab = ref(0)
const tabs = ref<TabItem[]>([
  { id: 0, name: '全部' },
  { id: 1, name: '疾病预防' },
  { id: 2, name: '健康饮食' },
  { id: 3, name: '运动健身' },
  { id: 4, name: '心理健康' },
  { id: 5, name: '母婴护理' },
])

const loadCategories = async () => {
  try {
    const res = await getcategories()
    if (res.code === 200 && Array.isArray(res.data) && res.data.length) {
      tabs.value = [{ id: 0, name: '全部' }, ...res.data.map((item: any) => ({ id: item.id, name: item.name }))]
    }
  } catch (error) {
    console.error('加载分类失败:', error)
  }
}

watch(
  activeTab,
  async (tabId) => {
    const typeId = Number(tabId)
    articleStore.setCategory(typeId > 0 ? typeId : null)
    await articleStore.loadMore()
  },
  { immediate: true },
)

onMounted(async () => {
  await loadCategories()
})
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

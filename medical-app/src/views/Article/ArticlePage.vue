<template>
  <div class="article-page">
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
  </div>
</template>

<script setup lang="ts">
import { ref, watch, onMounted } from 'vue'
import { onActivated, nextTick } from 'vue'
import { onBeforeRouteLeave } from 'vue-router'
import ArticleItem from './ArticleItem.vue'
import { getcategories } from '@/api/article'
import { useArticleStore } from '@/stores'

defineOptions({
  name: 'ArticlePage',
})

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

const scrollTop = ref(0)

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

onBeforeRouteLeave((to, from, next) => {
  scrollTop.value =
    window.pageYOffset || document.documentElement.scrollTop || document.body.scrollTop
  next()
})

onActivated(async () => {
  await nextTick()
  if (scrollTop.value > 0) {
    window.scrollTo({ top: scrollTop.value, behavior: 'instant' })
  }
})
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

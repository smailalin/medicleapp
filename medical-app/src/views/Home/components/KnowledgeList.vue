<template>
  <FollowDoctor v-show="props.name === 'follow'"></FollowDoctor>
  <ArticleItem
    :list="dataList"
    :external-loading="loading"
    :external-finished="finished"
    @load="onLoad"
  />
</template>

<script setup lang="ts">
import ArticleItem from '@/views/Article/ArticleItem.vue'
import { ref } from 'vue'
import { fetchArticlePage } from '@/api/home'
import { getfollowdoctorarticle } from '@/api/article'
import FollowDoctor from './FollowDoctor.vue'
import type { knowledgeData } from '@/types/home'
import type { ArticleItem as ArticleItemType } from '@/types/article'

const dataList = ref<ArticleItemType[]>([])
const props = defineProps<{
  name: knowledgeData
}>()
const currentPage = ref(0)
const loading = ref(false)
const finished = ref(false)

const onLoad = async () => {
  currentPage.value += 1

  try {
    if (props.name === 'follow') {
      // 关注医生的文章
      const res = await getfollowdoctorarticle(currentPage.value, 10)
      const rows = res.data || []
      if (rows.length === 0 || rows.length < 10) {
        finished.value = true
      }
      dataList.value.push(...rows)
    } else {
      // 推荐 / 分类文章
      const { data } = await fetchArticlePage(currentPage.value, props.name)
      if (data.code === 10001) {
        finished.value = true
        loading.value = false
        return
      }
      const list = data.data?.list || []
      const total = data.data?.total || 0
      dataList.value.push(...list)
      if (dataList.value.length >= total) {
        finished.value = true
      }
    }
  } catch (error) {
    console.error('加载文章失败:', error)
    finished.value = true
  } finally {
    loading.value = false
  }
}
</script>

<style scoped lang="less"></style>

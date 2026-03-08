<template>
  <FollowDoctor v-show="props.name === 'follow'"></FollowDoctor>
  <van-list
    v-model:loading="loading"
    :finished="finished"
    finished-text="没有更多了"
    @load="onLoad"
  >
    <!-- 每条文章信息 -->
    <KnowledgeCard v-for="(item, index) in dataList" :key="index" :data="item"></KnowledgeCard>
  </van-list>
</template>

<script setup lang="ts">
import KnowledgeCard from './KnowledgeCard.vue'
import { ref } from 'vue'
import { fetchArticlePage } from '@/api/home'
import { getfollowdoctorarticle } from '@/api/article'
import FollowDoctor from './FollowDoctor.vue'
import type { knowledgeData, knowledgeDataReturn } from '@/types/home'
const dataList = ref<knowledgeDataReturn[]>([])
const props = defineProps<{
  name: knowledgeData
}>()
const currentPage = ref(0)
const loading = ref(false)
const finished = ref(false)

const onLoad = async () => {
  currentPage.value += 1

  // 根据 props.name 判断调用哪个接口
  if (props.name === 'follow') {
    const { data } = await getfollowdoctorarticle(currentPage.value, 10)
    // 根据实际情况映射数据字段以适配 KnowledgeCard
    const mappedRows = (data.data || []).map((item: any) => ({
      ...item,
      doctor: item.username, // 映射 doctor 字段
      comment_count: item.commont_count, // 映射评论数字段
      // 如果 KnowledgeCard 需要完整头像路径，这里可能需要根据实际情况调整，
      // 假设 KnowledgeCard 内部自己拼了 url，或者这里返回的就是完整 url。
      // 注意：KnowledgeCard 内部写了 `http://127.0.0.1:3000/images/${data.avatar}`
      // 而 api 返回的 avatar 可能是已经处理过的完全路径也可能是文件名
      // 这里暂时透传，如果显示有问题可能需要调整 avatar 字段
    }))

    if (mappedRows.length === 0) {
      finished.value = true
    } else {
      dataList.value.push(...mappedRows)
    }
    // 如果返回的数据少于页大小，说明没有更多了
    if (mappedRows.length < 10) {
      finished.value = true
    }
  } else {
    // 推荐列表逻辑
    const { data } = await fetchArticlePage(currentPage.value, props.name)
    if (data.code === 10001) {
      finished.value = true
      loading.value = false
      return
    }
    dataList.value.push(...data.data?.rows)
    if (dataList.value.length === data.data.pagination.total) {
      finished.value = true
    }
  }

  loading.value = false
}
</script>

<style scoped lang="less"></style>

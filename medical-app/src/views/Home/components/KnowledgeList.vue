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
    const res = await getfollowdoctorarticle(currentPage.value, 10)
    // 根据 props.name 判断调用哪个接口
    const mappedRows = (res.data || []).map((item: any) => ({
      ...item,
      doctor: item.username, // 映射 doctor 字段
      doctor_title: item.hospital_name ? `${item.hospital_name} ${item.doctor_title || ''}` : item.doctor_title,
      comment_count: item.commont_count, // 映射评论数字段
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

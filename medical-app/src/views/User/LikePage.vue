<template>
  <div class="like-page">
    <cp-nav-bar htitle="我的喜欢" />

    <van-list
      v-model:loading="loading"
      :finished="finished"
      finished-text="没有更多了"
      @load="onLoad"
    >
      <div v-if="list.length > 0" class="like-list">
        <div v-for="item in list" :key="item.id" class="like-item" @click="goDetail(item.id)">
          <van-image
            v-if="item.image_urls?.length"
            :src="item.image_urls[0]"
            width="100"
            height="80"
            radius="8"
            fit="cover"
            class="cover"
          />
          <div class="info">
            <h3 class="title">{{ item.title }}</h3>
            <p class="desc">{{ item.content }}</p>
            <div class="meta">
              <span>{{ item.like_count }} 点赞</span>
              <span>{{ item.commont_count }} 评论</span>
              <span>{{ item.created_at }}</span>
            </div>
          </div>
        </div>
      </div>

      <van-empty v-else-if="!loading" description="暂无喜欢文章" />
    </van-list>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { getlikearticle } from '@/api/article'
import type { ArticleItem } from '@/types/article'

const router = useRouter()
const list = ref<ArticleItem[]>([])
const loading = ref(false)
const finished = ref(false)

const onLoad = async () => {
  if (finished.value) {
    loading.value = false
    return
  }

  try {
    const res = (await getlikearticle()) as any
    if (res.code === 200) {
      list.value = Array.isArray(res.data) ? res.data : []
    }
  } catch (error) {
    console.error('获取喜欢文章失败:', error)
  } finally {
    finished.value = true
    loading.value = false
  }
}

const goDetail = (id: number) => {
  router.push({
    path: '/article/detail',
    query: { id: String(id) },
  })
}
</script>

<style scoped lang="less">
.like-page {
  min-height: 100vh;
  background: #f7f8fa;
}

.like-list {
  padding: 12px;
}

.like-item {
  display: flex;
  gap: 12px;
  padding: 12px;
  margin-bottom: 10px;
  background: #fff;
  border-radius: 10px;

  .cover {
    flex-shrink: 0;
  }

  .info {
    flex: 1;
    min-width: 0;

    .title {
      margin: 0;
      font-size: 16px;
      color: #222;
      line-height: 1.4;
      display: -webkit-box;
      -webkit-line-clamp: 2;
      line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
    }

    .desc {
      margin: 8px 0;
      font-size: 13px;
      color: #666;
      line-height: 1.5;
      display: -webkit-box;
      -webkit-line-clamp: 2;
      line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
    }

    .meta {
      display: flex;
      gap: 10px;
      font-size: 12px;
      color: #999;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
  }
}
</style>


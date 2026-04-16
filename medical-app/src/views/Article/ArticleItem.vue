<template>
  <van-list
    v-model:loading="loading"
    :finished="finished"
    finished-text="没有更多了"
    @load="onLoad"
  >
    <!-- 文章列表 -->
    <div class="article-list">
      <div class="article-item" v-for="item in articleList" :key="item.id">
        <!-- 1. 顶部：头像 + 作者信息 + 关注按钮 -->
        <div class="article-header">
          <div class="author-info" @click="$router.push(`/doctor/detail/${item.author_user_id}`)">
            <van-image round width="48" height="48" :src="item.avatar" class="avatar" />
            <div class="author-detail">
              <div class="name">{{ item.username }}</div>
              <div class="hospital-info">{{ formatHospitalInfo(item) }}</div>
            </div>
          </div>
          <van-button
            v-if="item.author_user_id !== userStore.userInfo?.user_id"
            size="small"
            round
            class="follow-btn"
            :class="{ followed: item.is_followed }"
            :loading="followLoading === item.author_user_id"
            @click.stop="toggleFollow(item)"
          >
            {{ item.is_followed ? '已关注' : '+ 关注' }}
          </van-button>
        </div>

        <!-- 2. 标题 -->
        <h3 class="title" @click="goDetail(item.id)">{{ item.title }}</h3>

        <!-- 3. 标签 -->
        <div class="tags" v-if="item.keyword">
          <span class="tag"># {{ item.keyword }}</span>
        </div>

        <!-- 4. 摘要 -->
        <p class="desc" @click="goDetail(item.id)">{{ item.content }}</p>

        <!-- 5. 图片区域 -->
        <div
          class="imgs"
          :class="{ 'imgs-single': item.image_urls?.length === 1 }"
          v-if="item.image_urls && item.image_urls.length"
          @click="goDetail(item.id)"
        >
          <van-image
            v-for="(img, index) in item.image_urls.slice(0, 3)"
            :key="index"
            :width="item.image_urls.length === 1 ? '100%' : '110'"
            :height="item.image_urls.length === 1 ? '180' : '110'"
            fit="cover"
            radius="8"
            :src="img"
            class="img-item"
          />
        </div>

        <!-- 6. 底部交互区域：收藏 + 评论 -->
        <div class="article-footer">
          <div class="action-item">
            <span class="count">{{ item.view_count }}</span>
            <span class="label">浏览量</span>
          </div>
          <div class="action-item">
            <span class="count">{{ item.like_count }}</span>
            <span class="label">点赞</span>
          </div>
        </div>
      </div>
    </div>
  </van-list>
</template>

<script setup lang="ts">
import { onMounted, computed, ref } from 'vue'
import { useRouter } from 'vue-router'
import { useArticleStore, useUserStore } from '@/stores'
import { followDoctor } from '@/api/doctor'
import { showToast } from 'vant'
import type { ArticleItem as ArticleItemType } from '@/types/article'

const props = defineProps<{
  list?: ArticleItemType[]
  externalLoading?: boolean
  externalFinished?: boolean
}>()

const emit = defineEmits<{
  (e: 'load'): void
}>()

const router = useRouter()
const articleStore = useArticleStore()
const userStore = useUserStore()

// 文章列表数据：优先使用外部传入，否则使用 store
const articleList = computed(() => props.list || articleStore.articleList)

// 格式化医院职称信息
const formatHospitalInfo = (item: ArticleItemType) => {
  const parts = [item.hospital_name, item.doctor_title].filter(Boolean)
  return parts.length > 0 ? parts.join(' ') : '健康达人'
}

// 关注操作的 loading 状态
const followLoading = ref('')

const toggleFollow = async (item: ArticleItemType) => {
  if (!userStore.userInfo?.token) {
    showToast('请先登录')
    return router.push('/login')
  }

  followLoading.value = item.author_user_id
  try {
    const res = await followDoctor(item.author_user_id)
    if (res.code === 200) {
      showToast(res.message)
      // 同步当前列表中所有该作者的文章状态
      const targetList = props.list || articleStore.articleList
      targetList.forEach((article) => {
        if (article.author_user_id === item.author_user_id) {
          article.is_followed = res.data.isFollowing
        }
      })
    }
  } catch (error) {
    console.error('关注失败:', error)
  } finally {
    followLoading.value = ''
  }
}

// loading 和 finished：外部传入时用外部的，否则用 store 的
const loading = computed(() => props.externalLoading ?? articleStore.loading)
const finished = computed(() => props.externalFinished ?? articleStore.finished)

const onLoad = async () => {
  if (props.list) {
    // 外部数据模式，触发 load 事件让父组件处理
    emit('load')
  } else {
    articleStore.loadMore()
  }
}

const goDetail = (id: number) => {
  router.push({
    path: '/article/detail',
    query: { id: String(id) },
  })
}
onMounted(async () => {})
</script>

<style scoped lang="less">
.article-list {
  padding: 0;
  background-color: #f5f5f5;

  .article-item {
    background-color: #fff;
    padding: 16px;
    margin-bottom: 10px;
    transition: background-color 0.2s;

    &:active {
      background-color: #fafafa;
    }

    // 1. 顶部作者信息区域
    .article-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 12px;

      .author-info {
        display: flex;
        align-items: center;
        gap: 10px;
        flex: 1;

        .avatar {
          flex-shrink: 0;
        }

        .author-detail {
          flex: 1;
          min-width: 0;

          .name {
            font-size: 15px;
            color: #333;
            font-weight: 500;
            margin-bottom: 2px;
          }

          .hospital-info {
            font-size: 12px;
            color: #999;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
          }
        }
      }

      .follow-btn {
        flex-shrink: 0;
        width: 72px;
        height: 28px;
        padding: 0;
        border: none;
        background-color: #16c2a3;
        color: #fff;
        font-size: 12px;
        border-radius: 14px;
        font-weight: 500;

        &.followed {
          background-color: #f5f5f5;
          color: #999;
          border: 1px solid #e5e5e5;
        }

        &:active {
          opacity: 0.8;
        }
      }
    }

    // 2. 标题
    .title {
      font-size: 17px;
      color: #1a1a1a;
      font-weight: 600;
      line-height: 1.5;
      margin-bottom: 8px;
      // 最多显示两行
      display: -webkit-box;
      -webkit-line-clamp: 2;
      line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
      word-break: break-word;
    }

    // 3. 标签
    .tags {
      margin-bottom: 8px;

      .tag {
        display: inline-block;
        color: #16c2a3;
        font-size: 14px;
        font-weight: 500;
      }
    }

    // 4. 摘要
    .desc {
      font-size: 14px;
      color: #666;
      line-height: 1.6;
      margin-bottom: 12px;
      // 最多显示两行
      display: -webkit-box;
      -webkit-line-clamp: 2;
      line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
      word-break: break-word;
    }

    // 5. 图片区域
    .imgs {
      display: flex;
      gap: 8px;
      margin-bottom: 12px;

      .img-item {
        flex-shrink: 0;
        border-radius: 8px;
        overflow: hidden;
      }

      // 单图布局
      &.imgs-single {
        .img-item {
          width: 100%;
        }
      }
    }

    // 6. 底部交互区域
    .article-footer {
      display: flex;
      align-items: center;
      gap: 30px;
      padding-top: 8px;
      border-top: 1px solid #f0f0f0;

      .action-item {
        display: flex;
        align-items: center;
        gap: 4px;
        font-size: 13px;
        color: #999;
        cursor: pointer;
        transition: color 0.2s;

        .count {
          font-weight: 500;
        }

        .label {
          font-weight: 400;
        }

        &:active {
          color: #16c2a3;
        }
      }
    }
  }
}
</style>

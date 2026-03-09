<template>
  <div class="article-detail">
    <van-nav-bar
      :title="articleDetail?.title || '文章详情'"
      left-arrow
      fixed
      placeholder
      @click-left="goBack"
    />

    <div v-if="loading" class="loading-wrapper">
      <van-loading type="spinner" size="40px" vertical>加载中...</van-loading>
    </div>

    <van-empty v-else-if="!articleDetail" description="文章不存在" />

    <template v-else>
      <div class="article-content">
        <h1 class="article-title">{{ articleDetail.title }}</h1>

        <div class="author-info">
          <van-image round width="40" height="40" :src="articleDetail.avatar" class="avatar" />
          <div class="author-text">
            <span class="author-name">{{ articleDetail.username }}</span>
            <span class="publish-time">{{ articleDetail.created_at }}</span>
          </div>
        </div>

        <div class="stats-info">
          <span class="stat-item">
            <van-icon name="eye-o" />
            {{ articleDetail.view_count }} 阅读
          </span>
          <span class="stat-item">
            <van-icon name="like-o" />
            {{ articleDetail.like_count }} 点赞
          </span>
          <span class="stat-item">
            <van-icon name="comment-o" />
            {{ articleDetail.commont_count }} 评论
          </span>
        </div>

        <div v-if="articleDetail.keyword" class="tags-wrapper">
          <van-tag type="primary" plain>{{ articleDetail.keyword }}</van-tag>
        </div>

        <van-divider />

        <div class="article-body">
          <p>{{ articleDetail.content }}</p>
        </div>

        <div v-if="articleDetail.image_urls?.length" class="article-images">
          <van-image
            v-for="(img, index) in articleDetail.image_urls"
            :key="img"
            :src="img"
            fit="cover"
            radius="8"
            class="article-img"
            @click="previewImage(index)"
          />
        </div>

        <div class="bottom-action">
          <van-button
            :icon="articleDetail.is_liked ? 'like' : 'like-o'"
            size="small"
            :class="{ 'active-button': articleDetail.is_liked }"
            @click="handleLike"
          >
            点赞
          </van-button>
          <van-button
            :icon="articleDetail.is_collected ? 'star' : 'star-o'"
            size="small"
            :class="{ 'active-button': articleDetail.is_collected }"
            @click="handleCollect"
          >
            收藏
          </van-button>
          <van-button icon="share-o" size="small" @click="handleShare">分享</van-button>
        </div>
      </div>

      <div class="comment-section">
        <div class="comment-header">
          <span class="comment-title">评论</span>
          <span class="comment-count">{{ commentList.length }} 条</span>
        </div>

        <van-list
          v-model:loading="commentLoading"
          :finished="commentFinished"
          finished-text="没有更多了"
          @load="getarticleCommentList"
        >
          <div v-if="commentList.length > 0" class="comment-list">
            <div v-for="item in commentList" :key="item.id" class="comment-item">
              <van-image round width="36" height="36" :src="item.avatar" class="comment-avatar" />
              <div class="comment-content">
                <div class="comment-user">
                  <span class="user-name">{{ item.username }}</span>
                  <span class="comment-time">{{ item.created_at }}</span>
                </div>
                <p class="comment-text">{{ item.content }}</p>
                <div class="comment-actions">
                  <span class="action-item" @click="handleLikeComment(item.id)">
                    <van-icon :name="item.is_liked ? 'like' : 'like-o'" :class="{ liked: item.is_liked }" />
                    <span>{{ item.like_count || 0 }}</span>
                  </span>
                  <span class="action-item" @click="handleReply(item)">
                    <van-icon name="comment-o" />
                    <span>回复</span>
                  </span>
                </div>
                <div v-if="item.replies?.length" class="reply-list">
                  <div v-for="reply in item.replies" :key="reply.id" class="reply-item">
                    <span class="reply-user">{{ reply.username }}</span>
                    <span v-if="reply.reply_to" class="reply-to"> 回复 @{{ reply.reply_to }}</span>
                    <span class="reply-text">: {{ reply.content }}</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <div v-else class="no-comment">
            <van-icon name="comment-o" size="48" color="#ddd" />
            <p>暂无评论，快来抢沙发吧</p>
          </div>
        </van-list>
      </div>

      <div class="comment-input-bar">
        <van-image round width="32" height="32" :src="userAvatar" class="user-avatar" />
        <div class="input-wrapper" @click="showCommentPopup = true">
          <span class="input-placeholder">说点什么...</span>
        </div>
        <div class="input-actions">
          <van-icon :name="articleDetail.is_liked ? 'like' : 'like-o'" size="24" @click="handleLike" />
          <van-icon
            :name="articleDetail.is_collected ? 'star' : 'star-o'"
            size="24"
            :class="{ collected: articleDetail.is_collected }"
            @click="handleCollect"
          />
          <van-icon name="share-o" size="24" @click="handleShare" />
        </div>
      </div>

      <van-popup
        v-model:show="showCommentPopup"
        position="bottom"
        round
        :style="{ minHeight: '200px' }"
      >
        <div class="comment-popup">
          <div class="popup-header">
            <span class="popup-title">发表评论</span>
            <van-icon name="cross" @click="showCommentPopup = false" />
          </div>
          <van-field
            v-model="commentContent"
            type="textarea"
            :placeholder="replyTo ? `回复 @${replyTo.username}` : '写下你的评论...'"
            rows="4"
            autosize
            maxlength="500"
            show-word-limit
          />
          <div class="popup-footer">
            <van-button type="primary" size="small" round :loading="submitting" @click="submitComment">
              发布
            </van-button>
          </div>
        </div>
      </van-popup>
    </template>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showImagePreview, showToast } from 'vant'
import {
  addarticleComment,
  addcollectarticle,
  addlike,
  addview,
  getarticleComment,
  getarticleDetail,
} from '@/api/article'
import { useArticleStore, useUserStore } from '@/stores'
import type { ArticleDetail } from '@/types/article'

interface Reply {
  id: number
  username: string
  reply_to?: string
  content: string
}

interface Comment {
  id: string
  username: string
  avatar: string
  content: string
  created_at: string
  like_count?: number
  is_liked?: boolean
  replies?: Reply[]
}

const articleStore = useArticleStore()
const userStore = useUserStore()
const route = useRoute()
const router = useRouter()

const id = ref(String(route.query.id || ''))
const loading = ref(false)
const articleDetail = ref<ArticleDetail | null>(null)
const commentList = ref<Comment[]>([])
const commentPage = ref(1)
const commentLoading = ref(false)
const commentFinished = ref(false)
const showCommentPopup = ref(false)
const commentContent = ref('')
const submitting = ref(false)
const replyTo = ref<Comment | null>(null)

const userAvatar = computed(() => userStore.userInfo?.avatar || '/images/user.jpg')

const fetchArticleDetail = async () => {
  if (!id.value) {
    loading.value = false
    return
  }

  try {
    loading.value = true
    const res = (await getarticleDetail(id.value)) as any
    articleDetail.value = res.data
  } catch (error) {
    console.error('获取文章详情失败:', error)
    showToast('获取文章详情失败')
  } finally {
    loading.value = false
  }
}

const getarticleCommentList = async () => {
  if (commentFinished.value || commentLoading.value || !id.value) return

  commentLoading.value = true
  try {
    const res = (await getarticleComment(id.value, commentPage.value, 10)) as any
    const list = res.data?.list || []
    commentList.value.push(...list)

    if (commentList.value.length >= (res.data?.total || 0)) {
      commentFinished.value = true
    } else {
      commentPage.value += 1
    }
  } catch (error) {
    console.error('加载评论失败:', error)
    commentFinished.value = true
  } finally {
    commentLoading.value = false
  }
}

const submitComment = async () => {
  if (!commentContent.value.trim()) {
    showToast('请输入评论内容')
    return
  }

  if (!id.value) return

  submitting.value = true
  try {
    await addarticleComment(id.value, commentContent.value)
    showToast('评论成功')

    commentList.value = []
    commentPage.value = 1
    commentFinished.value = false
    await getarticleCommentList()

    if (articleDetail.value) {
      articleDetail.value.commont_count += 1
    }

    commentContent.value = ''
    showCommentPopup.value = false
    replyTo.value = null
  } catch (error) {
    console.error('发表评论失败:', error)
    showToast('发表评论失败')
  } finally {
    submitting.value = false
  }
}

const previewImage = (index: number) => {
  if (!articleDetail.value?.image_urls?.length) return

  showImagePreview({
    images: articleDetail.value.image_urls,
    startPosition: index,
  })
}

const handleLikeComment = (commentId: string) => {
  console.log('点赞评论:', commentId)
  showToast('评论点赞功能暂未接入')
}

const handleReply = (item: Comment) => {
  replyTo.value = item
  showCommentPopup.value = true
}

const handleLike = async () => {
  if (!articleDetail.value || !id.value) return

  try {
    const res = (await addlike(id.value)) as any
    if (res.code === 200) {
      articleDetail.value.is_liked = !articleDetail.value.is_liked
      articleDetail.value.like_count += articleDetail.value.is_liked ? 1 : -1
      showToast(articleDetail.value.is_liked ? '点赞成功' : '已取消点赞')
    }
  } catch (error) {
    console.error('点赞失败:', error)
  }
}

const handleCollect = async () => {
  if (!articleDetail.value || !id.value) return

  try {
    const res = (await addcollectarticle(id.value)) as any
    if (res.code === 200) {
      articleDetail.value.is_collected = !articleDetail.value.is_collected

      if (userStore.userInfo) {
        const currentCount = userStore.userInfo.collect_count || 0
        userStore.userInfo.collect_count = Math.max(
          currentCount + (articleDetail.value.is_collected ? 1 : -1),
          0,
        )
      }

      showToast(articleDetail.value.is_collected ? '收藏成功' : '已取消收藏')
      await userStore.getUserInfo()
    }
  } catch (error) {
    console.error('收藏失败:', error)
  }
}

const handleShare = () => {
  showToast('分享功能暂未接入')
}

const goBack = () => {
  router.back()
}

onMounted(async () => {
  await fetchArticleDetail()
  await getarticleCommentList()
  if (id.value) {
    addview(id.value)
    articleStore.updateViewCount(id.value)
  }
})
</script>

<style scoped lang="less">
.article-detail {
  min-height: 100vh;
  background-color: #f7f8fa;

  .loading-wrapper {
    display: flex;
    justify-content: center;
    align-items: center;
    height: 60vh;
  }

  .article-content {
    background-color: #fff;
    padding: 16px;
    margin: 12px;
    border-radius: 12px;
    box-shadow: 0 2px 12px rgba(0, 0, 0, 0.05);

    .article-title {
      font-size: 22px;
      font-weight: 700;
      color: #333;
      line-height: 1.4;
      margin-bottom: 16px;
    }

    .author-info {
      display: flex;
      align-items: center;
      margin-bottom: 12px;

      .avatar {
        flex-shrink: 0;
        margin-right: 12px;
      }

      .author-text {
        display: flex;
        flex-direction: column;
        gap: 4px;

        .author-name {
          font-size: 15px;
          color: #333;
          font-weight: 500;
        }

        .publish-time {
          font-size: 12px;
          color: #999;
        }
      }
    }

    .stats-info {
      display: flex;
      gap: 20px;
      margin-bottom: 12px;

      .stat-item {
        display: flex;
        align-items: center;
        gap: 4px;
        font-size: 13px;
        color: #666;

        .van-icon {
          font-size: 16px;
        }
      }
    }

    .tags-wrapper {
      margin-bottom: 12px;

      :deep(.van-tag) {
        background-color: #eaf8f6;
        color: #16c2a3;
        border-color: #16c2a3;
      }
    }

    .article-body {
      font-size: 15px;
      color: #333;
      line-height: 1.8;
      text-align: justify;

      p {
        margin-bottom: 16px;
        white-space: pre-wrap;
      }
    }

    .article-images {
      display: flex;
      flex-wrap: wrap;
      gap: 10px;
      margin-top: 16px;

      .article-img {
        width: calc(50% - 5px);
        height: 150px;
      }
    }

    .bottom-action {
      display: flex;
      justify-content: space-around;
      margin-top: 24px;
      padding-top: 16px;
      border-top: 1px solid #eee;

      :deep(.van-button) {
        flex: 1;
        margin: 0 8px;
        border-radius: 20px;
      }

      :deep(.active-button) {
        color: #f5a623;
        border-color: #f5d28a;
        background: #fff8e8;
      }
    }
  }

  .comment-section {
    background-color: #fff;
    margin: 12px;
    padding: 16px;
    border-radius: 12px;
    box-shadow: 0 2px 12px rgba(0, 0, 0, 0.05);
    margin-bottom: 80px;

    .comment-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 16px;
      padding-bottom: 12px;
      border-bottom: 1px solid #f0f0f0;

      .comment-title {
        font-size: 16px;
        font-weight: 600;
        color: #333;
      }

      .comment-count {
        font-size: 13px;
        color: #999;
      }
    }

    .comment-list {
      .comment-item {
        display: flex;
        padding: 12px 0;
        border-bottom: 1px solid #f5f5f5;

        &:last-child {
          border-bottom: none;
        }

        .comment-avatar {
          flex-shrink: 0;
          margin-right: 12px;
        }

        .comment-content {
          flex: 1;
          min-width: 0;

          .comment-user {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 8px;

            .user-name {
              font-size: 14px;
              color: #333;
              font-weight: 500;
            }

            .comment-time {
              font-size: 12px;
              color: #999;
            }
          }

          .comment-text {
            font-size: 14px;
            color: #333;
            line-height: 1.6;
            margin-bottom: 8px;
            word-break: break-word;
          }

          .comment-actions {
            display: flex;
            gap: 20px;

            .action-item {
              display: flex;
              align-items: center;
              gap: 4px;
              font-size: 12px;
              color: #999;
              cursor: pointer;

              .liked {
                color: #ff6b6b;
              }
            }
          }

          .reply-list {
            background-color: #f7f8fa;
            border-radius: 8px;
            padding: 10px 12px;
            margin-top: 10px;

            .reply-item {
              font-size: 13px;
              line-height: 1.8;
              color: #666;

              .reply-user {
                color: #16c2a3;
                font-weight: 500;
              }

              .reply-to {
                color: #999;
              }

              .reply-text {
                color: #333;
              }
            }
          }
        }
      }
    }

    .no-comment {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      padding: 40px 0;
      color: #999;

      p {
        margin-top: 12px;
        font-size: 14px;
      }
    }
  }

  .comment-input-bar {
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    display: flex;
    align-items: center;
    padding: 10px 16px;
    background-color: #fff;
    border-top: 1px solid #f0f0f0;
    box-shadow: 0 -2px 10px rgba(0, 0, 0, 0.05);
    z-index: 100;

    .user-avatar {
      flex-shrink: 0;
      margin-right: 10px;
    }

    .input-wrapper {
      flex: 1;
      height: 36px;
      background-color: #f7f8fa;
      border-radius: 18px;
      display: flex;
      align-items: center;
      padding: 0 16px;
      cursor: pointer;

      .input-placeholder {
        font-size: 14px;
        color: #999;
      }
    }

    .input-actions {
      display: flex;
      align-items: center;
      gap: 16px;
      margin-left: 12px;

      .van-icon {
        color: #666;
      }

      .collected {
        color: #f5a623;
      }
    }
  }

  .comment-popup {
    padding: 16px;

    .popup-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 16px;

      .popup-title {
        font-size: 16px;
        font-weight: 600;
        color: #333;
      }

      .van-icon {
        font-size: 20px;
        color: #999;
        cursor: pointer;
      }
    }

    :deep(.van-field) {
      background-color: #f7f8fa;
      border-radius: 8px;
      padding: 12px;

      .van-field__control {
        min-height: 100px;
      }
    }

    .popup-footer {
      display: flex;
      justify-content: flex-end;
      margin-top: 16px;

      :deep(.van-button) {
        min-width: 80px;
      }
    }
  }
}
</style>


<template>
  <div class="article-detail">
    <!-- 顶部导航栏 -->
    <van-nav-bar
      :title="articleDetail?.title || '文章详情'"
      left-arrow
      @click-left="goBack"
      fixed
      placeholder
    />

    <!-- 加载状态 -->
    <div class="loading-wrapper" v-if="loading">
      <van-loading type="spinner" size="40px" vertical>加载中...</van-loading>
    </div>

    <!-- 空状态 -->
    <van-empty v-else-if="!articleDetail" description="文章不存在" />

    <!-- 文章内容 -->
    <template v-else>
      <div class="article-content">
        <!-- 文章标题 -->
        <h1 class="article-title">{{ articleDetail.title }}</h1>

        <!-- 作者信息 -->
        <div class="author-info">
          <van-image round width="40" height="40" :src="articleDetail.avatar" class="avatar" />
          <div class="author-text">
            <span class="author-name">{{ articleDetail.username }}</span>
            <span class="publish-time">{{ articleDetail.created_at }}</span>
          </div>
        </div>

        <!-- 统计信息 -->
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

        <!-- 标签 -->
        <div class="tags-wrapper" v-if="articleDetail.keyword">
          <van-tag type="primary" plain>{{ articleDetail.keyword }}</van-tag>
        </div>

        <!-- 分割线 -->
        <van-divider />

        <!-- 文章正文 -->
        <div class="article-body">
          <p>{{ articleDetail.content }}</p>
        </div>

        <!-- 图片展示 -->
        <div
          class="article-images"
          v-if="articleDetail.image_urls && articleDetail.image_urls.length"
        >
          <van-image
            v-for="(img, index) in articleDetail.image_urls"
            :key="index"
            :src="img"
            fit="cover"
            radius="8"
            class="article-img"
            @click="previewImage(index)"
          />
        </div>

        <!-- 底部操作栏 -->
        <div class="bottom-action">
          <van-button
            :icon="articleDetail.is_liked ? 'like' : 'like-o'"
            type="default"
            size="small"
            @click="handleLike"
            >点赞</van-button
          >
          <van-button icon="star-o" type="default" size="small">收藏</van-button>
          <van-button icon="share-o" type="default" size="small">分享</van-button>
        </div>
      </div>

      <!-- 评论区域 -->
      <div class="comment-section" v-if="articleDetail">
        <!-- 评论标题 -->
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
          <!-- 评论列表 -->
          <div class="comment-list" v-if="commentList.length > 0">
            <div class="comment-item" v-for="item in commentList" :key="item.id">
              <!-- 评论者头像 -->
              <van-image round width="36" height="36" :src="item.avatar" class="comment-avatar" />
              <!-- 评论内容区 -->
              <div class="comment-content">
                <div class="comment-user">
                  <span class="user-name">{{ item.username }}</span>
                  <span class="comment-time">{{ item.created_at }}</span>
                </div>
                <p class="comment-text">{{ item.content }}</p>
                <!-- 评论操作 -->
                <div class="comment-actions">
                  <span class="action-item" @click="handleLikeComment(item.id)">
                    <van-icon
                      :name="item.is_liked ? 'like' : 'like-o'"
                      :class="{ liked: item.is_liked }"
                    />
                    <span>{{ item.like_count || 0 }}</span>
                  </span>
                  <span class="action-item" @click="handleReply(item)">
                    <van-icon name="comment-o" />
                    <span>回复</span>
                  </span>
                </div>
                <!-- 子评论/回复列表 -->
                <div class="reply-list" v-if="item.replies && item.replies.length > 0">
                  <div class="reply-item" v-for="reply in item.replies" :key="reply.id">
                    <span class="reply-user">{{ reply.username }}</span>
                    <span class="reply-to" v-if="reply.reply_to">回复 @{{ reply.reply_to }}</span>
                    <span class="reply-text">：{{ reply.content }}</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- 暂无评论 -->
          <div class="no-comment" v-else>
            <van-icon name="comment-o" size="48" color="#ddd" />
            <p>暂无评论，快来抢沙发吧~</p>
          </div>
        </van-list>
      </div>

      <!-- 底部评论输入框 -->
      <div class="comment-input-bar" v-if="articleDetail">
        <van-image round width="32" height="32" :src="userAvatar" class="user-avatar" />
        <div class="input-wrapper" @click="showCommentPopup = true">
          <span class="input-placeholder">说点什么...</span>
        </div>
        <div class="input-actions">
          <van-icon name="like-o" size="24" />
          <van-icon name="star-o" size="24" @click="handleCollect" />
          <van-icon name="share-o" size="24" @click="handleShare" />
        </div>
      </div>

      <!-- 评论弹出层 -->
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
            <van-button
              type="primary"
              size="small"
              round
              @click="submitComment"
              :loading="submitting"
            >
              发布
            </van-button>
          </div>
        </div>
      </van-popup>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import {
  getarticleDetail,
  getarticleComment,
  addarticleComment,
  addview,
  addlike,
  getlikearticle,
} from '@/api/article'
import { showImagePreview, showToast } from 'vant'
import type { ArticleDetail } from '@/types/article'
import { useArticleStore } from '@/stores'

const articleStore = useArticleStore()

const route = useRoute()
const router = useRouter()

// 将传过来的参训id 声明为全局变量
const id = ref<string>(route.query.id as string)
const loading = ref(false)

// 评论相关接口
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

interface Reply {
  id: number
  username: string
  reply_to?: string
  content: string
}

// 状态变量
const articleDetail = ref<ArticleDetail | null>(null)
// 评论相关
const commentList = ref<Comment[]>([])
const commentPage = ref(1)
const commentLoading = ref(false)
const commentFinished = ref(false)
const showCommentPopup = ref(false)
const commentContent = ref('')
const submitting = ref(false)
const replyTo = ref<Comment | null>(null)
const userAvatar = ref('') // 当前用户头像

// 获取文章详情
const fetchArticleDetail = async () => {
  const id = route.query.id as string
  if (!id) {
    loading.value = false
    return
  }

  try {
    loading.value = true
    const res = await getarticleDetail(id)
    console.log(res)
    articleDetail.value = res.data
  } catch (error) {
    console.error('获取文章详情失败:', error)
    showToast('获取文章详情失败')
  } finally {
    loading.value = false
  }
}

// 获取评论列表
const getarticleCommentList = async () => {
  if (commentFinished.value || commentLoading.value) return

  const articleId = route.query.id as string
  if (!articleId) return

  commentLoading.value = true
  try {
    const res = await getarticleComment(articleId, commentPage.value, 10)
    console.log(res)
    commentList.value.push(...res.data.list)
    commentLoading.value = false
    if (commentList.value.length >= res.data.total) {
      commentFinished.value = true
    } else {
      commentPage.value++
    }
  } catch (error) {
    console.error('加载评论失败:', error)
    commentFinished.value = true // 出错停止加载
  } finally {
    commentLoading.value = false
  }
}

// 提交评论
const submitComment = async () => {
  if (!commentContent.value.trim()) {
    showToast('请输入评论内容')
    return
  }

  const articleId = route.query.id as string
  if (!articleId) return

  submitting.value = true
  try {
    await addarticleComment(articleId, commentContent.value)
    showToast('评论成功')

    // 重置并重新加载评论
    commentList.value = []
    commentPage.value = 1
    commentFinished.value = false
    getarticleCommentList()

    // 关闭弹窗
    commentContent.value = ''
    showCommentPopup.value = false
    replyTo.value = null
  } catch (err) {
    console.error('发表评论失败:', err)
    showToast('发表评论失败')
  } finally {
    submitting.value = false
  }
}

// 图片预览
const previewImage = (index: number) => {
  if (articleDetail.value?.image_urls) {
    showImagePreview({
      images: articleDetail.value.image_urls,
      startPosition: index,
    })
  }
}

// 点赞评论
const handleLikeComment = (id: string) => {
  console.log('点赞评论:', id)
  // TODO: 实现点赞评论逻辑
}

// 回复评论
const handleReply = (item: Comment) => {
  replyTo.value = item
  showCommentPopup.value = true
}

// 点赞文章
const handleLike = async () => {
  try {
    const res = (await addlike(id.value)) as any
    if (res.code === 200) {
      if (articleDetail.value) {
        // 切换点赞状态
        articleDetail.value.is_liked = !articleDetail.value.is_liked
        // 更新点赞数
        articleDetail.value.like_count += articleDetail.value.is_liked ? 1 : -1
        showToast(articleDetail.value.is_liked ? '点赞成功' : '取消点赞')
      }
    }
  } catch (error) {
    console.error('点赞失败:', error)
  }
}

// 收藏文章
const handleCollect = () => {
  console.log('收藏文章')
}

// 分享文章
const handleShare = () => {
  console.log('分享文章')
}

// 返回上一页
const goBack = () => {
  router.back()
}

async function getlike() {
  const res = await getlikearticle()
  console.log(res)
}

onMounted(() => {
  fetchArticleDetail()
  getarticleCommentList()
  getlike()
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
        cursor: pointer;
        transition: transform 0.2s;

        &:hover {
          transform: scale(1.02);
        }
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

        &:first-child {
          margin-left: 0;
        }

        &:last-child {
          margin-right: 0;
        }
      }
    }
  }

  // 评论区域样式
  .comment-section {
    background-color: #fff;
    margin: 12px;
    padding: 16px;
    border-radius: 12px;
    box-shadow: 0 2px 12px rgba(0, 0, 0, 0.05);
    margin-bottom: 80px; // 为底部输入框留空间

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

              &:active {
                opacity: 0.7;
              }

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

  // 底部评论输入栏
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
        cursor: pointer;

        &:active {
          color: #16c2a3;
        }
      }
    }
  }

  // 评论弹出层样式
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

import { defineStore } from 'pinia'
import { getarticles } from '@/api/article'
import type { ArticleItem } from '@/types/article'
import { ref } from 'vue'

export const useArticleStore = defineStore('article', () => {
  const articleList = ref<ArticleItem[]>([])
  const page = ref(1)
  const finished = ref(false)
  const loading = ref(false)
  const currentTypeId = ref<number | null>(null)

  const loadMore = async () => {
    if (finished.value || loading.value) return

    loading.value = true
    try {
      const res = await getarticles(page.value, 10, currentTypeId.value ?? undefined)
      articleList.value.push(...res.data.list)

      if (articleList.value.length >= res.data.total) {
        finished.value = true
      } else {
        page.value++
      }
    } catch (error) {
      console.error('加载文章失败:', error)
    } finally {
      loading.value = false
    }
  }

  const refresh = (typeId: number | null = currentTypeId.value) => {
    currentTypeId.value = typeId
    articleList.value = []
    page.value = 1
    finished.value = false
    loading.value = false
  }

  const setCategory = (typeId: number | null) => {
    const normalizedTypeId = typeId && typeId > 0 ? typeId : null
    if (currentTypeId.value === normalizedTypeId) {
      return
    }
    refresh(normalizedTypeId)
  }

  const updateViewCount = (id: string) => {
    const article = articleList.value.find((item) => item.id === Number(id))
    if (article) {
      article.view_count++
    }
  }

  return {
    articleList,
    page,
    finished,
    loading,
    currentTypeId,
    loadMore,
    refresh,
    setCategory,
    updateViewCount,
  }
})

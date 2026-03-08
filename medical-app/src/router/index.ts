import { createRouter, createWebHistory } from 'vue-router'
import { useUserStore } from '@/stores'
import { constantRoutes, asyncRoutes } from '@/router/routes'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: constantRoutes,
})

let hasAddedDynamicRoutes = false

// 根据后端返回的 routes，动态添加前端的异步路由
function addDynamicRoutes(serverRoutes: any[]) {
  const addedRouteNames = new Set<string | symbol>()

  // 1. 扁平化收集后端允许的所有路由名称 (含子路由)
  const allowedNames = new Set<string>()
  const collectNames = (routes: any[]) => {
    routes.forEach((r) => {
      if (r.name) allowedNames.add(r.name)
      if (r.children && r.children.length) collectNames(r.children)
    })
  }
  collectNames(serverRoutes)

  // 2. 遍历前端定义，匹配即加入
  asyncRoutes.forEach((clientRoute) => {
    // 递归检查该路由或其任意子路由是否在允许列表中
    const isAllowed = (route: any): boolean => {
      if (route.name && allowedNames.has(route.name)) return true
      if (route.children && route.children.length) {
        return route.children.some((child: any) => isAllowed(child))
      }
      return false
    }

    if (isAllowed(clientRoute)) {
      const name = clientRoute.name
      if (name && !addedRouteNames.has(name)) {
        router.addRoute(clientRoute)
        addedRouteNames.add(name)
      } else if (!name) {
        // 如果没有名字（可能是容器路由），也添加
        router.addRoute(clientRoute)
      }
    }
  })

  hasAddedDynamicRoutes = true
}

export function initDynamicRoutesFromStore() {
  const userStore = useUserStore()
  // 增加兜底读：如果 store 还没同步好，直接从 localStorage 读取结构
  const persistentState = JSON.parse(localStorage.getItem('medical-app-user') || '{}')
  const routes = userStore.userInfo?.routes || persistentState?.userInfo?.routes

  if (routes && !hasAddedDynamicRoutes) {
    addDynamicRoutes(routes as any[])
  }
}

router.beforeEach(async (to) => {
  document.title = (to.meta.title as string) || '医疗APP'

  const userStore = useUserStore()
  // 增加兜底：如果 store 里的 token 还没准备好，尝试直接从 localStorage 读取
  const persistentState = JSON.parse(localStorage.getItem('medical-app-user') || '{}')
  const token = userStore.userInfo?.token || persistentState?.userInfo?.token

  // 1. 如果有 token，但动态路由还没加 (通常是刷新页面)
  if (token && !hasAddedDynamicRoutes) {
    // 优先从 store (含恢复后的持久化数据) 拿路由
    let routes = userStore.userInfo?.routes || persistentState?.userInfo?.routes

    if (!routes) {
      // 如果本地没有路由，去后端拉取最新信息
      await userStore.getUserInfo()
      routes = userStore.userInfo?.routes
    }

    if (routes) {
      addDynamicRoutes(routes as any[])
      // 关键：动态路由添加后，必须通过 replace: true 重新触发当前导航，
      // 否则第一次导航会因为匹配不到路由而进入 404 或被拦截
      return { path: to.path, query: to.query, hash: to.hash, replace: true }
    }
  }

  // 2. 已登录状态访问根路径或登录页
  if (token && (to.path === '/' || to.path === '/login')) {
    const role = userStore.userInfo?.role || persistentState?.userInfo?.role
    // 统一使用字符串判定
    if (String(role) === '1') {
      return '/doctor'
    } else {
      return '/main/home'
    }
  }

  // 3. 未登录且访问受限路径
  if (to.path !== '/login' && !token) {
    return '/login'
  }
})

export default router

import { createRouter, createWebHistory } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { ElMessageBox } from 'element-plus'

// 不需要登录就能访问的白名单路径
const whiteList = ['/login', '/register']

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/',
      redirect: '/admin/dashboard',
    },
    {
      path: '/admin',
      component: () => import('@/views/layouts/AdminLayout.vue'),
      redirect: '/admin/dashboard',
      children: [
        {
          path: 'dashboard',
          name: 'dashboard',
          component: () => import('@/views/admin/DashboardView.vue'),
        },
        {
          path: 'service/tickets',
          name: 'serviceTickets',
          component: () => import('@/views/admin/ServiceTicketsView.vue'),
        },
        {
          path: 'medicine/center',
          name: 'medicineCenter',
          component: () => import('@/views/admin/MedicineCenterView.vue'),
        },
        {
          path: 'medicine/stock-flow',
          name: 'medicineStockFlow',
          component: () => import('@/views/admin/MedicineStockFlowView.vue'),
        },
        {
          path: 'medicine/shipping',
          name: 'medicineShipping',
          component: () => import('@/views/admin/MedicineShippingView.vue'),
        },
        {
          path: 'order/cancel-review',
          name: 'orderCancelReview',
          component: () => import('@/views/admin/OrderCancelReviewView.vue'),
        },
        {
          path: 'doctor/review',
          name: 'doctorReview',
          component: () => import('@/views/admin/DoctorReviewView.vue'),
        },
        {
          path: 'doctor/list',
          name: 'doctorManagement',
          component: () => import('@/views/admin/DoctorManagementView.vue'),
        },
        {
          path: 'article/management',
          name: 'articleManagement',
          component: () => import('@/views/admin/ArticleManagementView.vue'),
        },
        {
          path: 'system/roles',
          name: 'roleManagement',
          component: () => import('@/views/admin/RoleManagementView.vue'),
        },
      ],
    },
    {
      path: '/login',
      name: 'login',
      component: () => import('@/views/Login.vue'),
    },
    {
      path: '/register',
      name: 'register',
      component: () => import('@/views/Register.vue'),
    },
    {
      path: '/:pathMatch(.*)*',
      redirect: '/admin/dashboard',
    },
  ],
})

// 记录是否已弹出过过期提示，防止重复弹窗
let hasShownExpiredDialog = false

router.beforeEach(async (to, _from, next) => {
  const userStore = useUserStore()
  const hasToken = !!userStore.token

  if (hasToken) {
    // 已有 token
    if (to.path === '/login' || to.path === '/register') {
      // 已登录状态访问登录/注册页，重定向到首页
      next({ path: '/admin/dashboard' })
    } else {
      // 访问其他页面，校验 token 是否有效
      if (Object.keys(userStore.userInfo).length > 0 && userStore.userInfo.id) {
        // 已有用户信息，直接放行
        next()
      } else {
        // 用户信息不完整，向后端校验 token
        const isValid = await userStore.checkAuth()
        if (isValid) {
          next()
        } else {
          // token 无效/过期
          if (!hasShownExpiredDialog) {
            hasShownExpiredDialog = true
            try {
              await ElMessageBox.confirm(
                '登录已过期，请重新登录',
                '提示',
                {
                  confirmButtonText: '重新登录',
                  cancelButtonText: '取消',
                  type: 'warning',
                  showClose: false,
                  closeOnClickModal: false,
                  closeOnPressEscape: false,
                },
              )
            } catch {
              // 用户点击取消
            }
            hasShownExpiredDialog = false
          }
          next({ path: '/login', query: { redirect: to.fullPath } })
        }
      }
    }
  } else {
    // 没有 token
    if (whiteList.includes(to.path)) {
      next()
    } else {
      next({ path: '/login', query: { redirect: to.fullPath } })
    }
  }
})

export default router

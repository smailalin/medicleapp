import { createRouter, createWebHistory } from 'vue-router'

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

export default router

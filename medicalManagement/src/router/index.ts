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

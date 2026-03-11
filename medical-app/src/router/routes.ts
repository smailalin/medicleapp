/**
 * @returns {Array} 路由表
 */
import type { RouteRecordRaw } from 'vue-router'

export const constantRoutes: RouteRecordRaw[] = [
  {
    path: '/',
    redirect: '/main/home',
  },
  {
    path: '/login',
    name: 'login',
    component: () => import('@/views/login/LoginPage.vue'),
    meta: {
      title: '登录',
    },
  },
]

export const asyncRoutes: RouteRecordRaw[] = [
  {
    path: '/main',
    name: 'main',
    component: () => import('@/views/Main/MainPage.vue'),
    redirect: '/main/home',
    children: [
      {
        path: 'home',
        name: 'home',
        component: () => import('@/views/Home/HomePage.vue'),
        meta: {
          title: '首页',
        },
      },
      {
        path: 'article',
        name: 'article',
        component: () => import('@/views/Article/ArticlePage.vue'),
        meta: {
          title: '健康百科',
          keepAlive: true,
        },
      },
      {
        path: 'ai',
        name: 'ai',
        component: () => import('@/views/AI/aiPage.vue'),
        meta: {
          title: 'AI问诊',
        },
      },
      {
        path: 'notify',
        name: 'notify',
        component: () => import('@/views/Notify/NotifyPage.vue'),
        meta: {
          title: '消息中心',
        },
      },
      {
        path: 'user',
        name: 'user',
        component: () => import('@/views/User/UserPage.vue'),
        meta: {
          title: '我的',
        },
      },
    ],
  },
  {
    path: '/user/like',
    name: 'like',
    component: () => import('@/views/User/LikePage.vue'),
    meta: {
      title: '我的喜欢',
    },
  },
  {
    path: '/user/follow',
    name: 'follow',
    component: () => import('@/views/User/FollowPage.vue'),
    meta: {
      title: '我的关注',
    },
  },
  {
    path: '/user/collect',
    name: 'collect',
    component: () => import('@/views/User/CollectPage.vue'),
    meta: {
      title: '我的收藏',
    },
  },
  {
    path: '/user/doctor-auth',
    name: 'doctorAuth',
    component: () => import('@/views/User/DoctorAuthPage.vue'),
    meta: {
      title: '医生认证',
    },
  },
  {
    path: '/test',
    name: 'test',
    component: () => import('@/views/TestView.vue'),
    meta: {
      title: '测试',
    },
  },
  {
    path: '/user/patient',
    name: 'patient',
    component: () => import('@/views/User/PatientPage.vue'),
    meta: {
      title: '家庭档案',
    },
  },
  {
    path: '/user/health-record',
    name: 'healthRecord',
    component: () => import('@/views/User/HealthRecordPage.vue'),
    meta: {
      title: '健康档案',
    },
  },
  {
    path: '/user/address',
    name: 'address',
    component: () => import('@/views/User/AddressPage.vue'),
    meta: {
      title: '地址管理',
    },
  },
  {
    path: '/consult',
    name: 'consult',
    children: [
      {
        path: 'fast',
        component: () => import('@/views/Consult/ConsultFast.vue'),
      },
      {
        path: 'dep',
        component: () => import('@/views/Consult/ConsultDep.vue'),
      },
      {
        path: 'drug',
        component: () => import('@/views/Consult/ConsultDrug.vue'),
      },
      {
        path: 'prescribe',
        component: () => import('@/views/prescribe/ConsultPrescribe.vue'),
        meta: {
          title: '在线开药',
        },
      },
    ],
  },
  {
    path: '/prescriberoom',
    name: 'prescriberoom',
    component: () => import('@/views/prescribe/prescribeRoom.vue'),
    meta: {
      title: '问诊室开药',
    },
  },
  {
    path: '/drugorder',
    name: 'drugorder',
    component: () => import('@/views/prescribe/drugOrder.vue'),
    meta: {
      title: '开药订单',
    },
  },
  {
    path: '/consult/illness',
    name: 'illness',
    component: () => import('@/views/Consult/ConsultIllness.vue'),
  },
  {
    path: '/consult/pay',
    name: 'pay',
    component: () => import('@/views/Consult/ConsultPay.vue'),
  },
  {
    path: '/doctor/detail/:id',
    name: 'doctorDetail',
    component: () => import('@/views/User/DoctorDetail.vue'),
    meta: {
      title: '医生详情',
    },
  },
  {
    path: '/user/bmi',
    name: 'bmiTest',
    component: () => import('@/views/User/BMITest.vue'),
    meta: {
      title: '健康测试',
    },
  },
  {
    path: '/user/detail',
    name: 'userDetail',
    component: () => import('@/views/User/userDetail.vue'),
  },
  {
    path: '/disease/query',
    name: 'diseaseQuery',
    component: () => import('@/views/Disease/DiseaseQueryPage.vue'),
    meta: {
      title: '疾病查询',
    },
  },
  {
    path: '/user/changepassword',
    name: 'changepassword',
    component: () => import('@/views/User/ChangePassword.vue'),
    meta: {
      title: '修改密码',
    },
  },
  {
    path: '/user/changedetail',
    name: 'changedetail',
    component: () => import('@/views/User/changeDetail.vue'),
  },
  {
    path: '/knowledgeCardDetail',
    name: 'knowledgeCardDetail',
    component: () => import('@/views/Home/components/KnowledgeCardDetail.vue'),
    meta: {
      title: '知识卡片详情',
    },
  },
  {
    path: '/user/consult',
    name: 'userconsult',
    component: () => import('@/views/User/ConsultPage.vue'),
    meta: {
      title: '问诊',
    },
  },
  {
    path: '/room',
    name: 'room',
    component: () => import('@/views/Room/RoomPage.vue'),
    meta: {
      title: '问诊室',
    },
  },
  {
    path: '/article/detail',
    name: 'articleDetail',
    component: () => import('@/views/Article/ArticleDetail.vue'),
    meta: {
      title: '文章详情',
    },
  },
  {
    path: '/order',
    name: 'order',
    component: () => import('@/views/User/orderPage.vue'),
    meta: {
      title: '订单',
    },
  },
  {
    path: '/order/detail',
    name: 'orderDetail',
    component: () => import('@/views/User/OrderDetail.vue'),
    meta: {
      title: '订单详情',
    },
  },
  {
    path: '/user/medicine-order',
    name: 'medicineOrder',
    component: () => import('@/views/User/MedicineOrder.vue'),
    meta: {
      title: '药品订单',
    },
  },
  {
    path: '/user/customer-service',
    name: 'customerService',
    component: () => import('@/views/User/CustomerService.vue'),
    meta: {
      title: '官方客服',
    },
  },
  {
    path: '/doctor/messageDetail',
    name: 'messageDetail',
    component: () => import('@/viewsdoctor/messageDetail.vue'),
    meta: {
      title: '接诊详情',
    },
  },
  {
    path: '/doctor',
    name: 'doctor',
    component: () => import('@/viewsdoctor/doctorMain.vue'),
    redirect: '/doctor/waitingList',
    meta: {
      title: '医生',
    },
    children: [
      {
        path: 'waitingList',
        name: 'waitingList',
        component: () => import('@/viewsdoctor/waitingList.vue'),
        meta: {
          title: '待接诊列表',
        },
      },
      {
        path: 'messageList',
        name: 'messageList',
        component: () => import('@/viewsdoctor/messageList.vue'),
        meta: {
          title: '我的接诊列表',
        },
      },
      {
        path: 'myPage',
        name: 'myPage',
        component: () => import('@/viewsdoctor/myPage.vue'),
        meta: {
          title: '我的页面',
        },
      },
      {
        path: 'healthCenter',
        name: 'healthCenter',
        component: () => import('@/viewsdoctor/HealthCenter/HealthCenter.vue'),
        meta: {
          title: '健康中心',
        },
      },
      {
        path: 'publishArticle',
        name: 'publishArticle',
        component: () => import('@/viewsdoctor/HealthCenter/PublishArticle.vue'),
        meta: {
          title: '发布文章',
        },
      },
      {
        path: 'userDetail',
        name: 'doctorUserDetail',
        component: () => import('@/viewsdoctor/User/DoctorDetail.vue'),
        meta: {
          title: '编辑信息',
        },
      },
    ],
  },
]

export const routes: RouteRecordRaw[] = [...constantRoutes, ...asyncRoutes]

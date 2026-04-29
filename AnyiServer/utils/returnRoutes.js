exports.userRouter = () => {
  return [
    {
      path: '/',
      redirect: '/main',
    },
    {
      path: '/main',
      name: 'main',
      redirect: '/main/home',
      children: [
        {
          path: 'home',
          name: 'home',
          meta: {
            title: '首页',
          },
        },
        {
          path: 'article',
          name: 'article',
          meta: {
            title: '健康百科',
            keepAlive: true,
          },
        },
        {
          path: 'ai',
          name: 'ai',
          meta: {
            title: 'AI问诊',
          },
        },
        {
          path: 'notify',
          name: 'notify',
          meta: {
            title: '消息中心',
          },
        },
        {
          path: 'user',
          name: 'user',
          meta: {
            title: '我的',
          },
        },
      ],
    },
    {
      path: '/test',
      name: 'test',
      meta: {
        title: '测试',
      },
    },
    {
      path: '/login',
      name: 'login',
      meta: {
        title: '登录',
      },
    },
    {
      path: '/user/patient',
      name: 'patient',
      meta: {
        title: '家庭档案',
      },
    },
    {
      path: '/user/health-record',
      name: 'healthRecord',
      meta: {
        title: '健康档案',
      },
    },
    {
      path: '/user/address',
      name: 'address',
      meta: {
        title: '地址管理',
      },
    },
    {
      path: '/user/doctor-auth',
      name: 'doctorAuth',
      meta: {
        title: '医生认证',
      },
    },
    {
      path: '/user/changedetail',
      name: 'changedetail',
    },
    {
      path: '/user/consult',
      name: 'userconsult',
    },
    {
      path: '/consult',
      name: 'consult',
      children: [
        {
          path: 'fast',
        },
        {
          path: 'dep',
        },
        {
          path: 'drug',
        },
        {
          path: 'prescribe',
        },
      ],
    },
    {
      path: '/consult/illness',
      name: 'illness',
    },
    {
      path: '/consult/pay',
      name: 'pay',
    },
    {
      path: '/user/detail',
      name: 'userDetail',
    },
    {
      path: '/disease/query',
      name: 'diseaseQuery',
      meta: {
        title: '疾病查询',
      },
    },
    {
      path: '/knowledgeCardDetail',
      name: 'knowledgeCardDetail',
      meta: {
        title: '知识卡片详情',
      },
    },
    {
      path: '/room',
      name: 'room',
      meta: {
        title: '问诊室',
      },
    },
    {
      path: '/pay/success',
      name: 'paySuccess',
      meta: {
        title: '支付结果',
      },
    },
    {
      path: '/article/detail',
      name: 'articleDetail',
      meta: {
        title: '文章详情',
      },
    },
    {
      path: '/prescriberoom',
      name: 'prescriberoom',
      meta: {
        title: '问诊室开药',
      },
    },
    {
      path: '/drugorder',
      name: 'drugorder',
      meta: {
        title: '处方订单',
      },
    },
    {
      path: '/doctor',
      name: 'doctor',
      meta: {
        title: '医生',
      },
      children: [
        {
          path: 'waitingList',
          name: 'waitingList',
          meta: {
            title: '待接诊列表',
          },
        },
        {
          path: 'messageList',
          name: 'messageList',
          meta: {
            title: '我的接诊列表',
          },
        },
      ],
    },
    {
      path: '/order',
      name: 'order',
      meta: {
        title: '订单',
      },
    },
    {
      path: '/user/medicine-order',
      name: 'medicineOrder',
      meta: {
        title: '药品订单',
      },
    },
    {
      path: '/doctor/detail/:id',
      name: 'doctorDetail',
      meta: {
        title: '医生详情',
      },
    },
    {
      path: '/user/bmi',
      name: 'bmiTest',
      meta: {
        title: '健康测试',
      },
    },
    {
      path: '/user/follow',
      name: 'follow',
      meta: {
        title: '我的关注',
      },
    },
    {
      path: '/user/like',
      name: 'like',
      meta: {
        title: '我的喜欢',
      },
    },
    {
      path: '/user/collect',
      name: 'collect',
      meta: {
        title: '我的收藏',
      },
    },
    {
      path: '/user/customer-service',
      name: 'customerService',
      meta: {
        title: '官方客服',
      },
    },
    {
      path: '/order/detail',
      name: 'orderDetail',
      meta: {
        title: '订单详情',
      },
    },
  ]
}

exports.doctorRouter = () => {
  return [
    {
      path: '/doctor',
      name: 'doctor',
      meta: {
        title: '医生',
      },
      children: [
        {
          path: 'doctorMain',
          name: 'doctorMain',
          meta: {
            title: '医生工作台',
          },
        },
        {
          path: 'waitingList',
          name: 'waitingList',
          meta: {
            title: '待接诊列表',
          },
        },
        {
          path: 'messageList',
          name: 'messageList',
          meta: {
            title: '我的接诊列表',
          },
        },
        {
          path: 'messageDetail',
          name: 'messageDetail',
          meta: {
            title: '接诊详情',
          },
        },
        {
          path: 'myPage',
          name: 'myPage',
          meta: {
            title: '我的页面',
          },
        },
        {
          path: 'healthCenter',
          name: 'healthCenter',
          meta: {
            title: '健康中心',
          },
        },
      ],
    },
    {
      path: '/user/follow',
      name: 'follow',
      meta: {
        title: '我的关注',
      },
    },
    {
      path: '/user/like',
      name: 'like',
      meta: {
        title: '我的喜欢',
      },
    },
    {
      path: '/article/detail',
      name: 'articleDetail',
    },
    {
      path: '/doctor/detail/:id',
      name: 'doctorDetail',
    },
  ]
}
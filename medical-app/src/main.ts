// 引入初始化样式
import '@/assets/base.css'
// 引入原生vant组件库样式
import 'vant/lib/index.css'

import 'vant/es/dialog/style'
import 'vant/es/toast/style'
// 引入自定义的less样式
import '@/styles/index.less'
import { createApp } from 'vue'
import { Lazyload } from 'vant'
// 注册图标
import 'virtual:svg-icons-register'

import App from './App.vue'
import router, { initDynamicRoutesFromStore } from './router'
import pinia from '@/stores'
const app = createApp(App)

app.use(pinia)
initDynamicRoutesFromStore()
app.use(router)

// 全局引入图片懒加载
app.use(Lazyload, {
  lazyComponent: true,
})

app.mount('#app')

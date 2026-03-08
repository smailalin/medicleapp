import { createPinia } from 'pinia'
// 引入pinia持久化插件
import piniaPluginPersistedstate from 'pinia-plugin-persistedstate'
const pinia = createPinia()
// 添加pinia插件
pinia.use(piniaPluginPersistedstate)
// 导出pinia
export default pinia
// 导出模块,在别的页面导入直接到stores就可以
// 好处就是避免深层次的路劲引用
export * from './moduls/user'
export * from './moduls/doctor'
export * from './moduls/article'
export * from './moduls/address'
export * from './moduls/department'
export * from './moduls/room'
export * from './moduls/demicines'

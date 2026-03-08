import { fileURLToPath, URL } from 'node:url'

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import vueDevTools from 'vite-plugin-vue-devtools'

// 按需引入vant
import Components from 'unplugin-vue-components/vite'
import { VantResolver } from 'unplugin-vue-components/resolvers'

// 导入打包精灵图插件
import { createSvgIconsPlugin } from 'vite-plugin-svg-icons'
import path from 'path'

// https://vite.dev/config/
export default defineConfig({
  plugins: [
    vue(),
    vueDevTools(),
    // 配置vant组件库按需引入components下的组件也会自动引入
    Components({
      dts: false, // 禁用类型定义
      resolvers: [VantResolver()],
    }),
    createSvgIconsPlugin({
      iconDirs: [path.resolve(process.cwd(), 'src/icons')],
      symbolId: 'icon-[dir]-[name]',
    }),
  ],
  server: {
    // 允许指定的外部 Host 访问
    allowedHosts: [
      '2692da6e.r8.cpolar.top',
      // 如果你有多个隧道地址，也可以加更多
      // 'xxxxx.r8.cpolar.top'
    ],
    // 可选：如果你希望允许所有 Host（不推荐用于生产或公共网络）
    // allowedHosts: ['.cpolar.top'] // 允许所有 .cpolar.top 子域名
    // 或
    // allowedHosts: 'all' // ⚠️ 极不安全！仅限本地测试且信任网络环境时使用
  },
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url)),
    },
  },
})

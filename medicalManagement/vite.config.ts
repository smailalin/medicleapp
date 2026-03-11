import { fileURLToPath, URL } from 'node:url'

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import vueDevTools from 'vite-plugin-vue-devtools'

// https://vite.dev/config/
export default defineConfig({
  plugins: [
    vue(),
    vueDevTools(),
  ],
  server: {
    proxy: {
      '/api': {
        target: 'http://localhost:3000',
        changeOrigin: true,
        rewrite: (path) => path.replace(/^\/api/, ''),
      },
      '/admin': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/users': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/article': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/consultation': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/address': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/department': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/doctor': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/pay': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/room': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/ai': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/medicines': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/drugorder': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/prescription': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/health': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/mokepay': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/customer-service': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
      '/doctor-auth': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
    },
  },
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url))
    },
  },
})

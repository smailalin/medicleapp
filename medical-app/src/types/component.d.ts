// types/components.d.ts
import CpNavBar from '@/components/cp-nav-bar.vue'
import cpSvg from '@/components/cp-svg.vue'
import cpTabBar from '@/components/cp-tab-bar.vue'
import cpIcon from '@/components/cp-icon.vue'
import cpAddprofileToast from '@/views/User/components/cp-addprofileToast.vue'
import CpRadioBtn from '@/components/CpRadioBtn.vue'
declare module 'vue' {
  export interface GlobalComponents {
    // Vue 会自动将 PascalCase 转换为 kebab-case
    CpNavBar: typeof CpNavBar
    cpSvg: typeof cpSvg
    cpTabBar: typeof cpTabBar
    cpIcon: typeof cpIcon
    cpAddprofileToast: typeof cpAddprofileToast
    CpRadioBtn: typeof CpRadioBtn
    // 如果你想同时支持两种写法
    'cp-nav-bar': typeof CpNavBar
    'cp-svg': typeof cpSvg
    'cp-tab-bar': typeof cpTabBar
    'cp-icon': typeof cpIcon
    'cp-addprofile-toast': typeof cpAddprofileToast
    'cp-radio-btn': typeof CpRadioBtn
  }
}

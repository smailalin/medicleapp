<template>
  <div class="nav-bar">
    <van-nav-bar
      :title="htitle"
      :right-text="right"
      :left-arrow="leftArrow === true ? false : true"
      fixed
      @click-left="onClickLeft"
      @click-right="emit('click-right')"
    />
  </div>
</template>

<script setup lang="ts">
// 接收父组件传递的参数，并且配置默认值
defineProps<{ htitle?: string; right?: string; leftArrow?: boolean }>()
// withDefaults(defineProps<{ htitle?: string; right?: string }>(), {
//   htitle: '标题',
//   right: '按钮',
// })

// 定义 emits
const emit = defineEmits<{
  (e: 'click-right'): void
}>()

const onClickLeft = () => history.back()
</script>

<style scoped lang="less">
.nav-bar {
  margin-bottom: 50px;
}
</style>

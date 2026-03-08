<template>
  <svg aria-hidden="true" :width="width" :height="height">
    <!-- icon-文件夹名称-图片名称 -->
    <!-- use template literal may be transformed incorrectly by the bundler; use string concatenation -->
    <!-- bind both href and xlink:href for broader browser compatibility -->
    <use :href="'#icon-' + name" :xlink:href="'#icon-' + name"></use>
  </svg>
</template>

<script setup lang="ts">
// defineProps<{
//   name: string
//   width?: string
//   height?: string
// }>()

withDefaults(
  defineProps<{
    name: string
    width?: string
    height?: string
  }>(),
  {
    width: '1em',
    height: '1em',
  },
)
</script>

<style scoped>
svg {
  vertical-align: -0.15em;
  fill: currentColor;
  overflow: hidden;
}
</style>

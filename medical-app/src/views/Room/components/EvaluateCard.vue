<script setup lang="ts"></script>
<template>
  <div class="evaluate-card">
    <p class="title">医生服务评价</p>
    <p class="desc">我们会更加努力提升服务质量</p>
    <van-rate
      :modelValue="4"
      size="7vw"
      gutter="3vw"
      color="#FADB14"
      void-icon="star"
      void-color="rgba(0,0,0,0.04)"
    />
  </div>
</template>
<style lang="less" scoped>
// .evaluate-card {
//   width: 100%;
//   background-color: #fff;
//   border-radius: 8px;
//   overflow: hidden;
//   text-align: center;
//   padding: 15px;
//   .title {
//     font-size: 15px;
//     margin-bottom: 5px;
//   }
//   .desc {
//     font-size: 12px;
//     margin-bottom: 15px;
//     color: var(--cp-tip);
//   }
//   .van-field {
//     background-color: var(--cp-bg);
//     margin: 15px 0;
//     border-radius: 8px;
//   }
//   .footer {
//     display: flex;
//     justify-content: space-between;
//     align-items: center;
//     box-sizing: border-box;
//     :deep(.van-checkbox) {
//       .van-icon {
//         font-size: 12px;
//       }
//       &__label {
//         font-size: 12px;
//         color: var(--cp-tip);
//       }
//       height: 16px;
//     }
//     :deep(.van-button) {
//       padding: 0 16px;
//       &.disabled {
//         opacity: 1;
//         background: #fafafa;
//         color: #d9dbde;
//         border: #fafafa;
//       }
//     }
//   }
// }
</style>

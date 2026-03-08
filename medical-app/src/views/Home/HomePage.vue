<template>
  <div class="home">
    <div class="home-header">
      <h1>安医</h1>
      <div class="search">
        <cp-svg name="home-search" class="search-icon" />搜一搜：疾病/症状/医生/健康知识
      </div>
    </div>
    <div class="header-bar">
      <ul>
        <li v-for="(item, index) in headerBarData" :key="index">
          <RouterLink :to="item.link">
            <cp-icon :name="item.icon" width="40" height="40"></cp-icon>
            <div class="nav-item">{{ item.title }}</div>
            <div class="nav-dept">{{ item.desc }}</div>
          </RouterLink>
        </li>
      </ul>
    </div>
    <div class="nav-bar">
      <ul>
        <li
          v-for="(item, index) in navBarData"
          :key="index"
          @click="item.link && $router.push(item.link)"
        >
          <cp-icon :name="item.icon" width="31" height="31"></cp-icon>
          <div class="msg">{{ item.desc }}</div>
        </li>
      </ul>
    </div>
    <div class="new-user">
      <img src="@/icons/home/get.png" alt="" />
    </div>
    <van-tabs v-model:active="active" background="transparent" shrink>
      <van-tab v-for="(item, index) in tabs" :key="index" :title="item.title" :name="item.name">
        <KnowledgeList :name="item.name"></KnowledgeList>
      </van-tab>
    </van-tabs>
  </div>
</template>

<script setup lang="ts">
import { RouterLink } from 'vue-router'
import { ref, onMounted } from 'vue'
// 引入tabs类型限制
import type { knowledgeData, TabItem } from '@/types/home'
import KnowledgeList from './components/KnowledgeList.vue'

// 定义组件名称,用于 keep-alive 的 include 匹配
defineOptions({
  name: 'HomePage',
})
const active = ref<knowledgeData>('follow')

const headerBarData = [
  {
    icon: 'home-doctor',
    title: '问医生',
    desc: '按科室查问医生',
    link: '/consult/fast',
  },
  {
    icon: 'home-graphic',
    title: '极速问诊',
    desc: '20s极速问诊',
    link: '/consult/fast',
  },
  {
    icon: 'home-prescribe',
    title: '在线开药',
    desc: '按科室查问医生',
    link: '/consult/prescribe',
  },
]

const navBarData = [
  {
    icon: 'home-order',
    desc: '药品订单',
    link: '/user/medicine-order',
  },
  {
    icon: 'home-docs',
    desc: '健康档案',
  },
  {
    icon: 'home-rp',
    desc: '健康测试',
    link: '/user/bmi',
  },
  {
    icon: 'home-find',
    desc: '疾病查询',
  },
]
// tabs组件封装
const tabs: TabItem[] = [
  {
    title: '关注',
    name: 'follow',
  },
  {
    title: '推荐',
    name: 'recommend',
  },
  {
    title: '减脂',
    name: 'diet',
  },
  {
    title: '饮食',
    name: 'food',
  },
]

onMounted(async () => {})
</script>

<style scoped lang="less">
:root {
  --text1: #121826;
  --text2: #848484;
  --text3: #2cb5a5;
  --text4: #3c3e42;
}
.home {
  margin-bottom: 50px;
}
.home-header {
  position: relative;
  height: 130px;
  padding: 30px 20px;
}

.home-header::before {
  content: '';
  position: absolute;
  width: 100%;
  height: 120px;
  left: 0;
  top: 0;
  background: linear-gradient(180deg, #3ecec5d8 0%, #26bcc6 100%);
  border-bottom-left-radius: 150px 20px;
  border-bottom-right-radius: 150px 20px;
}
.search {
  position: absolute;
  height: 40px;
  line-height: 40px;
  padding: 0 21.4px;
  font-size: 13px;
  width: 345px;
  left: 20px;
  bottom: 0px;
  border-radius: 22px;
  background: #ffffff;
  box-shadow: 0px 7.5px 11px -3.5px #e0ecfad1;
  color: var(--text2);
}
.search .search-icon {
  width: 14px;
  height: 14px;
  vertical-align: middle;
  margin-right: 5px;
}

.header-bar {
  /* height: 120px; */
  padding: 10px 15px;
}
.header-bar ul {
  display: flex;
  flex-wrap: wrap;
}
.header-bar ul li {
  width: 115px;
  height: 110px;
  padding-top: 10px;
  text-align: center;
}

.header-bar ul li img {
  width: 39px;
  height: 40px;
}
.header-bar ul li .nav-item {
  margin-top: 5px;
  color: #121826;
  font-weight: 600;
  font-size: 14px;
}

.header-bar ul li .nav-dept {
  margin-top: 5px;
  font-size: 11px;
  color: #848484;
}

.nav-bar {
  height: 65px;
  padding: 5px 31px;
}

.nav-bar ul {
  display: flex;
  justify-content: space-between;
  text-align: center;
}

.nav-bar ul li {
  width: 52px;
  height: 55px;
}

.nav-bar ul li img {
  width: 22px;
  height: 26.49px;
}

.nav-bar ul .msg {
  font-size: 13px;
}

.new-user {
  padding: 10px;
  text-align: center;
}
.new-user img {
  width: 345px;
  height: 110px;
}

.van-tabs {
  background-color: transparent;

  // 修改选中标签的文字颜色和下划线颜色
  :deep(.van-tab--active) {
    color: #2cb5a5; // 选中标签文字颜色（可自定义）
  }

  // 修改下划线颜色
  :deep(.van-tabs__line) {
    background-color: #2cb5a5; // 下划线颜色（可自定义）
  }
}
</style>

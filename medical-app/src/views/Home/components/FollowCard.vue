<template>
  <div class="follow-card" @click="$router.push(`/doctor/detail/${doctor.user_id}`)">
    <van-image round width="58px" height="58px" :src="doctor.avatar" />
    <div class="name">{{ doctor.username }}</div>
    <div class="title">{{ doctor.hospital_name }} {{ doctor.title }}</div>
    <div
      class="follow"
      :class="{ followed: doctor.isFollowing }"
      @click.stop="useFollow(doctor.user_id)"
    >
      {{ doctor.isFollowing ? '已关注' : '+ 关注' }}
    </div>
  </div>
</template>

<script setup lang="ts">
import type { DoctorList } from '@/types/doctor'
import { useDoctorStore } from '@/stores'
const doctorStore = useDoctorStore()
defineProps<{ doctor: DoctorList }>()

const useFollow = (id: string) => {
  doctorStore.addfollowDoctor(id)
}
</script>

<style scoped lang="less">
.follow-card {
  width: 134px;
  height: 189px;
  border-radius: 20px;
  background-color: white;
  box-shadow: 0px 0px 11px 0px #e5e5e533;
  text-align: center;
  padding: 15px 15px 11.5px;
  margin-right: 10px;
  .name {
    margin-top: 9.5px;
    font-size: 13px;
    color: #121826;
  }
  .title {
    margin-top: 5px;
    font-size: 11px;
    color: #c3c3c5;
  }
  .follow {
    width: 69.5px;
    height: 28px;
    line-height: 29px;
    color: white;
    font-size: 12px;
    border-radius: 14px;
    background-color: #16c2a3;
    margin: 15px auto 0;
    cursor: pointer;
    transition: all 0.3s;

    &.followed {
      background-color: #f5f5f5;
      color: #999;
      border: 1px solid #e5e5e5;
    }

    &:active {
      opacity: 0.8;
    }
  }
}
</style>

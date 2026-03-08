<template>
  <div class="bmi-test-page">
    <cp-nav-bar title="BMI 身体健康测试" />

    <div class="test-container">
      <div class="intro">
        BMI（身体质量指数）是国际上常用的衡量人体胖瘦程度以及是否健康的一个标准。
      </div>

      <van-form @submit="calculateBMI" class="test-form">
        <van-cell-group inset>
          <van-field
            v-model="height"
            name="height"
            label="身高"
            placeholder="请输入身高"
            type="digit"
            suffix="cm"
            :rules="[{ required: true, message: '请输入身高' }]"
          />
          <van-field
            v-model="weight"
            name="weight"
            label="体重"
            placeholder="请输入体重"
            type="number"
            suffix="kg"
            :rules="[{ required: true, message: '请输入体重' }]"
          />
        </van-cell-group>
        <div style="margin: 32px 16px">
          <van-button round block type="primary" native-type="submit"> 开始测试 </van-button>
        </div>
      </van-form>

      <!-- 结果展示 -->
      <transition name="fade">
        <div v-if="bmiValue" class="result-card">
          <div class="result-title">测试结果</div>
          <div class="bmi-display">
            <span class="label">您的 BMI 指数：</span>
            <span class="value" :style="{ color: statusColor }">{{ bmiValue }}</span>
          </div>
          <div class="status-badge" :style="{ backgroundColor: statusColor }">
            {{ statusText }}
          </div>

          <div class="advice-box">
            <div class="advice-title">健康建议：</div>
            <p class="advice-content">{{ advice }}</p>
          </div>

          <!-- BMI 参考表 -->
          <div class="reference-table">
            <div class="ref-title">参考标准</div>
            <div class="ref-rows">
              <div class="ref-row" :class="{ active: statusText === '消瘦' }">
                <span>消瘦</span> <span>&lt; 18.5</span>
              </div>
              <div class="ref-row" :class="{ active: statusText === '正常' }">
                <span>正常</span> <span>18.5 - 23.9</span>
              </div>
              <div class="ref-row" :class="{ active: statusText === '超重' }">
                <span>超重</span> <span>24.0 - 27.9</span>
              </div>
              <div class="ref-row" :class="{ active: statusText === '肥胖' }">
                <span>肥胖</span> <span>&ge; 28.0</span>
              </div>
            </div>
          </div>
        </div>
      </transition>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'

const height = ref('')
const weight = ref('')
const bmiValue = ref<string | null>(null)
const statusText = ref('')
const statusColor = ref('')
const advice = ref('')

const calculateBMI = () => {
  const h = parseFloat(height.value) / 100 // 转为米
  const w = parseFloat(weight.value)

  if (h > 0 && w > 0) {
    const bmi = w / (h * h)
    bmiValue.value = bmi.toFixed(2)

    if (bmi < 18.5) {
      statusText.value = '消瘦'
      statusColor.value = '#FF9900'
      advice.value =
        '您的体重偏轻，可能存在营养摄入不足的情况。建议适当增加优质蛋白和热量摄入，结合适度抗阻力锻炼以增加肌肉量。'
    } else if (bmi >= 18.5 && bmi <= 23.9) {
      statusText.value = '正常'
      statusColor.value = '#16C2A3'
      advice.value = '您的各项指数非常完美！请继续保持均衡饮食及规律运动的好习惯，定期进行体检。'
    } else if (bmi >= 24 && bmi <= 27.9) {
      statusText.value = '超重'
      statusColor.value = '#FF6600'
      advice.value =
        '您的体重略高于理想水平。建议控制精制碳水和高脂食物摄入，每周进行 150 分钟以上的中等强度有氧运动。'
    } else {
      statusText.value = '肥胖'
      statusColor.value = '#FF0000'
      advice.value =
        '您的 BMI 已进入肥胖区间，这会显著增加患心血管疾病、糖尿病的风险。建议在专业营养师或医生的指导下，制定科学的减重计划。'
    }
  }
}
</script>

<style scoped lang="less">
.bmi-test-page {
  background-color: #f6f7f9;
  min-height: 100vh;
}

.test-container {
  padding: 16px;
  .intro {
    font-size: 14px;
    color: #666;
    line-height: 1.6;
    margin-bottom: 24px;
    padding: 0 10px;
  }
}

.test-form {
  margin-bottom: 24px;
}

.result-card {
  background-color: #fff;
  border-radius: 16px;
  padding: 24px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
  text-align: center;

  .result-title {
    font-size: 16px;
    font-weight: 600;
    color: #121826;
    margin-bottom: 20px;
  }

  .bmi-display {
    margin-bottom: 12px;
    .label {
      font-size: 14px;
      color: #666;
    }
    .value {
      font-size: 32px;
      font-weight: 700;
    }
  }

  .status-badge {
    display: inline-block;
    padding: 4px 16px;
    border-radius: 20px;
    color: #fff;
    font-size: 15px;
    font-weight: 600;
    margin-bottom: 24px;
  }

  .advice-box {
    text-align: left;
    background-color: #f8fcfb;
    padding: 16px;
    border-radius: 12px;
    margin-bottom: 24px;
    .advice-title {
      font-size: 14px;
      font-weight: 600;
      color: #121826;
      margin-bottom: 8px;
    }
    .advice-content {
      font-size: 13px;
      color: #666;
      line-height: 1.6;
      margin: 0;
    }
  }
}

.reference-table {
  text-align: left;
  .ref-title {
    font-size: 14px;
    font-weight: 600;
    color: #121826;
    margin-bottom: 12px;
    padding-left: 8px;
    border-left: 3px solid #16c2a3;
  }
  .ref-rows {
    background-color: #fcfcfc;
    border-radius: 8px;
    overflow: hidden;
  }
  .ref-row {
    display: flex;
    justify-content: space-between;
    padding: 10px 16px;
    font-size: 13px;
    color: #999;
    border-bottom: 1px solid #f2f2f2;
    &:last-child {
      border-bottom: none;
    }
    &.active {
      background-color: rgba(22, 194, 163, 0.05);
      color: #16c2a3;
      font-weight: 600;
    }
  }
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.5s ease;
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>

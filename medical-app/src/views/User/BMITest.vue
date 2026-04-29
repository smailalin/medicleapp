<template>
  <div class="bmi-test-page">
    <cp-nav-bar htitle="BMI 身体健康测试" />

    <div class="page-body">
      <section class="hero-card">
        <p class="hero-badge">科学评估 · 轻松管理</p>
        <h2 class="hero-title">BMI 智能健康评估</h2>
        <p class="hero-desc">输入基础信息即可得到 BMIh 分级、体型参考、实用建议和历史趋势。</p>
      </section>

      <section class="input-card">
        <van-cell-group inset>
          <van-field
            v-model="height"
            name="height"
            label="身高"
            type="digit"
            :placeholder="heightPlaceholder"
            suffix="cm"
            clearable
            @focus="clearPlaceholder('height')"
            @blur="handleBlur('height')"
          />
          <van-field
            v-model="weight"
            name="weight"
            label="体重"
            type="digit"
            :placeholder="weightPlaceholder"
            suffix="kg"
            clearable
            @focus="clearPlaceholder('weight')"
            @blur="handleBlur('weight')"
          />
        </van-cell-group>

        <div class="option-block">
          <div class="option-title">性别（可选）</div>
          <div class="chip-group">
            <button
              type="button"
              class="chip"
              :class="{ active: gender === 'male' }"
              @click="toggleGender('male')"
            >
              男
            </button>
            <button
              type="button"
              class="chip"
              :class="{ active: gender === 'female' }"
              @click="toggleGender('female')"
            >
              女
            </button>
          </div>
        </div>

        <div class="option-block">
          <div class="option-title">年龄段</div>
          <div class="chip-group">
            <button
              type="button"
              class="chip"
              :class="{ active: ageGroup === 'adult' }"
              @click="setAgeGroup('adult')"
            >
              成人
            </button>
            <button
              type="button"
              class="chip"
              :class="{ active: ageGroup === 'child' }"
              @click="setAgeGroup('child')"
            >
              儿童
            </button>
            <button
              type="button"
              class="chip"
              :class="{ active: ageGroup === 'elder' }"
              @click="setAgeGroup('elder')"
            >
              老人
            </button>
          </div>
        </div>

        <p v-if="validationText" class="validation-text">{{ validationText }}</p>

        <div class="action-row">
          <van-button
            round
            block
            type="primary"
            :color="themeColor"
            :disabled="!canSubmit"
            @click="calculateBMI"
          >
            开始测算
          </van-button>
          <van-button round block plain :color="themeColor" @click="resetForm">重新测试</van-button>
        </div>
      </section>

      <transition name="fade-up">
        <section v-if="hasResult" class="result-card">
          <div class="result-head">
            <p class="result-meta">{{ ageGroupLabelMap[ageGroup] }} · {{ genderDisplay }}</p>
            <h3>{{ displayBMI }}</h3>
            <span class="status-pill" :style="{ backgroundColor: statusColor }">{{ statusText }}</span>
          </div>

          <p class="summary-text">{{ summaryText }}</p>

          <div class="shape-card">
            <div class="shape-title-row">
              <span>体型参考图</span>
              <small>箭头为当前大致区间</small>
            </div>
            <div class="shape-track-wrap">
              <div class="shape-pointer" :style="{ left: pointerLeft }">▼</div>
              <div class="shape-track">
                <div
                  v-for="(segment, index) in shapeSegments"
                  :key="segment.label"
                  class="shape-item"
                  :class="{ active: index === activeShapeIndex }"
                >
                  <div class="shape-figure">
                    <span class="head"></span>
                    <span class="body" :style="{ width: `${segment.bodySize}px` }"></span>
                  </div>
                  <p>{{ segment.label }}</p>
                  <span>{{ segment.range }}</span>
                </div>
              </div>
            </div>
          </div>

          <div class="accordion-card">
            <van-collapse v-model="activePanels">
              <van-collapse-item title="健康建议卡片" name="advice">
                <p class="panel-title">{{ adviceTitle }}</p>
                <ul class="advice-list">
                  <li v-for="item in adviceList" :key="item">{{ item }}</li>
                </ul>
              </van-collapse-item>

              <van-collapse-item title="体脂率解读" name="fat">
                <p class="panel-text">{{ bodyFatText }}</p>
              </van-collapse-item>

              <van-collapse-item title="参考标准" name="reference">
                <div class="reference-table">
                  <div
                    v-for="row in referenceRows"
                    :key="row.label"
                    class="ref-row"
                    :class="{ active: row.category === activeCategory }"
                  >
                    <span>{{ row.label }}</span>
                    <span>{{ row.range }}</span>
                  </div>
                </div>
                <p class="reference-note">{{ referenceNote }}</p>
              </van-collapse-item>

              <van-collapse-item title="今日健康小贴士" name="daily">
                <p class="panel-text">{{ dailyTip }}</p>
              </van-collapse-item>
            </van-collapse>
          </div>
        </section>
      </transition>

      <section v-if="historyRecords.length" class="history-card">
        <div class="history-head">
          <span>历史趋势（最近 {{ historyRecords.length }} 次）</span>
          <button type="button" class="clear-btn" @click="clearHistory">清空记录</button>
        </div>

        <div class="chart-box">
          <template v-if="chartPointList.length > 1">
            <svg viewBox="0 0 100 40" preserveAspectRatio="none" class="trend-chart">
              <polyline points="0,35 100,35" class="chart-baseline" />
              <polyline :points="chartPolyline" class="chart-line" />
              <circle
                v-for="point in chartPointList"
                :key="point.timestamp"
                :cx="point.x"
                :cy="point.y"
                r="1.3"
                class="chart-dot"
              />
            </svg>
            <div class="chart-labels">
              <span>{{ chartStartDate }}</span>
              <span>{{ chartEndDate }}</span>
            </div>
            <div class="chart-range">BMI 区间：{{ chartRangeText }}</div>
          </template>
          <p v-else class="single-line-tip">再测一次即可生成趋势线</p>
        </div>

        <div class="history-list">
          <div v-for="item in historyPreview" :key="item.timestamp" class="history-item">
            <span>{{ item.dateLabel }} {{ ageGroupLabelMap[item.ageGroup] }}</span>
            <strong>BMI {{ item.bmi.toFixed(2) }}</strong>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { showToast } from 'vant'

type Gender = '' | 'male' | 'female'
type AgeGroup = 'adult' | 'child' | 'elder'
type Category = 'thin' | 'normal' | 'overweight' | 'obese'

interface AssessmentResult {
  category: Category
  status: string
  color: string
  summary: string
  adviceTitle: string
  suggestions: string[]
}

interface ShapeSegment {
  label: string
  range: string
  category: Category
  bodySize: number
}

interface ReferenceRow {
  label: string
  range: string
  category: Category
}

interface HistoryRecord {
  timestamp: number
  dateLabel: string
  bmi: number
  height: number
  weight: number
  gender: Gender
  ageGroup: AgeGroup
  status: string
}

const themeColor = '#4ececb'
const storageKey = 'bmi-history-v2'
const defaultHeightPlaceholder = '请输入身高（100-250cm）'
const defaultWeightPlaceholder = '请输入体重（20-300kg）'
const dailyTips = [
  '饭前先喝一杯温水，能帮助控制食量。',
  '久坐 60 分钟后起身活动 3-5 分钟。',
  '每天保证 7-8 小时睡眠，有助于稳定食欲。',
  '优先选择蒸煮炖，减少油炸和重口味。',
  '每周至少安排 150 分钟中等强度有氧运动。',
  '先吃蔬菜再吃主食，餐后血糖会更平稳。',
]

const ageGroupLabelMap: Record<AgeGroup, string> = {
  adult: '成人',
  child: '儿童',
  elder: '老人',
}

const height = ref('')
const weight = ref('')
const gender = ref<Gender>('')
const ageGroup = ref<AgeGroup>('adult')

const heightPlaceholder = ref(defaultHeightPlaceholder)
const weightPlaceholder = ref(defaultWeightPlaceholder)
const activePanels = ref(['advice'])
const dailyTipIndex = ref(0)

const bmiValue = ref<number | null>(null)
const statusText = ref('')
const statusColor = ref(themeColor)
const summaryText = ref('')
const adviceTitle = ref('')
const adviceList = ref<string[]>([])
const bodyFatText = ref('')
const referenceNote = ref('')
const activeCategory = ref<Category>('normal')
const historyRecords = ref<HistoryRecord[]>([])

const parsedHeight = computed(() => Number(height.value))
const parsedWeight = computed(() => Number(weight.value))

const isHeightValid = computed(
  () => Number.isFinite(parsedHeight.value) && parsedHeight.value >= 100 && parsedHeight.value <= 250,
)
const isWeightValid = computed(
  () => Number.isFinite(parsedWeight.value) && parsedWeight.value >= 20 && parsedWeight.value <= 300,
)
const canSubmit = computed(() => isHeightValid.value && isWeightValid.value)

const validationText = computed(() => {
  if (!height.value && !weight.value) return ''
  if (height.value && !isHeightValid.value) return '身高请控制在 100-250 cm。'
  if (weight.value && !isWeightValid.value) return '体重请控制在 20-300 kg。'
  return ''
})

const hasResult = computed(() => bmiValue.value !== null)
const displayBMI = computed(() => (bmiValue.value === null ? '--' : bmiValue.value.toFixed(2)))

const genderDisplay = computed(() => {
  if (gender.value === 'male') return '男'
  if (gender.value === 'female') return '女'
  return '未选择性别'
})

const shapeSegments = computed<ShapeSegment[]>(() => {
  if (ageGroup.value === 'child') {
    return [
      { label: '偏瘦风险', range: '< 14', category: 'thin', bodySize: 10 },
      { label: '正常', range: '14-18.9', category: 'normal', bodySize: 13 },
      { label: '微胖风险', range: '19-22.9', category: 'overweight', bodySize: 17 },
      { label: '肥胖风险', range: '>= 23', category: 'obese', bodySize: 21 },
    ]
  }

  if (ageGroup.value === 'elder') {
    return [
      { label: '偏瘦', range: '< 20', category: 'thin', bodySize: 10 },
      { label: '正常', range: '20-26.9', category: 'normal', bodySize: 13 },
      { label: '微胖', range: '27-29.9', category: 'overweight', bodySize: 17 },
      { label: '肥胖', range: '>= 30', category: 'obese', bodySize: 21 },
    ]
  }

  return [
    { label: '偏瘦', range: '< 18.5', category: 'thin', bodySize: 10 },
    { label: '正常', range: '18.5-23.9', category: 'normal', bodySize: 13 },
    { label: '微胖', range: '24-27.9', category: 'overweight', bodySize: 17 },
    { label: '肥胖', range: '>= 28', category: 'obese', bodySize: 21 },
  ]
})

const activeShapeIndex = computed(() => {
  const index = shapeSegments.value.findIndex((item) => item.category === activeCategory.value)
  return index < 0 ? 1 : index
})

const pointerLeft = computed(() => {
  const part = ((activeShapeIndex.value + 0.5) / shapeSegments.value.length) * 100
  return `${part}%`
})

const referenceRows = computed<ReferenceRow[]>(() =>
  shapeSegments.value.map((item) => ({
    label: item.label,
    range: item.range,
    category: item.category,
  })),
)

const chartSource = computed(() => historyRecords.value.slice(-7))

const chartPointList = computed(() => {
  const source = chartSource.value
  if (!source.length) return []

  const values = source.map((item) => item.bmi)
  const min = Math.min(...values)
  const max = Math.max(...values)
  const span = max - min || 1

  return source.map((item, index) => {
    const x = source.length === 1 ? 50 : 6 + (88 * index) / (source.length - 1)
    const y = 32 - ((item.bmi - min) / span) * 24

    return {
      ...item,
      x: Number(x.toFixed(2)),
      y: Number(y.toFixed(2)),
    }
  })
})

const chartPolyline = computed(() => chartPointList.value.map((point) => `${point.x},${point.y}`).join(' '))

const chartStartDate = computed(() => chartSource.value[0]?.dateLabel || '--')
const chartEndDate = computed(() => {
  const source = chartSource.value
  return source.length ? source[source.length - 1].dateLabel : '--'
})

const chartRangeText = computed(() => {
  const values = chartSource.value.map((item) => item.bmi)
  if (!values.length) return '--'
  const min = Math.min(...values).toFixed(2)
  const max = Math.max(...values).toFixed(2)
  return `${min} - ${max}`
})

const historyPreview = computed(() => [...historyRecords.value].reverse().slice(0, 5))

const sanitizeNumberInput = (value: string) => {
  const clean = value.replace(/[^\d.]/g, '')
  const parts = clean.split('.')

  if (parts.length === 1) return parts[0]

  const integer = parts[0] || '0'
  const decimal = parts.slice(1).join('').slice(0, 2)
  return `${integer}.${decimal}`
}

watch(height, (value) => {
  const next = sanitizeNumberInput(value)
  if (next !== value) {
    height.value = next
  }
})

watch(weight, (value) => {
  const next = sanitizeNumberInput(value)
  if (next !== value) {
    weight.value = next
  }
})

watch([height, weight, ageGroup, gender], () => {
  if (hasResult.value && canSubmit.value) {
    updateAssessment(computeBMI())
  }
})

const clearPlaceholder = (field: 'height' | 'weight') => {
  if (field === 'height') {
    heightPlaceholder.value = ''
    return
  }
  weightPlaceholder.value = ''
}

const handleBlur = (field: 'height' | 'weight') => {
  if (field === 'height') {
    if (!height.value) {
      heightPlaceholder.value = defaultHeightPlaceholder
      return
    }

    const clamped = clampValue(parsedHeight.value, 100, 250)
    if (clamped !== parsedHeight.value) {
      height.value = String(clamped)
      showToast('身高已自动调整到 100-250 cm')
    }
    return
  }

  if (!weight.value) {
    weightPlaceholder.value = defaultWeightPlaceholder
    return
  }

  const clamped = clampValue(parsedWeight.value, 20, 300)
  if (clamped !== parsedWeight.value) {
    weight.value = String(clamped)
    showToast('体重已自动调整到 20-300 kg')
  }
}

const clampValue = (value: number, min: number, max: number) => {
  if (!Number.isFinite(value)) return min
  return Math.min(max, Math.max(min, value))
}

const toggleGender = (value: Exclude<Gender, ''>) => {
  gender.value = gender.value === value ? '' : value
}

const setAgeGroup = (value: AgeGroup) => {
  ageGroup.value = value
}

const computeBMI = () => {
  const h = parsedHeight.value / 100
  return Number((parsedWeight.value / (h * h)).toFixed(2))
}

const getAdultAssessment = (bmi: number): AssessmentResult => {
  if (bmi < 18.5) {
    return {
      category: 'thin',
      status: '偏瘦',
      color: '#36a2ff',
      summary: '当前 BMI 偏低，可适当增加优质蛋白和力量训练，提升肌肉量。',
      adviceTitle: '增肌增重建议',
      suggestions: [
        '每天在三餐外增加 1 次加餐（牛奶/坚果/鸡蛋）。',
        '每周安排 2-3 次抗阻训练，优先练大肌群。',
        '保证睡眠时间，减少熬夜造成的代谢波动。',
      ],
    }
  }

  if (bmi <= 23.9) {
    return {
      category: 'normal',
      status: '正常',
      color: themeColor,
      summary: '当前 BMI 在健康范围，继续维持现有的饮食和运动习惯。',
      adviceTitle: '体重维持建议',
      suggestions: [
        '保持每周至少 150 分钟中等强度运动。',
        '日常饮食做到一半蔬菜、四分之一蛋白质。',
        '每月复测 1 次 BMI，关注长期趋势而非短期波动。',
      ],
    }
  }

  if (bmi <= 27.9) {
    return {
      category: 'overweight',
      status: '超重',
      color: '#f7a93b',
      summary: '当前已处于超重区间，建议循序渐进地减脂和提升活动量。',
      adviceTitle: '减脂启动建议',
      suggestions: [
        '每日总热量减少约 300-500 kcal，避免极端节食。',
        '每周 4-5 天有氧运动，每次 30-45 分钟。',
        '优先减少含糖饮料、夜宵与精制碳水。',
      ],
    }
  }

  return {
    category: 'obese',
    status: '肥胖',
    color: '#ff6b6b',
    summary: '当前 BMI 已进入肥胖区间，建议优先保障安全减重并及时评估风险。',
    adviceTitle: '重点管理建议',
    suggestions: [
      '建议咨询医生/营养师，制定个性化减重计划。',
      '可在专业指导下尝试低碳饮食或控糖饮食。',
      '监测血压、血脂和空腹血糖，关注代谢风险。',
    ],
  }
}

const getChildAssessment = (bmi: number): AssessmentResult => {
  if (bmi < 14) {
    return {
      category: 'thin',
      status: '偏瘦风险',
      color: '#36a2ff',
      summary: '儿童 BMI 偏低风险较高，建议关注生长发育和营养均衡。',
      adviceTitle: '儿童成长建议',
      suggestions: [
        '请结合年龄和性别查阅 BMI 生长曲线百分位。',
        '保证奶、蛋、肉、豆类和蔬果摄入的多样性。',
        '建议定期儿保随访，评估身高体重增长速度。',
      ],
    }
  }

  if (bmi <= 18.9) {
    return {
      category: 'normal',
      status: '正常参考',
      color: themeColor,
      summary: '儿童 BMI 处于粗略正常范围，仍需结合生长曲线持续观察。',
      adviceTitle: '儿童维持建议',
      suggestions: [
        '保持规律作息和每天 60 分钟以上户外活动。',
        '减少高糖零食和含糖饮料，主食粗细搭配。',
        '建议每 1-3 个月记录一次身高体重变化。',
      ],
    }
  }

  if (bmi <= 22.9) {
    return {
      category: 'overweight',
      status: '微胖风险',
      color: '#f7a93b',
      summary: '儿童体重有上升趋势，建议尽早进行家庭饮食和运动干预。',
      adviceTitle: '儿童控重建议',
      suggestions: [
        '控制油炸零食和高糖饮品的摄入频率。',
        '每天安排跳绳/快走/球类等中高强度活动。',
        '用成长曲线跟踪百分位变化，避免只看单次 BMI。',
      ],
    }
  }

  return {
    category: 'obese',
    status: '肥胖风险',
    color: '#ff6b6b',
    summary: '儿童肥胖风险较高，建议尽快咨询儿科或营养门诊。',
    adviceTitle: '儿童重点建议',
    suggestions: [
      '尽快就医评估，排查代谢异常与发育风险。',
      '减少久坐和屏幕时间，保证每日足量运动。',
      '由专业人员制定可执行的家庭体重管理方案。',
    ],
  }
}

const getElderAssessment = (bmi: number): AssessmentResult => {
  if (bmi < 20) {
    return {
      category: 'thin',
      status: '偏瘦',
      color: '#36a2ff',
      summary: '老人偏瘦时要重点关注营养和肌肉流失风险。',
      adviceTitle: '老人营养建议',
      suggestions: [
        '每餐保证优质蛋白，必要时补充营养加餐。',
        '每周做 2-3 次轻抗阻训练，维护肌肉功能。',
        '若体重持续下降，请及时就医排查慢病风险。',
      ],
    }
  }

  if (bmi <= 26.9) {
    return {
      category: 'normal',
      status: '正常',
      color: themeColor,
      summary: '老人 BMI 在参考范围内，建议继续保持规律活动与均衡饮食。',
      adviceTitle: '老人维持建议',
      suggestions: [
        '每日散步或太极等中等活动累计 30 分钟以上。',
        '避免高盐高油，关注血压与血糖变化。',
        '定期监测体重和腰围，观察是否出现肌少型肥胖。',
      ],
    }
  }

  if (bmi <= 29.9) {
    return {
      category: 'overweight',
      status: '超重',
      color: '#f7a93b',
      summary: '老人轻度超重时可温和减脂，重点保护肌肉和关节。',
      adviceTitle: '老人控重建议',
      suggestions: [
        '每日热量减少约 200-300 kcal，避免过度节食。',
        '优先低冲击运动（快走、骑行、游泳）。',
        '每周记录体重与腰围，控制体重缓慢下降。',
      ],
    }
  }

  return {
    category: 'obese',
    status: '肥胖',
    color: '#ff6b6b',
    summary: '老人肥胖会增加心脑血管与关节负担，建议尽快进行专业干预。',
    adviceTitle: '老人重点建议',
    suggestions: [
      '建议到医院营养科或慢病门诊评估减重方案。',
      '优先控制精制碳水与甜食，避免夜间加餐。',
      '结合慢病情况制定安全运动计划，循序渐进。',
    ],
  }
}

const getBodyFatHint = (category: Category) => {
  if (ageGroup.value === 'child') {
    return '儿童/青少年不建议仅凭 BMI 判断体脂率，请优先参考同年龄同性别生长曲线，并由儿保医生综合评估。'
  }

  if (ageGroup.value === 'elder') {
    return '老人群体建议同时观察腰围、肌肉量和体能状态，避免“体重正常但肌肉不足”的情况。'
  }

  if (gender.value === 'male') {
    if (category === 'thin') return '成年男性体脂率长期低于 10% 可能偏低，可适当增肌。'
    if (category === 'normal') return '成年男性体脂率约 10%-20% 通常较理想。'
    if (category === 'overweight') return '成年男性体脂率若接近或超过 20%，可重点减少内脏脂肪。'
    return '成年男性若体脂率持续偏高，建议结合腰围（90cm 以上）进行风险评估。'
  }

  if (gender.value === 'female') {
    if (category === 'thin') return '成年女性体脂率长期低于 18% 可能偏低，需关注内分泌与营养。'
    if (category === 'normal') return '成年女性体脂率约 18%-28% 通常较理想。'
    if (category === 'overweight') return '成年女性体脂率若超过 28%，建议加强力量训练与控糖。'
    return '成年女性若体脂率持续偏高，建议结合腰围（85cm 以上）做进一步评估。'
  }

  return '不同性别的体脂健康区间不同。补充性别信息后，体脂解读会更准确。'
}

const getReferenceNote = () => {
  if (ageGroup.value === 'child') {
    return '儿童参考为粗略区间。准确判断请结合“年龄（岁）+性别”查看 BMI 生长曲线百分位。'
  }

  if (ageGroup.value === 'elder') {
    return '老人参考值相对成人更宽松，建议同时关注肌肉量、步速和慢病指标。'
  }

  return '成人参考为中国常用 BMI 分级标准。'
}

const updateAssessment = (bmi: number) => {
  let result: AssessmentResult

  if (ageGroup.value === 'child') {
    result = getChildAssessment(bmi)
  } else if (ageGroup.value === 'elder') {
    result = getElderAssessment(bmi)
  } else {
    result = getAdultAssessment(bmi)
  }

  activeCategory.value = result.category
  statusText.value = result.status
  statusColor.value = result.color
  summaryText.value = result.summary
  adviceTitle.value = result.adviceTitle
  adviceList.value = result.suggestions
  bodyFatText.value = getBodyFatHint(result.category)
  referenceNote.value = getReferenceNote()
}

const refreshDailyTip = () => {
  dailyTipIndex.value = Math.floor(Math.random() * dailyTips.length)
}

const dailyTip = computed(() => dailyTips[dailyTipIndex.value])

const calculateBMI = () => {
  if (!canSubmit.value) {
    showToast(validationText.value || '请先填写有效的身高和体重')
    return
  }

  const bmi = computeBMI()
  bmiValue.value = bmi
  updateAssessment(bmi)
  appendHistory(bmi)
  refreshDailyTip()
  activePanels.value = ['advice']
}

const appendHistory = (bmi: number) => {
  const item: HistoryRecord = {
    timestamp: Date.now(),
    dateLabel: new Date().toLocaleDateString('zh-CN', {
      month: '2-digit',
      day: '2-digit',
    }),
    bmi,
    height: parsedHeight.value,
    weight: parsedWeight.value,
    gender: gender.value,
    ageGroup: ageGroup.value,
    status: statusText.value,
  }

  historyRecords.value = [...historyRecords.value, item].slice(-10)
  persistHistory()
}

const persistHistory = () => {
  if (typeof window === 'undefined') return
  localStorage.setItem(storageKey, JSON.stringify(historyRecords.value))
}

const loadHistory = () => {
  if (typeof window === 'undefined') return

  const raw = localStorage.getItem(storageKey)
  if (!raw) return

  try {
    const parsed = JSON.parse(raw)
    if (Array.isArray(parsed)) {
      historyRecords.value = parsed.slice(-10)
    }
  } catch {
    historyRecords.value = []
  }
}

const clearHistory = () => {
  historyRecords.value = []
  if (typeof window !== 'undefined') {
    localStorage.removeItem(storageKey)
  }
  showToast('历史记录已清空')
}

const resetForm = () => {
  height.value = ''
  weight.value = ''
  gender.value = ''
  ageGroup.value = 'adult'

  bmiValue.value = null
  statusText.value = ''
  statusColor.value = themeColor
  summaryText.value = ''
  adviceTitle.value = ''
  adviceList.value = []
  bodyFatText.value = ''
  referenceNote.value = ''
  activeCategory.value = 'normal'
  activePanels.value = ['advice']

  heightPlaceholder.value = defaultHeightPlaceholder
  weightPlaceholder.value = defaultWeightPlaceholder

  refreshDailyTip()
}

onMounted(() => {
  loadHistory()
  refreshDailyTip()
})
</script>

<style scoped lang="less">
.bmi-test-page {
  --theme: #4ececb;
  --theme-weak: rgba(78, 206, 203, 0.14);
  --text-main: #0f2a2a;
  --text-sub: #5c7272;

  min-height: 100vh;
  background:
    radial-gradient(circle at 92% -5%, rgba(78, 206, 203, 0.35), transparent 34%),
    linear-gradient(180deg, #f4fdfd 0%, #eef7f8 55%, #f7fbfc 100%);
}

.page-body {
  padding: 14px 14px 28px;
}

.hero-card {
  background: linear-gradient(130deg, rgba(78, 206, 203, 0.94), rgba(60, 182, 178, 0.9));
  border-radius: 18px;
  padding: 18px;
  color: #fff;
  box-shadow: 0 10px 22px rgba(78, 206, 203, 0.28);
  margin-bottom: 14px;

  .hero-badge {
    display: inline-block;
    font-size: 12px;
    padding: 4px 10px;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.2);
    margin-bottom: 10px;
  }

  .hero-title {
    font-size: 22px;
    font-weight: 700;
    margin: 0 0 6px;
    letter-spacing: 0.5px;
  }

  .hero-desc {
    margin: 0;
    font-size: 13px;
    line-height: 1.6;
    opacity: 0.95;
  }
}

.input-card,
.result-card,
.history-card {
  background: #fff;
  border-radius: 16px;
  box-shadow: 0 8px 20px rgba(15, 41, 40, 0.06);
}

.input-card {
  padding: 14px 12px;
  margin-bottom: 14px;
}

.option-block {
  margin-top: 14px;

  .option-title {
    font-size: 13px;
    color: var(--text-sub);
    margin-bottom: 8px;
  }
}

.chip-group {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.chip {
  border: 1px solid #dbe9ea;
  border-radius: 999px;
  padding: 6px 14px;
  background: #fff;
  color: var(--text-sub);
  font-size: 13px;
  line-height: 1;
  transition: all 0.2s ease;

  &.active {
    border-color: var(--theme);
    background: var(--theme-weak);
    color: #1f8f8c;
    font-weight: 600;
  }
}

.validation-text {
  margin-top: 12px;
  font-size: 12px;
  color: #ff6b6b;
}

.action-row {
  margin-top: 14px;
  display: grid;
  gap: 10px;
}

.result-card {
  padding: 16px 12px;
  margin-bottom: 14px;
}

.result-head {
  text-align: center;

  .result-meta {
    margin: 0;
    color: var(--text-sub);
    font-size: 12px;
  }

  h3 {
    margin: 6px 0;
    font-size: 38px;
    line-height: 1;
    color: var(--text-main);
    letter-spacing: 0.5px;
  }
}

.status-pill {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 78px;
  padding: 4px 14px;
  border-radius: 999px;
  color: #fff;
  font-size: 13px;
  font-weight: 600;
}

.summary-text {
  margin: 14px 0;
  background: #f8fcfc;
  border: 1px solid #e7f5f4;
  border-radius: 12px;
  padding: 10px 12px;
  color: var(--text-sub);
  line-height: 1.55;
  font-size: 13px;
}

.shape-card {
  border: 1px solid #e7f3f3;
  background: #fbfefe;
  border-radius: 14px;
  padding: 12px;
  margin-bottom: 12px;
}

.shape-title-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;

  span {
    font-size: 14px;
    font-weight: 600;
    color: var(--text-main);
  }

  small {
    color: #89a0a0;
    font-size: 11px;
  }
}

.shape-track-wrap {
  position: relative;
  padding-top: 14px;
}

.shape-pointer {
  position: absolute;
  top: 0;
  transform: translateX(-50%);
  color: var(--theme);
  font-size: 12px;
  font-weight: 700;
}

.shape-track {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 8px;
}

.shape-item {
  border-radius: 10px;
  border: 1px solid #edf2f2;
  padding: 8px 4px;
  text-align: center;
  background: #fff;

  p {
    margin: 6px 0 2px;
    font-size: 12px;
    color: #3f5757;
  }

  span {
    font-size: 10px;
    color: #90a5a5;
  }

  &.active {
    border: 1px dashed var(--theme);
    box-shadow: inset 0 0 0 1px rgba(78, 206, 203, 0.12);
    background: #f4fbfb;

    p {
      color: #1f8f8c;
      font-weight: 600;
    }
  }
}

.shape-figure {
  height: 36px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 3px;

  .head {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: #96b6b5;
  }

  .body {
    display: block;
    height: 21px;
    border-radius: 999px;
    background: linear-gradient(180deg, rgba(78, 206, 203, 0.65), rgba(78, 206, 203, 0.9));
  }
}

.accordion-card {
  :deep(.van-collapse) {
    border: 1px solid #eaf3f2;
    border-radius: 12px;
    overflow: hidden;
  }

  :deep(.van-collapse-item__title) {
    font-size: 13px;
    color: #254140;
    font-weight: 600;
  }

  :deep(.van-collapse-item__content) {
    padding-top: 4px;
    color: #4f6666;
    font-size: 13px;
    line-height: 1.6;
  }
}

.panel-title {
  margin: 0 0 6px;
  color: #275756;
  font-size: 13px;
  font-weight: 600;
}

.panel-text {
  margin: 0;
}

.advice-list {
  margin: 0;
  padding: 0;
  list-style: none;

  li {
    position: relative;
    padding-left: 14px;
    margin-bottom: 6px;

    &:last-child {
      margin-bottom: 0;
    }

    &::before {
      content: '';
      position: absolute;
      left: 0;
      top: 9px;
      width: 5px;
      height: 5px;
      border-radius: 50%;
      background: var(--theme);
    }
  }
}

.reference-table {
  border-radius: 10px;
  border: 1px solid #edf3f3;
  overflow: hidden;
}

.ref-row {
  display: flex;
  justify-content: space-between;
  padding: 8px 10px;
  border-bottom: 1px solid #f1f6f6;
  font-size: 12px;
  color: #6b8080;

  &:last-child {
    border-bottom: none;
  }

  &.active {
    background: rgba(78, 206, 203, 0.12);
    color: #1f8f8c;
    font-weight: 600;
  }
}

.reference-note {
  margin: 8px 0 0;
  color: #8da2a2;
  font-size: 12px;
}

.history-card {
  padding: 12px;
}

.history-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;

  span {
    font-size: 13px;
    font-weight: 600;
    color: var(--text-main);
  }
}

.clear-btn {
  border: none;
  background: transparent;
  color: #5e9998;
  font-size: 12px;
  padding: 2px 0;
}

.chart-box {
  border: 1px solid #e7f2f2;
  border-radius: 12px;
  background: #fbfefe;
  padding: 10px;
}

.trend-chart {
  width: 100%;
  height: 120px;
  display: block;
}

.chart-baseline {
  fill: none;
  stroke: #d8eceb;
  stroke-width: 0.8;
  stroke-dasharray: 2;
}

.chart-line {
  fill: none;
  stroke: var(--theme);
  stroke-width: 1.4;
  stroke-linecap: round;
  stroke-linejoin: round;
}

.chart-dot {
  fill: #1ea09d;
}

.chart-labels {
  margin-top: 6px;
  display: flex;
  justify-content: space-between;
  color: #8ca3a3;
  font-size: 11px;
}

.chart-range {
  margin-top: 6px;
  font-size: 12px;
  color: #5f7676;
}

.single-line-tip {
  margin: 0;
  color: #8ea3a3;
  text-align: center;
  font-size: 12px;
  line-height: 72px;
}

.history-list {
  margin-top: 10px;
  display: grid;
  gap: 6px;
}

.history-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: #f8fcfc;
  border-radius: 8px;
  padding: 8px 10px;

  span {
    font-size: 12px;
    color: #627878;
  }

  strong {
    font-size: 12px;
    color: #1f8f8c;
  }
}

.fade-up-enter-active,
.fade-up-leave-active {
  transition: all 0.3s ease;
}

.fade-up-enter-from,
.fade-up-leave-to {
  opacity: 0;
  transform: translateY(8px);
}
</style>

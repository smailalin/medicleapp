const OpenAI = require("openai");

const openai = new OpenAI({
  apiKey: 'sk-4f11bcbc93e44a5ebbb8a83a0164f9a4',
  baseURL: "https://dashscope.aliyuncs.com/compatible-mode/v1"
});

/**
 * 获取 AI 响应
 * @param {string} question 用户问题
 * @returns {Promise<Object>} 包含 AI 回复和模型信息
 */
async function getAIResponse(question) {
  try {
    const startTime = Date.now();
    const completion = await openai.chat.completions.create({
      model: "qwen-plus",
      messages: [
        { role: "system", content: "你这是一个专业的健康助手，请根据用户提出的健康相关问题给出建议。生成内容不需要太长，给出可能的原因和建议即可。" },
        { role: "user", content: question }
      ],
    });

    const endTime = Date.now();
    
    return {
      content: completion.choices[0].message.content,
      model: completion.model,
      usage: completion.usage, // 包含 token 数量
      responseTime: endTime - startTime
    };
  } catch (error) {
    console.error(`AI 接口调用错误：${error}`);
    throw error;
  }
}

module.exports = { getAIResponse };
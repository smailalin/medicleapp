const pool = require('../config/database');
const { getAIResponse } = require('../utils/aikey');

/**
 * AI 健康问答接口
 * 支持文字描述
 */
exports.askHealth = async (req, res) => {
  try {
    const { question } = req.body;
    
    if (!question) {
      return res.status(400).send({ code: 400, message: '请输入您的问题' });
    }

    // 获取 AI 回复
    const aiResult = await getAIResponse(question);

    // 获取用户信息 (如果已登录)
    if (!req.auth || !req.auth.user_id) {
      return res.send({ code: 500, message: '请先登入' });
    }
    const { user_id } = req.auth;

    // 插入数据库
    const [result] = await pool.query(
      `INSERT INTO ai_conversations 
      (user_id, user_question, ai_response, ai_model_name, input_tokens, output_tokens, response_time_ms, source) 
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        user_id,
        question,
        aiResult.content,
        aiResult.model,
        aiResult.usage.prompt_tokens,
        aiResult.usage.completion_tokens,
        aiResult.responseTime,
        'web_app'
      ]
    );

    res.send({
      code: 200,
      message: '获取成功',
      data: {
        id: result.insertId,
        content: aiResult.content
      }
    });
  } catch (err) {
    console.error('AI 健康问答错误:', err);
    res.status(500).send({ code: 500, message: '服务器内部错误' });
  }
};


exports.getHistory = async(req,res)=>{
  const {user_id } = req.auth;
  try {
    const sql =   `SELECT * FROM ai_conversations WHERE user_id = ?`
    const [result] = await pool.query(sql,[user_id]);
    res.send({
      code: 200,
      message: '获取历史记录成功',
      data: result
    });
  } catch (err) {
    console.error('获取历史记录错误:', err);
    res.status(500).send({ code: 500, message: '服务器内部错误' });
  }
}

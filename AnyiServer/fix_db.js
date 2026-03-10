
const mysql = require('mysql2/promise');
require('dotenv').config();

const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '123456',
  database: process.env.DB_NAME || 'anyi',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

async function main() {
  try {
    const sql = `
CREATE TABLE IF NOT EXISTS \`article_collect\` (
  \`id\` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  \`user_id\` varchar(255) NOT NULL COMMENT '收藏用户ID',
  \`article_id\` int NOT NULL COMMENT '被收藏的文章ID',
  \`created_at\` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
  PRIMARY KEY (\`id\`),
  UNIQUE KEY \`uk_user_article_collect\` (\`user_id\`, \`article_id\`),
  KEY \`idx_collect_user_id\` (\`user_id\`),
  KEY \`idx_collect_article_id\` (\`article_id\`),
  KEY \`idx_collect_created_at\` (\`created_at\`),
  CONSTRAINT \`article_collect_ibfk_1\` FOREIGN KEY (\`user_id\`) REFERENCES \`users\` (\`user_id\`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT \`article_collect_ibfk_2\` FOREIGN KEY (\`article_id\`) REFERENCES \`articles\` (\`id\`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文章收藏表，记录用户对文章的收藏关系';
    `;
    await pool.query(sql);
    console.log('Table article_collect created successfully');
    process.exit(0);
  } catch (err) {
    console.error('Error creating table:', err);
    process.exit(1);
  }
}

main();

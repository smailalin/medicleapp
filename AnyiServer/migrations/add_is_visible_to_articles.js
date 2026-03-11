/**
 * 数据库迁移脚本：为 articles 表添加 is_visible 字段
 * 用途：支持管理端文章显示/隐藏功能
 * 使用方法：node migrations/add_is_visible_to_articles.js
 */

const mysql = require('mysql2/promise');
const path = require('path');
const fs = require('fs');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

async function runMigration() {
  let connection;
  
  try {
    // 创建数据库连接
    connection = await mysql.createConnection({
      host: process.env.DB_HOST,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      database: process.env.DB_NAME,
    });

    console.log('✅ 数据库连接成功');

    // 读取 SQL 文件
    const sqlPath = path.join(__dirname, 'add_is_visible_to_articles.sql');
    const sql = fs.readFileSync(sqlPath, 'utf8');
    
    // 分割 SQL 语句（按分号分隔）
    const statements = sql
      .split(';')
      .map(stmt => stmt.trim())
      .filter(stmt => stmt.length > 0 && !stmt.startsWith('--'));

    // 执行每个 SQL 语句
    for (const statement of statements) {
      if (statement.startsWith('SELECT')) {
        // 验证查询
        const [rows] = await connection.query(statement);
        console.log('\n📊 验证结果:');
        console.table(rows);
      } else {
        // 执行 DDL 语句
        await connection.query(statement);
        console.log(`✅ 执行成功：${statement.substring(0, 50)}...`);
      }
    }

    console.log('\n🎉 迁移完成！articles 表已成功添加 is_visible 字段');
    console.log('💡 提示：现在可以在管理端显示/隐藏文章了');
    
  } catch (error) {
    console.error('❌ 迁移失败:', error.message);
    if (error.code === 'ER_DUP_FIELDNAME') {
      console.log('💡 提示：is_visible 字段已存在，无需重复添加');
    } else {
      throw error;
    }
  } finally {
    if (connection) {
      await connection.end();
      console.log('\n📌 数据库连接已关闭');
    }
  }
}

// 运行迁移
runMigration();

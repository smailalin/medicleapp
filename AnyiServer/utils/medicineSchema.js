const pool = require('../config/database');

const CACHE_MS = 5000;
let cachedSchema = null;
let cachedAt = 0;

const readColumns = async (tableName) => {
  try {
    const [rows] = await pool.query(`SHOW COLUMNS FROM ${tableName}`);
    return new Set(rows.map((row) => row.Field));
  } catch (err) {
    if (err?.code === 'ER_NO_SUCH_TABLE') {
      return new Set();
    }
    throw err;
  }
};

const readTableExists = async (tableName) => {
  const [rows] = await pool.query('SHOW TABLES LIKE ?', [tableName]);
  return rows.length > 0;
};

const loadSchema = async () => {
  const [medicines, stocks, records, hasBatchTable, hasRecordDetails] = await Promise.all([
    readColumns('medicines'),
    readColumns('medicine_prices_stocks'),
    readColumns('medicine_stock_records'),
    readTableExists('medicine_inventory_batches'),
    readTableExists('medicine_stock_record_details'),
  ]);

  const batch = hasBatchTable ? await readColumns('medicine_inventory_batches') : new Set();
  const recordDetails = hasRecordDetails ? await readColumns('medicine_stock_record_details') : new Set();

  return {
    medicines,
    stocks,
    records,
    batch,
    recordDetails,
    hasBatchTable,
    hasRecordDetails,
  };
};

const getMedicineInventorySchema = async ({ force = false } = {}) => {
  const now = Date.now();
  if (!force && cachedSchema && now - cachedAt < CACHE_MS) {
    return cachedSchema;
  }

  cachedSchema = await loadSchema();
  cachedAt = now;
  return cachedSchema;
};

const hasColumn = (schema, tableKey, columnName) => schema?.[tableKey] instanceof Set && schema[tableKey].has(columnName);

module.exports = {
  getMedicineInventorySchema,
  hasColumn,
};

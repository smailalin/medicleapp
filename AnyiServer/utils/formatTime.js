const pool = require('../config/database');
const OrderGenerator = require('../utils/orderGenerator');

const formatDateTime = (date) => {
    const pad = (n) => (n < 10 ? '0' + n : '' + n);
    const year = date.getFullYear();
    const month = pad(date.getMonth() + 1);
    const day = pad(date.getDate());
    const hour = pad(date.getHours());
    const minute = pad(date.getMinutes());
    const second = pad(date.getSeconds());
    return `${year}-${month}-${day} ${hour}:${minute}:${second}`;
};

module.exports = formatDateTime;
/**
 * 图片路径处理工具
 * 用于统一处理本地图片路径拼接，方便后期更换服务器地址
 */

// 获取基础 URL
const getBaseUrl = () => {
    return `http://${process.env.DB_HOST}:${process.env.PORT}`;
};

// 获取上传文件的完整 URL
const getUploadUrl = () => {
    return `${getBaseUrl()}/uploads`;
};

/**
 * 将图片文件名拼接成完整的访问路径
 * @param {string} filename - 图片文件名 (如: 'avatar.jpg')
 * @returns {string|null} - 完整的图片访问路径，如果传入为空则返回 null
 */
const joinImgPath = (filename) => {
    if (!filename) return null;
    
    // 如果已经是完整的 URL，直接返回
    if (filename.startsWith('http://') || filename.startsWith('https://')) {
        return filename;
    }
    
    return `${getUploadUrl()}/${filename}`;
};

/**
 * 批量处理图片路径
 * @param {string|string[]} filenames - 单个文件名或文件名数组
 * @returns {string|string[]|null} - 处理后的路径或路径数组
 */
const joinImgPaths = (filenames) => {
    if (!filenames) return null;
    
    // 如果是数组，批量处理
    if (Array.isArray(filenames)) {
        return filenames.map(filename => joinImgPath(filename)).filter(Boolean);
    }
    
    // 如果是逗号分隔的字符串，拆分后处理
    if (typeof filenames === 'string' && filenames.includes(',')) {
        return filenames.split(',').map(filename => joinImgPath(filename.trim())).filter(Boolean);
    }
    
    // 单个文件名
    return joinImgPath(filenames);
};

/**
 * 处理对象中的图片字段
 * @param {Object} obj - 包含图片字段的对象
 * @param {string|string[]} fields - 需要处理的字段名或字段名数组
 * @returns {Object} - 处理后的对象
 */
const processImgFields = (obj, fields) => {
    if (!obj || !fields) return obj;
    
    const fieldList = Array.isArray(fields) ? fields : [fields];
    
    fieldList.forEach(field => {
        if (obj[field]) {
            obj[field] = joinImgPath(obj[field]);
        }
    });
    
    return obj;
};

module.exports = {
    getBaseUrl,
    getUploadUrl,
    joinImgPath,
    joinImgPaths,
    processImgFields
};

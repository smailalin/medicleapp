const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const { sendMail, emailSignUp } = require('../utils/emailServer.js');
const pool = require('../config/database.js');
const { redisClient } = require('../config/redis');
const { sign } = require('../utils/jwt');
//闂備浇顕уù鐑藉极閹间礁鍌ㄧ憸鏂跨暦閿濆骞㈡繛鍡樺姇閺嬪倿姊洪幐搴ｇ畵闁硅櫕鍔曞嵄闁哄洢鍨洪悡鏇㈡煙鏉堝墽鍒扮悮姘舵⒑?
const { decryptedData } = require('../utils/decryptedData')
const { encryptedData } = require('../utils/encryptedData')
const path = require('path');
const fs = require('fs');

const { userRouter,doctorRouter } = require('../utils/returnRoutes.js')

// 缂傚倸鍊烽懗鑸垫叏椤撱垹纾婚柟鍓х帛閻撴洘淇婇妶鍕妽缂佲偓閳ь剟姊洪崫銉ヤ粶妞ゆ洦鍙冮崺鈧い鎺嶈兌閳洟鏌ㄥ鑸电厽閹烘娊宕濋幋婵堟殾闁圭儤銇涢埀顒婄畵楠炴帡寮崒銈喰熸繝鐢靛仜椤曨厽鎱ㄩ幘顔肩疇閹艰揪绲鹃～鏇㈡煙鏉堝墽鐣遍柣顓燁殜閺岀喓鈧數顭堟牎闂佸搫妫楃换姗€寮?// Map<`${type}:${email}`, { code, expiresAt, attempts, lastSentAt, account? }>
const codes = new Map();
const CODE_TYPES = {
    REGISTER: 'register',
    RESET_PASSWORD: 'reset_password',
};
const CODE_EXPIRES_SECONDS = 5 * 60;

function getRedisCodeKey(type, email) {
    return `verification_code:${type}:${email}`;
}

function isRedisReady() {
    return Boolean(redisClient?.isOpen);
}


function generateCode() {
    const n = crypto.randomInt(0, 1000000);
    return String(n).padStart(6, '0');
}

function getCodeKey(type, email) {
    return `${type}:${email}`;
}

function isValidEmail(email) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
}

function sendCode({ email, type, account, res }) {
    const key = getCodeKey(type, email);
    const existingData = codes.get(key);
    const now = Date.now();

    if (existingData && existingData.lastSentAt) {
        const timeDiff = now - existingData.lastSentAt;
        if (timeDiff < 60 * 1000) {
            const waitSeconds = Math.ceil((60 * 1000 - timeDiff) / 1000);
            return res.status(429).send({ code: 429, message: `鐠囬鐡戝?${waitSeconds} 缁夋帒鎮楅崘宥堢槸` });
        }
    }

    const code = generateCode();
    const codeData = {
        email,
        account: account || null,
        type,
        code,
        expires: now + CODE_EXPIRES_SECONDS * 1000,
        lastSentAt: now,
        attempts: 0,
        maxAttempts: 3,
        createdAt: now,
    };
    codes.set(key, codeData);

    if (isRedisReady()) {
        redisClient
            .set(getRedisCodeKey(type, email), JSON.stringify(codeData), { EX: CODE_EXPIRES_SECONDS })
            .catch((err) => {
                console.error('Write verification code to Redis error:', err);
            });
    }

    console.log(`Generated verification code [${type}] for ${email}: ${code}`);
    return emailSignUp(email, code, res);
}

exports.getcode = (req, res) => {
    const { email } = req.body;
    if (!email) {
        return res.status(400).send({ code: 400, message: '闂傚倸鍊风欢锟犲矗鎼淬劌绐楁慨姗€顤傞弫濠囨煕椤愩倕鏋旈柍缁樻⒒閳ь剙绠嶉崕閬嶆偋閸℃稑鍌ㄩ柡澶嬪灍濡插牓鏌熼幑鎰垫綈妞ゅ繒濞€閺? '});
    }
    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '闂傚倸鍊风欢锟犲矗鎼淬劌绐楁慨姗€顤傞弫濠囨煕椤愮姴鍔氶柛鎰ㄥ亾闂備胶绮幐绋棵规搴㈠厹闁逞屽墯缁绘盯骞嬮悙鏉戠缂備礁顦遍弫濠氥€佸Δ鈧…銊╁川椤旂厧骞? '});
    }
    return sendCode({ email, type: CODE_TYPES.REGISTER, res });
}

exports.getresetcode = async (req, res) => {
    const { account, email } = req.body;
    if (!account || !email) {
        return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鐢稿礉瑜忕划濠氬箣閿濆啩姹楅梺绉嗗嫷娈旀俊鐐垫櫕閳ь剙鍘滈崑鎾绘煕閺囥劌浜楃紒顕嗙磿缁辨挻鎷呴崫鍕戙垻鎲搁弶娆炬Ш缂侇噮鍘藉鍕箛椤撶偞鐣遍梻浣烘嚀閻°劎鏁悢铏圭焼閻庯綆鍓涚壕? '});
    }
    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '闂傚倸鍊风欢锟犲矗鎼淬劌绐楁慨姗€顤傞弫濠囨煕椤愮姴鍔氶柛鎰ㄥ亾闂備胶绮幐绋棵规搴㈠厹闁逞屽墯缁绘盯骞嬮悙鏉戠缂備礁顦遍弫濠氥€佸Δ鈧…銊╁川椤旂厧骞? '});
    }

    try {
        const [results] = await pool.query('SELECT user_id FROM users WHERE account = ? AND email = ?', [account, email]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鐢稿礉瑜忕划濠氬箣閿濆啩姹楅梺绉嗗嫷娈旂紒鐙呯秮閺屸€愁吋鎼粹€崇婵炲濮寸换鎺旀閹烘鍋愰柟缁樺笧缁夘喚绱撴担璇℃當妞わ箓浜堕崺鈧い鎺嶈兌閳洟鏌ㄥ顓犵瘈闁? '});
        }
        return sendCode({ email, type: CODE_TYPES.RESET_PASSWORD, account, res });
    } catch (err) {
        console.error('Get reset code error:', err);
        return res.status(500).send({ code: 500, message: '婵犲痉鏉库偓妤佹叏閹绢喗鍎楀〒姘ｅ亾闁诡垯鐒﹀鍕箛椤撶偛澹撳┑鐐舵彧缁插潡鈥﹂崼銏犵筏婵炲樊浜濋埛鎴炪亜閹板墎纾挎い锔肩畵閺屾洟宕堕妸銉т患闂? '});
    }
}
exports.register = async (req, res) => {
    const { account, email, password, code, salt } = req.body;
    if (!account || !email || !password || !code || !salt) {
        return res.status(400).send({ code: 400, message: '闂傚倷绀侀幉锟犳偡閵夆晛纾圭憸鐗堝笒濮规煡鏌ｉ弬鎸庢喐闁崇粯姊婚埀顒€绠嶉崕閬嶅箠閹版澘姹叉慨妯垮煐閻? '});
    }

    const registerCodeKey = getCodeKey(CODE_TYPES.REGISTER, email);
    const entry = codes.get(registerCodeKey);
    if (!entry) {
        return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鏉懨洪妶澶婂簥闁哄被鍎遍崒銊︾箾閹存瑥鐏柛銈嗘⒒閳ь剛鎳撶€氼厼顭垮Ο鐓庣筏闁割煈鍟ｉ弮鍫熷亹闁肩⒈鍓涢崝顕€姊烘导娆戠暠妞わ妇鏁婚獮? '});
    }

    if (Date.now() > entry.expires) {
        codes.delete(registerCodeKey);
        return res.status(400).send({ code: 400, message: '婵犲痉鏉库偓妤佹叏閹绢喗鍎楀〒姘ｅ亾闁诡垯鐒﹀鍕箛椤撶偛澹撳┑鐐舵彧缁插潡鈥﹂崼銉ュ惞闁圭儤顨呯痪褔鏌嶆潪鎵妽濠㈣泛瀚换婵嬪焵? '});
    }

    if (entry.attempts >= entry.maxAttempts) {
        codes.delete(registerCodeKey);
        return res.status(400).send({ code: 400, message: '婵犲痉鏉库偓妤佹叏閹绢喗鍎楀〒姘ｅ亾闁诡垯鐒﹀鍕箛椤撶偛澹撳┑鐐舵彧缁蹭粙骞楀鍐冩帡鏁冮崒娑樹化闂佹悶鍎崝宥囩矆閸愨斂浜滈柟閭﹀厵閸嬨垻鈧鍣崑濠囩嵁韫囨挾鏆嗛柍褜鍓涚划濠氬冀瑜滈悢鍡涙煠閸濄儲鏆╅柛鐔诲皺缁辨帗娼忛妸褏鐣奸梺褰掝棑婵炩偓闁诡喗绮撻幐濠冨緞鐎ｅ吀鎴烽梻鍌欑閹碱偊宕愮憴鍕灁濞寸姴顑囧畵渚€鐓崶銊р槈闁? '});
    }

    if (entry.code !== String(code).trim()) {
        entry.attempts += 1;
        codes.set(registerCodeKey, entry);
        return res.status(400).send({ code: 400, message: '婵犲痉鏉库偓妤佹叏閹绢喗鍎楀〒姘ｅ亾闁诡垯鐒﹀鍕箛椤撶偛澹撳┑鐐存尰閸╁啴宕戦幘缁樼厸濞达綁娼婚崝鐔兼煙? '});
    }

    codes.delete(registerCodeKey);

    const checkSql = 'SELECT * FROM users WHERE email = ?';
    try {
        const [results] = await pool.query(checkSql, [email]);

        if (results.length > 0) {
            return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鏉懨洪姀銈呯？闁汇垻顭堢壕濠氭煛瀹ュ骸浜炲☉鎾崇Ч閺屾稑螖閸愩劋绮堕梺鎼炲€栫敮妤冩崲濞戞瑥绶為柛顐ｇ箓椤牓姊? '});
        }

        const user_id = crypto.randomUUID();
        const sql = 'INSERT INTO users (account, user_id, email, password, username, salt,avatar) VALUES (?, ?, ?, ?, ?, ?,?)';
        const defaultAvatar = 'defaultavatar.png';
        const defaultName = `闂傚倷鐒﹀鍨焽閸ф绀夌€广儱顦弰?{account}`;

        await pool.query(sql, [account, user_id, email, password, defaultName, salt, defaultAvatar]);
        return res.send({ code: 200, message: '濠电姷鏁搁崑娑⑺囬銏犵鐎光偓閸曨偉鍩炴繛瀵稿Т椤戝懐绮婚敐澶嬬厵闂侇叏绠戞晶顔姐亜? '});
    } catch (err) {
        console.error('Registration error:', err);
        return res.status(500).send({ code: 500, message: '濠电姷鏁搁崑娑⑺囬銏犵鐎光偓閸曨偉鍩為梺鍏间航閸庤京娆㈤悙鍝勭骇闁割偒鍋勬禍顖滄偖? '});
    }
}

exports.resetpassword = async (req, res) => {
    const { account, email, code, password, salt } = req.body;
    if (!account || !email || !code || !password || !salt) {
        return res.status(400).send({ code: 400, message: '闂傚倷绀侀幉锟犳偡閵夆晛纾圭憸鐗堝笒濮规煡鏌ｉ弬鎸庢喐闁崇粯姊婚埀顒€绠嶉崕閬嶅箠閹版澘姹叉慨妯垮煐閻? '});
    }

    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '闂傚倸鍊风欢锟犲矗鎼淬劌绐楁慨姗€顤傞弫濠囨煕椤愮姴鍔氶柛鎰ㄥ亾闂備胶绮幐绋棵规搴㈠厹闁逞屽墯缁绘盯骞嬮悙鏉戠缂備礁顦遍弫濠氥€佸Δ鈧…銊╁川椤旂厧骞? '});
    }

    const resetCodeKey = getCodeKey(CODE_TYPES.RESET_PASSWORD, email);
    const entry = codes.get(resetCodeKey);
    if (!entry) {
        return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鏉懨洪妶澶婂簥闁哄被鍎遍崒銊︾箾閹存瑥鐏柛銈嗘⒒閳ь剛鎳撶€氼厼顭垮Ο鐓庣筏闁割煈鍟ｉ弮鍫熷亹闁肩⒈鍓涢崝顕€姊烘导娆戠暠妞わ妇鏁婚獮? '});
    }

    if (entry.account && entry.account !== account) {
        return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鐢稿礉瑜忕划濠氬箣閿濆啩姹楅梺鍦焾濞寸兘鍩㈤弮鍫濈婵烇綆鍓欐俊璺ㄢ偓瑙勬穿缂嶄線骞冭ぐ鎺戠倞闁挎洑绀侀崢锟犳⒑缂佹澧紒顔肩Ф缁瑦寰勬繝搴℃倯闂佸憡渚楅崢楣冨春瀹ュ鈷? '});
    }

    if (Date.now() > entry.expires) {
        codes.delete(resetCodeKey);
        return res.status(400).send({ code: 400, message: '婵犲痉鏉库偓妤佹叏閹绢喗鍎楀〒姘ｅ亾闁诡垯鐒﹀鍕箛椤撶偛澹撳┑鐐舵彧缁插潡鈥﹂崼銉ュ惞闁圭儤顨呯痪褔鏌嶆潪鎵妽濠㈣泛瀚换婵嬪焵? '});
    }

    if (entry.attempts >= entry.maxAttempts) {
        codes.delete(resetCodeKey);
        return res.status(400).send({ code: 400, message: '婵犲痉鏉库偓妤佹叏閹绢喗鍎楀〒姘ｅ亾闁诡垯鐒﹀鍕箛椤撶偛澹撳┑鐐舵彧缁蹭粙骞楀鍐冩帡鏁冮崒娑樹化闂佹悶鍎崝宥囩矆閸愨斂浜滈柟閭﹀厵閸嬨垻鈧鍣崑濠囩嵁韫囨挾鏆嗛柍褜鍓涚划濠氬冀瑜滈悢鍡涙煠閸濄儲鏆╅柛鐔诲皺缁辨帗娼忛妸褏鐣奸梺褰掝棑婵炩偓闁诡喗绮撻幐濠冨緞鐎ｅ吀鎴烽梻鍌欑閹碱偊宕愮憴鍕灁濞寸姴顑囧畵渚€鐓崶銊р槈闁? '});
    }

    if (entry.code !== String(code).trim()) {
        entry.attempts += 1;
        codes.set(resetCodeKey, entry);
        return res.status(400).send({ code: 400, message: '婵犲痉鏉库偓妤佹叏閹绢喗鍎楀〒姘ｅ亾闁诡垯鐒﹀鍕箛椤撶偛澹撳┑鐐存尰閸╁啴宕戦幘缁樼厸濞达綁娼婚崝鐔兼煙? '});
    }

    try {
        const [results] = await pool.query('SELECT user_id FROM users WHERE account = ? AND email = ?', [account, email]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鐢稿礉瑜忕划濠氬箣閿濆啩姹楅梺绉嗗嫷娈旂紒鐙呯秮閺屸€愁吋鎼粹€崇婵炲濮寸换鎺旀閹烘鍋愰柟缁樺笧缁夘喚绱撴担璇℃當妞わ箓浜堕崺鈧い鎺嶈兌閳洟鏌ㄥ顓犵瘈闁? '});
        }

        await pool.query('UPDATE users SET password = ?, salt = ?, updated_at = NOW() WHERE account = ? AND email = ?', [
            password,
            salt,
            account,
            email,
        ]);

        codes.delete(resetCodeKey);
        return res.send({ code: 200, message: '闂備浇顕ч柊锝咁焽瑜嶈灋婵炴垯鍨洪崑澶嬬節婵犲倻澧涢柣鎾冲€婚埀顒€绠嶉崕鍗灻洪妸鈺佸嚑闁稿瞼鍋為悡娆撴倵濞戞顏呮叏閸パ€鏀? '});
    } catch (err) {
        console.error('Reset password error:', err);
        return res.status(500).send({ code: 500, message: '闂備浇顕ч柊锝咁焽瑜嶈灋婵炴垯鍨洪崑澶嬬節婵犲倻澧涢柣鎾冲€婚埀顒€绠嶉崕鍗灻洪妸鈺佸嚑闁稿本鍑归悢鍡涙煙椤栨稑顥嬬紒銊ユ健閹? '});
    }
}
exports.getsalt = async (req, res) => {
    const { account } = req.body;

    const sql = 'SELECT salt FROM users WHERE account = ?';
    try {
        const [results] = await pool.query(sql, [account]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鐢稿礉瑜忕划濠氬箣閿濆啩姹楅梺鍦焾濞寸兘鍩㈤弮鍌楀亾楠炲灝鍔氶柟铏姍楠炴鎮╃紒妯煎幈? '});
        }
        const salt = results[0].salt;
        return res.send({ code: 200, message: '闂傚倷绀侀崥瀣磿閹惰棄搴婇柤鑹扮堪娴滃綊鏌涢妷顔煎缂佺媴缍侀弻鐔兼焽閿曗偓婢ь喗銇?', data: { salt } });
    } catch (err) {
        console.error('Get salt error:', err);
        return res.status(500).send({ code: 500, message: '闂傚倷绀侀崥瀣磿閹惰棄搴婇柤鑹扮堪娴滃綊鏌涢妷锝呭缂佸墎鍋ゅ鍫曞醇椤愵澀鍑介悶? '});
    }
}

exports.login = async (req, res) => {
    const { account, password } = req.body;
    console.log(account, password)
    // 闂傚倷绀侀幉锛勬暜閸ヮ剙纾归柡宥庡幖閽冪喖鏌涢妷顔煎闁告瑥锕ラ妵鍕冀閵娧屾殹闂佺楠搁敃顏堝蓟閿熺姴閱囨繝鍨姈绗戦梻浣风串缂嶅棝宕滈悢濂夊殨妞ゆ劑鍊愰崑鎾绘濞戞瑥鏆堥梺浼欑秮娴滃爼寮诲☉妯锋瀻闊洦鎸撮崑鎾广亹閹烘垶杈?
    if (!account || !password) {
        return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鏉懨洪妶澶婂簥闁哄被鍎查弲鏌ユ煟閹邦剚鎯堢紒鈧崘鈺冪闁糕剝锚缁楁帗銇勯敂瑙勬珚闁哄本绋戦埢搴ょ疀閹捐懕鈺呮⒑瑜版帗鏁卞鐟版閸┾偓妞ゆ帒瀚☉褎淇婇锝囨创闁? '});
    }

    // 濠电姷顣藉Σ鍛村磻閳ь剟鏌涚€ｎ偅宕岄柡宀嬬磿娴狅妇鎷犻幓鎺懶撳┑鐘灱濞夋稓鈧碍婢橀悾鐑芥晲婢跺鍙嗛柣搴秵閸婏綁鏁冮崒娑氬幈濠殿喗锚婢т粙鎮鹃柆宥嗙厽閹烘娊宕濋幋婵堟殾?
    const checkSql = 'SELECT * FROM users WHERE account = ?';
    try {
        const [results] = await pool.query(checkSql, [account]);

        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂備浇宕垫慨鐢稿礉瑜忕划濠氬箣閿濆啩姹楅梺鍦焾濞寸兘鍩㈤弮鍌楀亾楠炲灝鍔氶柟铏姍楠炴鎮╃紒妯煎幈? '});
        }

        const user = results[0];
        
        user.avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${user.avatar}` 
        // 闂傚倷绀佸﹢閬嶁€﹂崼銉嬪洭骞庨弬銈囩◤濠德板€曢幊蹇涘吹瀹€鍕厾缁炬澘宕晶顖炴煛閸涱喗鍊愰柡宀€鍠撻埀顒佺⊕閿氬┑顔兼搐閳规垿顢欑憴鍕彋濡ょ姷鍋愰崑鎾寸箾鏉堝墽鎮奸柡鍜佸亰閹垽宕ㄧ€涙鍘?
        // role 婵?0 闂?userRouter()闂傚倷鐒︾€笛呯矙閹达附鍤愭い鏍仜閻鏌ｉ幇闈涘妞も晝鍏橀弻鈥愁吋鎼粹€斥拻濠电偟銆嬬换婵嬪蓟閵堝鍋￠柡澶庢硶妤犲洤鈹戦悙鑼缂佺粯锚椤曪綁顢氶埀顒€顕ｉ悽鍛婂仺闁汇垹鐏氶～鏃堟⒑閸濆嫷妲撮柡鍛矒瀵濡搁妷鍐╂そ瀵粙顢橀悙缂庢洟鏌ｈ箛鏇炰粶濠⒀嗗Г缁旂喐寰勯幇顓犲幗闂侀潧顭堥崕閬嶎敂椤掑嫭鐓熸い鎾卞灮閻ｆ椽鏌?
        const routes = user.role === 0 || user.role === '0' ? userRouter() : doctorRouter();

        // 婵犲痉鏉库偓妤佹叏閹绢喗鍎楀〒姘ｅ亾闁诡垯鐒﹀鍕沪缁嬪じ澹曢梻鍌氱墛缁嬫帡藟閻樼粯鐓?
        const isPasswordValid = password === user.password;
        if (!isPasswordValid) {
            return res.status(400).send({ code: 400, message: '闂備浇顕ч柊锝咁焽瑜嶈灋婵炴垯鍨洪崑澶嬬節婵犲倻澧涢柣鎾卞劜缁绘盯宕卞Ο杞板垔闂? '});
        }

        const token = sign({ user_id: user.user_id, account: user.account, email: user.email });
        return res.send({
            code: 200,
            message: '闂傚倷娴囬惃顐﹀幢閳轰焦顔勭紓鍌氬€哥粔瀵哥矓瑜版帞宓侀悗锝庡枛缁犳稒銇勯幒鍡椾壕濡?',
            data: {
                token,
                account: user.account,
                username:user.username,
                email:user.email,
                avatar: user.avatar,
                user_id: user.user_id,
                birthday: user.birthday,
                real_name: user.real_name,
                mobile: user.mobile,
                gender: user.gender,
                motto: user.motto,
                role: String(user.role), // 闂佽瀛╅鏍窗閺嶎厼绠规い鎰剁畱閺勩儲淇婇妶鍕妽濠殿喗绮嶉妵鍕箣閿濆懎濮风紓浣插亾閻庯綆鍠楅崐鍨箾閹寸偟鎳愭繛鍫熒戦妵鍕箣濠婂懎濡界紓?
                routes
            }
        });
    } catch (err) {
        console.error('Login error:', err);
        return res.status(500).send({ code: 500, message: '闂傚倷娴囬惃顐﹀幢閳轰焦顔勭紓鍌氬€哥粔瀵哥矓闂堟侗鍤楅柛鏇ㄥ墯缂嶅洦銇勯幇鈺佸壘? '});
    }
}


exports.getuserinfo = async (req, res) => {
    const { user_id } = req.auth;
    console.log(user_id)
    // 闂傚倷绀侀幖顐ょ矓閻戞枻缍栧璺猴功閺嗐倕銆掑锝呬壕闂佸湱鍋ㄩ崹褰掓偩閿熺姴绾ч悹鎭掑妽閸嬔囨⒒娴ｅ湱婀介柛鏂跨灱閳ь剚鍑归崜鐔奉嚕椤愶富鏁婇柣锝呭閺嬫牠姊洪柅鐐叉噺閸庢紳 闂傚倷绀侀幉锟犫€﹂崶鈺佸灊妞ゆ牜鍋涘Ч鏌ユ煟閺冨倸甯剁紒鐘插级閵囧嫰寮崶褌姹楀┑顔角滈崝鎴﹀蓟閻斿吋鍋い鏍ㄧ〒閵嗗﹤鈹戦悙瀛樼稇妞わ缚鍗抽獮鍡涘籍閸繄鐫勯梺绋挎湰缁嬫捇寮抽悩缁樷拺閺夌偞濯介崗灞筋熆瑜庨〃鍛存偩?
    try {
        const sql = 'SELECT account,username,email,avatar,user_id,birthday,real_name,mobile,gender,motto,role FROM users WHERE user_id = ?';
        const [results] = await pool.query(sql, [user_id]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂傚倷鐒﹀鍨焽閸ф绀夌€广儱顦弰銉︾箾閹寸偟鎳呴柍缁樻⒒閳ь剙绠嶉崕閬嶅箠閹版澘绠洪柣妯肩帛閻? '});
        }
        const userinfo = results[0];

        // --- 缂傚倸鍊搁崐鐑芥嚄閸洖绐楅柡鍥ュ焺閺佸洭鏌熼梻瀵割槮闁哄绶氶弻锝呂旈埀顒勬偋閸℃瑧鐭?---
        // 1. 闂傚倷鑳堕…鍫㈡崲濡も偓閳诲秹寮撮姀鐘崇€梺缁樺姇閹碱偊寮?(闂佽崵鍠愮划搴㈡櫠濡ゅ懎绠伴柛娑橈攻濞呯娀鏌ｅΟ鑲╁笡闁稿鍔戦弻鏇熺節韫囨洜鏆犻梺缁樻尰濞茬喖寮诲☉婊呯杸婵﹩鍘捐ぐ褔姊烘潪鎷屽厡闁稿鍋熺划瀣吋婢跺﹤鑰垮┑掳鍊曢敃銉╁煝婵傚憡鐓熼煫鍥ㄦ尵缁犳煡鏌涢妸銉ユ毐閺?
        const [followResult] = await pool.query('SELECT COUNT(*) as count FROM user_follow WHERE follower_id = ?', [user_id]);
        userinfo.follow_count = followResult[0].count;

        // 2. 缂傚倸鍊风欢锟犲窗閺嶎厔鍥敊閸撗呯暥闂佹寧绻傞ˇ顖炲几?(婵犵數濮伴崹濂稿春閺嶎厽鍤屽Δ锝呭暞閸庡秵銇勯弽銊с€掓い鈺傜叀閺屾稑鈹戦崱妤婁患閻熸粍澹嗘慨鐢垫崲濞戞瑥绶為柛顐ｇ箓椤棛绱撴笟鍥╁帎闁靛牆鍟╁Ч妤呮⒑鐟欏嫬鍔ら柛鐔锋健璺柛娑樼摠閻撶喐銇勯顐㈠濠碘€茬矙閺?
        const [fansResult] = await pool.query('SELECT COUNT(*) as count FROM user_follow WHERE followed_id = ?', [user_id]);
        userinfo.fans_count = fansResult[0].count;

        // 3. 闂傚倷绀侀幗婊勬叏閻㈤潧鍨濈€广儱顦介弫鍐归悩宸剰闁?(闂佽崵鍠愮划搴㈡櫠濡ゅ懎绠伴柛娑橈攻濞呯娀鏌ｅΟ鑲╁笡闁稿鍔戦弻鏇熺節韫囨洜鏆犻梺缁樻尰濞茬喖寮婚敐澶婄疀妞ゆ洖鎳忛弫顖滅磽娴ｇ鈧綊宕濋弽顐ょ焿鐎广儱顦獮銏′繆閵堝拑鏀婚柍璇层偢閺岋綀绠涢幘鍓侇唹闂佹悶鍔岄悥鐓庮嚕閹间礁绀冩い蹇撴瀹?
        const [likeResult] = await pool.query('SELECT COUNT(*) as count FROM article_like WHERE user_id = ?', [user_id]);
        userinfo.like_count = likeResult[0].count;

        const [collectResult] = await pool.query('SELECT COUNT(*) as count FROM article_collect WHERE user_id = ?', [user_id]);
        userinfo.collect_count = collectResult[0].count;

        userinfo.role = String(userinfo.role); // 闂佽瀛╅鏍窗閺嶎厼绠规い鎰剁畱閺勩儲淇婇妶鍕妽濠殿喗绮嶉妵鍕箣閿濆懎濮风紓浣插亾閻庯綆鍠楅崐鍨箾閹寸偟鎳愭繛鍫熒戦妵鍕箣濠婂懎濡界紓?
        userinfo.avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${userinfo.avatar}` 
        
        // 闂傚倷绀侀幉锟犲蓟閿濆绀夌€广儱顦悞鍨亜閹达絾纭堕柛鏂跨Ч閺屾稖顦查柨鏇ㄤ簻閻ｅ嘲鈹戠€ｎ偄浜归梺鎯х箰濠€閬嶅船閹绢喗鈷戞慨鐟版搐閻忊晝鎲搁弶娆炬Ч缂佸矁椴哥换婵嬪炊瑜忛悾鍐差渻閵堝棛澧﹂柛濠冾殘缁牊寰勫畝鈧Λ顖涖亜閹炬鍟悘鍡欑磽娴ｈ櫣甯涚€光偓缁嬭法鏆︽慨妯垮煐閻撱儵鎮楅敐搴′簽闁告ɑ鍔栨穱濠囨倷椤忓嫧鍋撳Δ鍛瀬閻犲洤妯婇悞钘壝归崗鍏肩稇閻熸瑱绠撻獮鏍垝閸忓浜鹃柟棰佺劍閻庮偆绱撻崒娆戝妽婵☆偄绻樺畷褰掓偨缁嬭法顦у┑顔姐仜閸嬫挻顨ラ悙鑼鐎规洖缍婇、娆撴嚃閳轰礁绗撻梻浣藉吹婵磭鎷冮敃鍌氬瀭闁规儼妫勯弸?
        userinfo.routes = userinfo.role === '0' ? userRouter() : doctorRouter();
        
        return res.send({ code: 200, message: '闂傚倷绀侀崥瀣磿閹惰棄搴婇柤鑹扮堪娴滃綊鏌涢妷顔煎缂佺媴缍侀弻鐔兼焽閿曗偓婢ь喗銇?', data: userinfo });
    } catch (err) {
        console.log(err)
        return res.status(500).send({ code: 500, message: '闂傚倷绀侀崥瀣磿閹惰棄搴婇柤鑹扮堪娴滃綊鏌涢妷顔煎闁稿鍔戦弻鏇熺節韫囨洜鏆犻梺缁樻尰濞叉牞褰侀梺鎼炲劵缁茶姤鏅堕幓鎹楀綊鎮℃惔銏犳閻庡灚婢樼€氼厼顭囪箛娑辨晝闁? '});
    }
}

exports.upavatar = async (req, res) => {
    const { user_id } = req.auth;
    console.log(req.file);
    // 濠电姷顣藉Σ鍛村磻閳ь剟鏌涚€ｎ偅宕岄柡宀嬬磿娴狅妇鎷犻幓鎺戭潥婵犵鈧啿绾ч柟顔煎€搁悾鐑藉Ψ閳哄倹娅嗛梺鍏间航閸庢娊鎮鹃幎鑺モ拺闁告繂瀚埀顒傤焾鐓ら柨婵嗘噳閺嬪酣鏌曡箛銉х？闁崇粯鏌ㄩ埞鎴︽偐鏉堫偄鍘￠梺?
    if (!req.file) {
        return res.cc(400, "婵炲备鍓濆﹢浣圭▔婵犱胶鐐婇柡鍌氭矗濞?");
    }
    // 闂備浇顕х换鎰崲閹邦儵娑樷枎閹惧啿鍤戦梺鍛婂姀閺呮繈銆呴悜鑺ョ厱妞ゆ劧绲剧粈鈧┑鐐叉噷閸ㄤ粙寮婚敓鐘茬＜婵炴垶鐟ч崙锟犳⒑閸︻収鍔滅紒缁樼箓閻ｇ兘濡烽妷顔兼倯闂佸憡渚楅崣搴☆焽鏉堛劎绠鹃柟瀵稿仦鐏忣參鏌ㄩ弴妯衡偓婵嬬嵁閸愩剮鏃堝礃椤忓棴绱抽梻?
    if (req.file) {
        const ext = path.extname(req.file.originalname);
        const newPath = req.file.path + ext;
        fs.renameSync(req.file.path, newPath);
        const filename = path.basename(newPath);
        console.log("闂佹彃绉撮幊锟犲触瀹ュ懏鍊甸柣銊ュ閺嬪啯绂掔捄鐑樺€?", filename);

        try {
            const sql = "UPDATE users SET avatar = ? WHERE user_id = ?";
            await pool.query(sql, [filename, user_id]);
            const avatar = `${process.env.DB_HOST}:${process.env.PORT}/uploads/${filename}`;
            return res.send({ code: 200, message: '闂傚倷绀侀幖顐⒚洪妶澶嬪仱闁靛ň鏅涢拑鐔封攽閻樺弶鎼愮紒鐙呯秮閺岀喖鏌囬敃鈧晶顔姐亜?', data: { avatar } });
        } catch (err) {
            console.log(err)
        }
    }
}




exports.addfamilyfiles = async(req,res) =>{
    //1.婵犵數鍋涢顓熸叏鐎靛摜鐜婚柟顓熻埗en闂傚倷绀侀崥瀣磿閹惰棄搴婇柤鑹扮堪娴滃綊鏌涢敐鍛伇
    const { user_id } =req.auth;
    const { familyUserInfo } = req.body;
    // console.log(decryptedData(familyUserInfo)) // 闂備浇宕甸崰鎰版偡鏉堚晛绶ゅù鐘差儐閸庡﹪鏌熸潏鍓х暠閻熸瑱绠撻獮鏍ㄦ綇閸撗吷戦梺浼欑到瀹曨剝褰侀梺鎼炲劵缁茶姤鏅堕幓鎹?
    const { real_name,birthday,gender,id_card } = decryptedData(familyUserInfo);

    const id_card_encryp = encryptedData(id_card);
    if(!real_name | !birthday | !gender | !id_card) {
        return res.send({code:401,message:'闂備浇宕垫慨鏉懨洪妶澶婂簥闁哄被鍎查弲鏌ユ煟閹邦剚鎯堢紒鈧崘鈺冪闁糕剝顨堢粻鎶芥煛閸℃ê鍝洪柡灞稿墲閹峰懏绗熼娑辨闂傚倸鍊歌墝闁哄懏绮庣划瀣箳濡も偓缁狅綁鏌熼崫鍕ょ紒鐘冲哺濮?'});
    }
    try {
        // 2.闂傚倷绶氬鑽ゆ嫻閻旂厧绀夌€广儱鐗勬禍褰掓煕閹伴潧鏋涚紒鈧崒鐐寸厪濠㈣泛鐗嗛埀顒侇殜椤㈡ê煤椤忓懐鍘遍梺瑙勫劤绾绢厼鏆╂俊鐐€愰弲顏嗙不閹炬剚鍤曞┑鐘宠壘鍞悷婊冩捣缁鈻庨幘瀵稿幐婵炶揪绲介幖顐︺€傞懖鈹惧亾鐟欏嫭灏柣鎺炵畵楠炲棝寮崼婵堫啋闂佸憡鍔栬ぐ鍐ㄢ枔閵壯呯＝闁稿本鐟чˇ锔剧磼缂佹ê鐏ラ崡閬嶆煙闂傚顦﹂悷娆欑畵閺屻劑寮崶顬挾绱掗悩鍐叉诞闁哄本绋戦～婵嬵敆娴ｈ瀚抽梻浣虹帛椤ㄥ﹥绂嶉崼鏇炵畾闁告劦鍠栫粈瀣亜閹板墎鍒伴柍褜鍓氭繛濠囧箖濡も偓閳藉鈻庡鍕媰缂傚倷绶￠悡澶屾崲濠靛鏋佺€广儱鎳愰弳鍡涙煕閹伴潧鏋ら柛娆愬姈缁绘稓鈧數顭堝瓭闂侀€炲苯澧伴柛鐘虫尭鍗遍柛顐犲劜閳锋垿鏌熺紒妯虹鐎涙繂顪冮妶蹇曠暠鐎殿喖澧庣划娆愮節閸ャ劌浜滈梺鍛婃尫閼冲爼骞夎ぐ鎺撶厽?
        // 濠电姷鏁搁崑娑⑺囬銏犵鐎广儱顦粈鍫澝归悡搴ｆ憼闁哄拋鍓氶幈銊ヮ潨閸℃绠哄┑鐐茬墕閻栧ジ寮婚悢鐑樺珰闁炽儴娅曢悘鍫㈢磽娴ｉ潧濮€濡炴潙鎽滅划娆愬緞閹板灚鏅ｉ梺缁樺姇閻忔岸骞夋總鍛娾拺缂佸鍎婚～锕傛煕閺傚潡顎楅柍缁樻崌楠炲鏁冮埀顒勫矗婵犲啨浜滈柡宥冨姀婢规ɑ銇勯顒傜М闁诡喗顨婂Λ鍐ㄢ槈濞嗘ɑ顥ｉ梻浣筋嚃閸犳銆冩繝鍥х畾闁告劦鍠栫粈瀣亜閺囨浜鹃梺缁樻尨閺呮盯婀侀梺缁樕戠粊鎾磻閹剧粯鍋勯柣鎴烇供濞兼棃姊绘担鐟邦嚋缂佸鍨垮鐢割敆娴ｈ鐝烽悗骞垮劚濡盯銆呴悜鑺ョ厪濠㈣埖绋戦々顒勬煕濞嗗苯浜鹃梻浣藉吹婵潙煤閵忋倕鍨傞柛婵嗗濞撳鏌涚仦鍓с€掗柍缁樻礋閺岋綁寮埀顒€顪冮崹顔氭椽鏁愭径瀣幗濡炪値鍋掗崜娆愪繆閻撳簶鏀芥い鏃€鍎虫禒褔鏌嶈閸撶喎顭囪铻炴俊銈呮噹缁犳牗淇婇妶鍛櫤闁稿骸绉归弻娑㈠即閵娿儰绨梺?
        const sql = 'SELECT * FROM familyfiles WHERE (real_name = ? AND user_id = ?) OR id_card = ?';
        const [results] = await pool.query(sql, [real_name, user_id, id_card_encryp]);
        if (results.length > 0) {
            return res.send({ code: 400, message: '闂佽崵鍠愮划搴㈡櫠濡ゅ懎绠伴柛娑橈攻濞呯娀鏌ｅΟ纰辨毌闁稿鎸惧☉鐢稿川椤斾勘鈧劕鈹戦悙鏉戠伌婵炰匠鍥モ偓鍛附閸涘﹥娅滈梺绯曟閺呮粓寮悽鍛娾拺闁荤喐澹嗛幗鐘绘煕閺冣偓濞茬喖鐛径鎰鐎瑰壊鍠栭弲鐘绘⒑閸︻厾甯涢悽顖滃仱楠炴鎮╃紒妯煎幈? ',data:{results}});
        }
        // 3.濠电姷鏁搁崑娑欏緞閸ヮ剙绀堟繝闈涙４閼板灝銆掑锝呬壕閻庤娲橀懝楣冨煝鎼淬劌绠涙い鎺戝€婚妶鐑芥⒒娴ｄ警鐒剧紒璇茬墦瀹曟洟寮婚妷銉﹁緢闂佺粯姊婚崢褏绮婚崣澶堜簻闁哄啫娲ゆ禍瑙勬叏?
        const sql2 = 'INSERT INTO familyfiles (user_id,real_name,birthday,gender,id_card, id_card_encryp) VALUES (?, ?, ?, ?, ?, ?)';
        await pool.query(sql2, [user_id,real_name,birthday,gender,id_card_encryp,id_card_encryp]);
        return res.send({ code: 200, message: '濠电姷鏁搁崕鎴犵礊閳ь剚銇勯弴鍡楀閸欏繘鏌ｉ幇顒佹儓缂佺媴缍侀弻鐔兼焽閿曗偓婢ь喗銇? '});
    } catch (err) {
        console.log(err)
    }
}



exports.getfamilyfiles = async (req, res) => {
    const { user_id } = req.auth;
    try {
        // 婵犵數鍋犻幓顏嗙礊閳ь剚绻涙径瀣鐎?DATE_FORMAT 闂備浇顕х换鎰崲閹邦儵娑樷枎瀵邦偅鐩崺锟犲川椤撶偟褰夐梻浣虹帛閺屻劑骞楀鍕彾闁归偊鍠掗崑鎾斥枔閸喗鐏堢紓浣虹帛閸旀鍩€椤掑嫭娑х€殿喖澧庣划娆愬緞閹邦兛绱堕梺鍛婃处閸樹粙骞夐懡銈囩＝濞达綀顕栧▓锝囩磽閸屾稒鐨戦柟韫嵆瀹曞崬鈽夊▎鎰彨闁诲骸鍘滈崑鎾绘煕閺囥劋绨界紒杈ㄥ哺濮婅櫣绮欑捄銊ь唶缂備礁顦靛褔鈥旈崘顔肩＜闁绘劘灏欓ˇ鍗炩攽閻愬弶鈻曞ù婊勭箞閺佸秹寮介‖?
        const sql = 'SELECT id, real_name, DATE_FORMAT(birthday, "%Y-%m-%d") as birthday, gender, id_card FROM familyfiles WHERE user_id = ?';
        const [results] = await pool.query(sql, [user_id]);
        // 闂備礁鎼ˇ顐﹀疾濠婂牆钃熼柕濞垮剭濞差亜鍐€妞ゆ劗鍠庢禍楣冩煟閻斿憡绶叉い銊︾懅缁辨帡鈥﹂幒鏃傦紵闂佺灏欐晶妤呭箯閸涙潙绀堥柟缁樺笚椤斿繘姊绘担鍛婂暈婵﹦绮幈銊╁箻椤旇棄鍓ㄩ梺纭呮彧闂勫嫰宕曞澶嬬厱闁哄洢鍔屾禍鐐烘煙閻ｅ苯鏋戠紒缁樼洴瀹曠厧顭ㄩ崨顖樺仭缂傚倷鑳剁划顖炩€﹂崶顒€绠栭柡澶庢硶閺嗗棝鏌涢幇顒€鏆為悽顖滃仱閸┾偓?
        
        if (results.length === 0) {
            return res.send({ code: 200, message: '闂佽崵鍠愮划搴㈡櫠濡ゅ懎绠伴柛娑橈攻濞呯娀鏌ｅΟ鑲╁笡闁稿鍔戦弻鏇熺節韫囨洜鏆犻梺缁樻尰濞茬喖骞冨Δ鍐╁厹闁告侗鍠氶妴鎰攽閻愭潙鐏存繛浣冲洢鈧懏绺介崨濠冩珳闂佺硶妾ч弲婊堝极閸偆绠鹃柨婵嗘噺缁€宀勬煕閹惧绠栭悗闈涖偢瀹曘劑顢欓柨顖涚亙闂備焦鍎崇换鎰板储濠婂牆鏋? ',data:{results}});
        }
        return res.send({ code: 200, message: '闂傚倷绀侀崥瀣磿閹惰棄搴婇柤鑹扮堪娴滃綊鏌涢妷顔煎缂佺媴缍侀弻鐔兼焽閿曗偓婢ь喗銇?', data: {results} });
    } catch (err) {
        console.log(err)
    }
}



exports.delfamilyfiles = async (req,res) =>{
    // 1.闂傚倷鑳堕…鍫㈡崲閹扮増鍋嬮柛娑卞灠閸ㄦ繈鏌ｉ弽銊ょ捕ken闂傚倷鑳堕幊鎾诲床閺屻儲鍊舵繝闈涱儏閺勩儳鈧厜鍋撻柛鏇ㄥ墮娴犳椽姊洪棃娑辩叚缂佺姵鍨块幃锟犲即閵忥紕鍘介梺闈涱焾閸庨亶鎮炵徊?
    const { user_id } = req.auth;
    // 2.闂傚倷绀侀崥瀣磿閹惰棄搴婇柤鑹扮堪娴滃綊鏌涢妷銏℃珕闁哥喎鎼湁闁挎繂娴傞悞楣冩煟韫囧﹥娅婃慨濠傤煼瀹曠喖鍩℃担鎻掍壕婵°倐鍋撻柍缁樻崌楠炲鎮╅顫闂佹眹鍨归悘姘跺吹閳ь剛绱撴担闈涘闁绘搫绻濋獮鍡涘礃椤旇偐顦板銈嗗姦閸嬪嫰寮插▎鎾寸厵闁稿繐鍚嬮崕妤呮煕濡湱鐭欏┑鈩冩尦瀹曟帒顫濋崗鑲╊洬闂備礁澹婇崑鍡涘窗鎼淬劍鍊堕柛銉墯閻?
    const { deleteid } = req.body;
    console.log(deleteid)
    // 3.闂備浇顕х换鎰崲閹邦儵娑樷槈閵忕姵鐎梺闈涚墕椤︻垳绮婚敐澶嬬厽闁靛牆楠搁悘杈ㄧ箾鐠囇呯М闁哄本鐩獮鎺楀棘鎼存挻鐎版繝鐢靛仜閹冲酣鏌婇敐澶婄畾闁告劦鍠栫粈瀣亜閹达附鏆滈柛瀣崌瀹曟帒顫濋崗鑲╊洬闂備胶顫嬮崟顑垽姊绘担鍛婂暈婵﹦绮幈銊╁箻椤旇棄鍓?
    const id = decryptedData(deleteid);
    console.log(id)
    try{
        // 闂傚倷鑳堕…鍫㈡崲閹扮増鍋嬪┑鐘叉处閸嬪倿鏌ㄩ悢鍝勑ｉ柛搴㈠灴閹鏁愭惔鈥愁潽闂佸搫妫楃换姗€寮婚悢琛″亾闂堟稒鍟為柣鎺撳閵囧嫰鍩＄€ｎ剛鏆ら悗瑙勬礃瀹€鎼佸箖閳哄啰纾兼俊顖滃帶缂嶅姊绘担鍦菇闁告柨鐭傚畷娲床妤ｅ啯鈷戦柛婵嗗椤忔挳鏌涢妸銈呭祮妤犵偛妫欓幏鍛偘閳ュ厖澹曞┑鐐村灦椤忣亪顢旈崟鎯扳偓?
        const sql = 'SELECT id,real_name FROM familyfiles WHERE user_id = ? and id = ?';
        const [results] = await pool.query(sql, [user_id,id]);
        if(results.length === 0){
            return res.send({code:200,message:'闂傚倷绀侀幉锛勬暜閻愬绠鹃柍褜鍓氱换娑㈠川椤撱垹寮伴梺璇″灠閸熸潙鐣烽悢纰辨晣闁绘柨鎲￠褰掓⒒娴ｅ憡璐℃い銉﹀姇閵嗘帡宕烽鐘电暥婵犮垼娉涙径鍥磻閹炬枼妲堟繛鍜佸弾娴滄粓鏁?'})
        }
        // 闂備浇顕х€涒晝绮欓幒妤佹櫔婵犵數濮崑鎾淬亜韫囨挾澧曠紒鈧崱妯肩闁糕剝顨堢粻浼存煟韫囧﹥娅婃慨?
        const sql2 = 'DELETE FROM familyfiles WHERE user_id = ? and id = ?;' 
        await pool.query(sql2, [user_id,id]);
        return res.send({code:200,message:'闂傚倷绀侀幉锛勬暜閻愬绠鹃柍褜鍓氱换娑㈠川椤撱垹寮板Δ鐘靛仜椤戝鐛崶顒夋晢闁逞屽墴閿?'})
    }catch(err){
        console.log(err)
    }
}

exports.upfamilyfiles = async (req,res) =>{
    // 1.闂傚倷鑳堕…鍫㈡崲閹扮増鍋嬮柛娑卞灠閸ㄦ繈鏌ｉ弽銊ょ捕ken闂傚倷鑳堕幊鎾诲床閺屻儲鍊舵繝闈涱儏閺勩儳鈧厜鍋撻柛鏇ㄥ墮娴犳椽姊洪棃娑辩叚缂佺姵鍨块幃锟犲即閵忥紕鍘介梺闈涱焾閸庨亶鎮炵徊?
    const {user_id}=req.auth;
    // 2.闂傚倷绀侀崥瀣磿閹惰棄搴婇柤鑹扮堪娴滃綊鏌涢妷銏℃珕闁哥喎鎼湁闁挎繂鐗滃鎰磼缂併垹鐏﹂柡宀嬬節閸┾偓妞ゆ帒瀚幑鑸点亜閹捐泛鏋旈柡鍡欏У缁绘盯鏁愰崨顔绢槺闂佸憡鎸荤换鍐偓?
    const {updateinfo} = req.body;
    // 3.闂備浇宕甸崰鎰版偡鏉堚晛绶ゅù鐘差儐閸庡﹪鏌熸潏楣冩闁搞倖姊婚埀顒傛嚀鐎氼厼顭垮Ο鐓庣筏闁秆勵殕閸嬶繝鏌￠崶銊ь暡妞わ妇鍏橀弻鐔哥瑹閸喖顫囬悗娈垮枔閸旀垵鐣烽悜绛嬫晣闁绘梻鍎ゅ▓鎼佹⒒?
    const { id,real_name,gender,birthday} = decryptedData(updateinfo);
    console.log(decryptedData(updateinfo))
    try {
        if(!user_id || !id || !real_name || !gender || !birthday){
            return res.send({code:400,message:'闂備浇宕垫慨鏉懨洪妶澶婂簥闁哄被鍎查弲鏌ユ煟閹邦剚鎯堢紒鈧崘鈺冪闁糕剝顨堢粻鎶芥煛閸℃ê鍝洪柡灞稿墲閹峰懘鎼归崷顓犳濠电儑绲藉ú銈夋晝椤忓牏宓?'})
        }
        // 闂傚倷绀侀幉锛勬暜閸ヮ剙纾归柡宥庡幖閽冪喖鏌涢妷顔煎闁稿鍔戦弻鏇熺節韫囨洜鏆犻梺缁樻尰濞茬喖骞冮悜钘夊嵆婵﹩鍙庡Ο鍌炴⒑闁稓鈹掗柛鏃€鍨甸锝夊Ω閳轰焦宓嶅銈嗘尵閸犳捇寮抽悩缁樼厽閹艰揪缍嗛弨鐗堢箾婢跺鈽夐柍钘夘樀濡啫鈽夋潏銊ь洬闂備焦瀵х换鍌毼涢銏犵哗闁规儼濮ら悡娆撴倵濞戞顏呮叏閸ヮ剚鐓欓柛娆忣槸閳绘洜鈧鍠曢崡鎶姐€佸☉姗嗘僵妞ゆ挾鍋涙晶楣冩⒑鐠囨彃顒㈢紒瀣浮閺佸鈹戦悩顐壕?
        const sql = 'SELECT id,real_name FROM familyfiles WHERE user_id = ? and id = ?';
        const [results] = await pool.query(sql, [user_id,id]);
        if(results.length === 0){
            return res.send({code:200,message:'婵犵數鍎戠徊钘壝归崒鐐茬獥婵°倕鎳庨弸浣糕攽閸屾碍鍟為柛搴＄Ч閺屾盯寮撮妸銉ョ闂佸搫妫楃换姗€寮婚悢鍝勵棜閻庯綆鍋夐崥鍌滅磽娴ｈ娈旀い锕備憾閸┾偓妞ゆ帊鑳堕埊鏇㈡煥濮橆厾绡€闁?'})
        }
        // 闂備浇顕х€涒晝绮欓幒妤佹櫔婵犵數濮崑鎾淬亜韫囨挾澧曠紒鈧崱妯肩闁糕剝顨呴銏ゆ煕濞嗗繒绠婚柡宀嬬節閸┾偓?
        const sql2 = 'UPDATE familyfiles SET real_name = ?, gender = ?, birthday = ? WHERE user_id = ? and id = ?;'
        await pool.query(sql2, [real_name, gender, birthday, user_id, id]);
        return res.send({code:200,message:'婵犵數鍎戠徊钘壝归崒鐐茬獥婵°倕鎳庨弸浣糕攽閸屾粠鐒剧紒鐙呯秮閺岀喖鏌囬敃鈧晶顔姐亜?'})
    }catch{

    }
}

exports.updateuserinfo = async (req, res) => {
    const { user_id } = req.auth;
    const { username } = req.body;
    
    if (!username) {
        return res.send({ code: 400, message: '闂傚倷鐒﹀鍨焽閸ф绀夌€广儱顦弰銉︾箾閹存瑥鐏╅悷娆欏閳ь剙绠嶉崕杈┾偓姘煎櫍閹嘲鈹戠€ｎ偆鍘鹃梺鎯ф禋閸嬪嫰鎮樻繝鍥ㄥ仯闁归偊鍠栭弸鏃傜磼? '});
    }

    try {
        const sql = 'UPDATE users SET username = ? WHERE user_id = ?';
        await pool.query(sql, [username, user_id]);
        return res.send({ code: 200, message: '闂傚倷绀侀幖顐⒚洪妶澶嬪仱闁靛ň鏅涢拑鐔封攽閻樺弶鎼愮紒鐙呯秮閺岀喖鏌囬敃鈧晶顔姐亜? '});
    } catch (err) {
        console.error('Update user info error:', err);
        return res.status(500).send({ code: 500, message: '闂傚倷绀侀幖顐⒚洪妶澶嬪仱闁靛ň鏅涢拑鐔封攽閻樻彃鏆欑紒鍓佸仱瀵爼宕奸顫嚱閻? '});
    }
}



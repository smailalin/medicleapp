const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const { sendMail, emailSignUp } = require('../utils/emailServer.js');
const pool = require('../config/database.js');
const { redisClient } = require('../config/redis');
const { sign } = require('../utils/jwt');
//闂佽娴烽弫鎼佸储瑜斿畷锝夊幢濞嗘劕鏋傞梺鎸庣箓閹虫劕危閺囥垺鐓曢柟杈剧到琚氶梺?
const { decryptedData } = require('../utils/decryptedData')
const { encryptedData } = require('../utils/encryptedData')
const path = require('path');
const fs = require('fs');

const { userRouter,doctorRouter } = require('../utils/returnRoutes.js')

// 缂傚倷鑳舵慨顓㈠磻閹剧粯鐓曟俊銈勭劍缁€鈧梺鍝ュ仜椤曨參鍩€椤掍胶鈯曢柨姘舵煟鎺抽崝鎴濈暦閹烘せ鈧箓骞掗弮鍌ゆП濠电偛顕慨鎾箠鎼达絾顫曢柟杈剧畱閻鏌熺€电校闁哄棗绻橀弻?// Map<`${type}:${email}`, { code, expiresAt, attempts, lastSentAt, account? }>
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
            return res.status(429).send({ code: 429, message: `璇风瓑寰?${waitSeconds} 绉掑悗鍐嶈瘯` });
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
        return res.status(400).send({ code: 400, message: '闂傚倷绶￠崣搴ㄥ窗濮橀鏁婇柛顐ゅ枔閳绘梻鈧箍鍎遍悧鍡涘储閺夋垟妲堥柟鎹愵潐椤忕娀鏌? '});
    }
    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '闂傚倷绶￠崣搴ㄥ窗濮橀鏁婇柛顐犲劚閸愨偓闂佺粯鎸稿ù椋庢兜閳ь剚绻涢幋鐐村碍缂佸鏁婚、妤€顭ㄩ崨顔煎幑? '});
    }
    return sendCode({ email, type: CODE_TYPES.REGISTER, res });
}

exports.getresetcode = async (req, res) => {
    const { account, email } = req.body;
    if (!account || !email) {
        return res.status(400).send({ code: 400, message: '闂佽崵濮甸崝褏绮婚幋锝冧汗闁秆勵殔濡炵晫鈧厜鍋撻柛鏇ㄥ亗缁紕绱撴担鍝勑㈢憸鏉款槺缁厽寰勯幇顓炴畱闂佺懓鐡ㄧ敮鐔虹矆鐎ｎ剛纾? '});
    }
    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '闂傚倷绶￠崣搴ㄥ窗濮橀鏁婇柛顐犲劚閸愨偓闂佺粯鎸稿ù椋庢兜閳ь剚绻涢幋鐐村碍缂佸鏁婚、妤€顭ㄩ崨顔煎幑? '});
    }

    try {
        const [results] = await pool.query('SELECT user_id FROM users WHERE account = ? AND email = ?', [account, email]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂佽崵濮甸崝褏绮婚幋锝冧汗闁秆勵殔缁狅綁鏌″搴″箹濞寸姴绻掔槐鎺楁偐閹绘帞绉紓浣诡殔椤﹂亶鍩€椤掍胶鈯曢柨姘節閳? '});
        }
        return sendCode({ email, type: CODE_TYPES.RESET_PASSWORD, account, res });
    } catch (err) {
        console.error('Get reset code error:', err);
        return res.status(500).send({ code: 500, message: '濠德板€楁慨鎾儗娓氣偓閹焦寰勯幇顓炲壓婵炶揪绲块…鍫㈠緤濞差亝鈷戞い鎰剁磿椤︼箓鏌曢崶銊ョ仼闁? '});
    }
}
exports.register = async (req, res) => {
    const { account, email, password, code, salt } = req.body;
    if (!account || !email || !password || !code || !salt) {
        return res.status(400).send({ code: 400, message: '闂備礁鎲￠悷銉╁磹瑜版帒姹查柣鏂挎憸閳绘梻鈧箍鍎遍幊鎰板汲濮樿埖鐓? '});
    }

    const registerCodeKey = getCodeKey(CODE_TYPES.REGISTER, email);
    const entry = codes.get(registerCodeKey);
    if (!entry) {
        return res.status(400).send({ code: 400, message: '闂佽崵濮村ú銈夊床閺屻儱鍌ㄦ繛鎴欏灪閸ゆ梻鈧懓瀚妯煎緤閸啣鏃堟偐閼碱剛鍔梺浼欑畱椤︾敻骞? '});
    }

    if (Date.now() > entry.expires) {
        codes.delete(registerCodeKey);
        return res.status(400).send({ code: 400, message: '濠德板€楁慨鎾儗娓氣偓閹焦寰勯幇顓炲壓婵炶揪绲块…鍫ュ吹閹烘绾ч柍杞扮劍婢跺嫭绻濋埀? '});
    }

    if (entry.attempts >= entry.maxAttempts) {
        codes.delete(registerCodeKey);
        return res.status(400).send({ code: 400, message: '濠德板€楁慨鎾儗娓氣偓閹焦寰勯幇顓炲壓婵炶揪绲介幗婊冃掗敃鍌涘仯闁搞儯鍔嶇粈鍐┿亜閹邦兙鍋㈢€殿噮鍋婇獮蹇撶暆閳ь剛绮婚弽褜鐔嗛柤鍝ユ暩閸熻尙绱掓潏銊х畼闁归濞€閹粓鎸婃径瀣典户闂備礁鎼崐瑙勫垔娴犲宓侀煫鍥ㄧ☉閻? '});
    }

    if (entry.code !== String(code).trim()) {
        entry.attempts += 1;
        codes.set(registerCodeKey, entry);
        return res.status(400).send({ code: 400, message: '濠德板€楁慨鎾儗娓氣偓閹焦寰勯幇顓炲壓婵炴挻鍩冮崑鎾绘煛娴ｉ潻鍔熼柟? '});
    }

    codes.delete(registerCodeKey);

    const checkSql = 'SELECT * FROM users WHERE email = ?';
    try {
        const [results] = await pool.query(checkSql, [email]);

        if (results.length > 0) {
            return res.status(400).send({ code: 400, message: '闂佽崵濮村ú銏ゅ磿閻㈢纾婚柡宥庡亞娑撳秹鏌涘Δ鍐ㄤ粶闁搞倖甯楃换娑欏緞閸繂顬堥梺? '});
        }

        const user_id = crypto.randomUUID();
        const sql = 'INSERT INTO users (account, user_id, email, password, username, salt,avatar) VALUES (?, ?, ?, ?, ?, ?,?)';
        const defaultAvatar = 'defaultavatar.png';
        const defaultName = `闂備焦妞垮鍧楀礉瀹ュ鏄?{account}`;

        await pool.query(sql, [account, user_id, email, password, defaultName, salt, defaultAvatar]);
        return res.send({ code: 200, message: '婵犵數鍋涢ˇ顓㈠礉瀹€鍕埞濞寸姴顑呯粻锝夋煙闁箑澧い? '});
    } catch (err) {
        console.error('Registration error:', err);
        return res.status(500).send({ code: 500, message: '婵犵數鍋涢ˇ顓㈠礉瀹€鍕埞闁兼亽鍎辩欢鐐哄级閸偄浜悮? '});
    }
}

exports.resetpassword = async (req, res) => {
    const { account, email, code, password, salt } = req.body;
    if (!account || !email || !code || !password || !salt) {
        return res.status(400).send({ code: 400, message: '闂備礁鎲￠悷銉╁磹瑜版帒姹查柣鏂挎憸閳绘梻鈧箍鍎遍幊鎰板汲濮樿埖鐓? '});
    }

    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '闂傚倷绶￠崣搴ㄥ窗濮橀鏁婇柛顐犲劚閸愨偓闂佺粯鎸稿ù椋庢兜閳ь剚绻涢幋鐐村碍缂佸鏁婚、妤€顭ㄩ崨顔煎幑? '});
    }

    const resetCodeKey = getCodeKey(CODE_TYPES.RESET_PASSWORD, email);
    const entry = codes.get(resetCodeKey);
    if (!entry) {
        return res.status(400).send({ code: 400, message: '闂佽崵濮村ú銈夊床閺屻儱鍌ㄦ繛鎴欏灪閸ゆ梻鈧懓瀚妯煎緤閸啣鏃堟偐閼碱剛鍔梺浼欑畱椤︾敻骞? '});
    }

    if (entry.account && entry.account !== account) {
        return res.status(400).send({ code: 400, message: '闂佽崵濮甸崝褏绮婚幋锝冧汗闁圭娴烽埢鏃堝箹濞ｎ剙濡跨€规洩缍侀幃褰掑炊閿曚礁鍘￠梺缁樼墬缁秶绮欐径濠庡悑闁告侗鍘鹃崺宥夋⒒? '});
    }

    if (Date.now() > entry.expires) {
        codes.delete(resetCodeKey);
        return res.status(400).send({ code: 400, message: '濠德板€楁慨鎾儗娓氣偓閹焦寰勯幇顓炲壓婵炶揪绲块…鍫ュ吹閹烘绾ч柍杞扮劍婢跺嫭绻濋埀? '});
    }

    if (entry.attempts >= entry.maxAttempts) {
        codes.delete(resetCodeKey);
        return res.status(400).send({ code: 400, message: '濠德板€楁慨鎾儗娓氣偓閹焦寰勯幇顓炲壓婵炶揪绲介幗婊冃掗敃鍌涘仯闁搞儯鍔嶇粈鍐┿亜閹邦兙鍋㈢€殿噮鍋婇獮蹇撶暆閳ь剛绮婚弽褜鐔嗛柤鍝ユ暩閸熻尙绱掓潏銊х畼闁归濞€閹粓鎸婃径瀣典户闂備礁鎼崐瑙勫垔娴犲宓侀煫鍥ㄧ☉閻? '});
    }

    if (entry.code !== String(code).trim()) {
        entry.attempts += 1;
        codes.set(resetCodeKey, entry);
        return res.status(400).send({ code: 400, message: '濠德板€楁慨鎾儗娓氣偓閹焦寰勯幇顓炲壓婵炴挻鍩冮崑鎾绘煛娴ｉ潻鍔熼柟? '});
    }

    try {
        const [results] = await pool.query('SELECT user_id FROM users WHERE account = ? AND email = ?', [account, email]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂佽崵濮甸崝褏绮婚幋锝冧汗闁秆勵殔缁狅綁鏌″搴″箹濞寸姴绻掔槐鎺楁偐閹绘帞绉紓浣诡殔椤﹂亶鍩€椤掍胶鈯曢柨姘節閳? '});
        }

        await pool.query('UPDATE users SET password = ?, salt = ?, updated_at = NOW() WHERE account = ? AND email = ?', [
            password,
            salt,
            account,
            email,
        ]);

        codes.delete(resetCodeKey);
        return res.send({ code: 200, message: '闂佽閰ｅ褍螞濞戙垺鍋夋繝濠傜墛閻撳倻鈧箍鍎卞ú銊╁几閸岀偞鐓欓悗娑櫭慨鍥р攽? '});
    } catch (err) {
        console.error('Reset password error:', err);
        return res.status(500).send({ code: 500, message: '闂佽閰ｅ褍螞濞戙垺鍋夋繝濠傜墛閻撳倻鈧箍鍎卞ú銊╁几閸屾凹鐔嗛柟顖涘缁ㄥ潡鎮? '});
    }
}
exports.getsalt = async (req, res) => {
    const { account } = req.body;

    const sql = 'SELECT salt FROM users WHERE account = ?';
    try {
        const [results] = await pool.query(sql, [account]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂佽崵濮甸崝褏绮婚幋锝冧汗闁圭娴烽埢鏃傗偓骞垮劚閹虫劙骞楅悩缁樼厱? '});
        }
        const salt = results[0].salt;
        return res.send({ code: 200, message: '闂備礁鍚嬮崕鎶藉床閼艰翰浜归柛銉墮缁狅綁鏌熼柇锕€澧い?', data: { salt } });
    } catch (err) {
        console.error('Get salt error:', err);
        return res.status(500).send({ code: 500, message: '闂備礁鍚嬮崕鎶藉床閼艰翰浜归柛銉ｅ妼缁剁偤寮堕崼顐函鐞? '});
    }
}

exports.login = async (req, res) => {
    const { account, password } = req.body;
    console.log(account, password)
    // 闂備礁鎲＄敮鍥磹閺嶎厼钃熼柛銉墮閸欏﹥銇勯弽銊ь暡闁稿骸锕弻锟犲醇濠垫劖笑闂佷紮缍嗛崜鐔奉嚕椤愩倐鍋撻棃娑欏暈闁伙綁浜堕弻娑樷枎韫囨挴鍋撹ぐ鎺戞辈?
    if (!account || !password) {
        return res.status(400).send({ code: 400, message: '闂佽崵濮村ú銈夊床閺屻儲鏅查柣鎰惈缁€鍐╃箾閸℃ê绗掓い锔规櫊閺屾稑鈻庤箛鎾葱╅梺褰掓敱婢瑰棝鍩€椤掑嫭娑ф俊顐ｇ洴閹? '});
    }

    // 婵犵妲呴崑鈧柛瀣崌閺岋紕浠︾拠鎻掑Г婵犮垼娉涚€氭澘鐣烽敐澶嬬叆閻庯綆鍊ｉ敃鍌涚厱婵ê澧介悾閬嶆煟鎺抽崝鎴濈暦?
    const checkSql = 'SELECT * FROM users WHERE account = ?';
    try {
        const [results] = await pool.query(checkSql, [account]);

        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂佽崵濮甸崝褏绮婚幋锝冧汗闁圭娴烽埢鏃傗偓骞垮劚閹虫劙骞楅悩缁樼厱? '});
        }

        const user = results[0];
        
        user.avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${user.avatar}` 
        // 闂備礁婀遍…鍫ニ囬幎鏂ょ稏婵°倕鎳忛崵宀勬煠绾板崬澧柡鍛倐閺岀喓鈧稒锚婵洤鈹戦瑙勬珚妤犵偐鍋撴繛杈剧悼閺咁偊鎮㈤崨瀛樼厽?
        // role 濠?0 闂?userRouter()闂備焦瀵х粙鎴︽嚐椤栫偛鐭楅柣鎰靛墰椤╃兘鏌″搴″⒒婵炵》绻濋弻銈夋偡閺夎法楠囧┑鐐茬墕缁绘ê顕ｉ鈧鐢告偨閻㈠灚顫旈梺鍝勵槴閺呮粓寮婚妸銉冩椽寮介鐐缎曢柣蹇曞仜婢ц姤绔熸径鎰厽闁靛鍎遍顒勬煟椤撱垻鐣洪柟?
        const routes = user.role === 0 || user.role === '0' ? userRouter() : doctorRouter();

        // 濠德板€楁慨鎾儗娓氣偓閹焦寰勭仦绋夸壕闂傚牊绋掗ˉ鐘绘煟?
        const isPasswordValid = password === user.password;
        if (!isPasswordValid) {
            return res.status(400).send({ code: 400, message: '闂佽閰ｅ褍螞濞戙垺鍋夋繝濠傜墛閻撱儲绻涢崱妯轰刊闁? '});
        }

        const token = sign({ user_id: user.user_id, account: user.account, email: user.email });
        return res.send({
            code: 200,
            message: '闂備浇鐨崱鈺佹缂傚倸绉寸粔褰掔嵁鐎ｎ喖绠涙い鎺嗗亾妞?',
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
                role: String(user.role), // 闁诲孩顔栭崰鏍箹椤愶箑鏄ユ俊銈勭劍婵粍銇勯幋锝呭姷缂佲偓鐎ｎ喗鍊垫繛鎴炵懐濞堟ɑ銇勯幋婊呭妽缂?
                routes
            }
        });
    } catch (err) {
        console.error('Login error:', err);
        return res.status(500).send({ code: 500, message: '闂備浇鐨崱鈺佹缂傚倸绉寸粔闈涱嚗閸曨剚缍囨い鎰╁剾? '});
    }
}


exports.getuserinfo = async (req, res) => {
    const { user_id } = req.auth;
    console.log(user_id)
    // 闂備礁鎼粔鐑斤綖婢跺﹦鏆ゅ〒姘ｅ亾闁圭偨鍨归悾锟犲级鐠恒劍鍋ч梻浣圭湽閸斿瞼鈧凹鍓熷顐︻敊閻ｅ备鏋栭梺閫炲懏鍎漝 闂備礁鎲￠…鍥╁垝椤栫偛姹查柣鏃傚帶缁犲弶銇勯弮鍥т汗婵ǜ鍔戦弻鐔兼偪椤栨稓銆婂┑鐐存綑椤︿即骞嗛弮鍫濈睄闁稿本绋撻弳鐘绘⒑鏉炴媽鍏屽褎顨呴悾?
    try {
        const sql = 'SELECT account,username,email,avatar,user_id,birthday,real_name,mobile,gender,motto,role FROM users WHERE user_id = ?';
        const [results] = await pool.query(sql, [user_id]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '闂備焦妞垮鍧楀礉瀹ュ鏄ユ繛鎴炵懅閳绘梻鈧箍鍎遍幊鎰板箺閻樼粯鐓? '});
        }
        const userinfo = results[0];

        // --- 缂傚倸鍊烽懗鍫曞窗閺囥埄鏁囬柟闂寸閺嬩線鏌ｅΔ鈧悧鍡欑矈?---
        // 1. 闂備胶顭堢换妤€鈻嶉弴銏犳瀬闁绘劕鎼弸?(闁荤喐绮庢晶妤呭箰閸涘﹥娅犻柣妯肩帛閸嬨劑鏌曟繝蹇曠暠闁绘挻娲熼弻娑滅疀濮橆厾褰ч梺杞拌兌閸嬬偟绮嬪澶婂耿婵°倕锕ラ埢濂告煟韫囨挾绠查柛銊ュ暱鏁?
        const [followResult] = await pool.query('SELECT COUNT(*) as count FROM user_follow WHERE follower_id = ?', [user_id]);
        userinfo.follow_count = followResult[0].count;

        // 2. 缂傚倷绶￠崰鏍囬鍓х當闁挎繂顦弸?(濠电姰鍨奸崺鏍嚌妤ｅ啯鍎嶆い鏍ㄧ〒椤╂煡鏌涘┑鍡楊仼鐟滄壆濮电换娑欏緞閸繂顬嗙紓渚囩厐閵堝啩姹楅梺瑙勫劤閸熷潡路閸涘瓨鐓熸い顐墮婵′粙鏌?
        const [fansResult] = await pool.query('SELECT COUNT(*) as count FROM user_follow WHERE followed_id = ?', [user_id]);
        userinfo.fans_count = fansResult[0].count;

        // 3. 闂備礁鎽滄慨鐢靛垝瀹ュ鏁冨ù鐘差儏閺?(闁荤喐绮庢晶妤呭箰閸涘﹥娅犻柣妯肩帛閸嬨劑鏌曟繝蹇曠暠闁绘挻娲熼弻锝夊箛椤曞懏鏁紓浣稿€归崝鏍矉瀹ュ骞㈡俊銈咃攻閳诲ジ鏌ｈ箛鎾剁闁搞劌鐖煎鎼佸礃椤忓棗宕?
        const [likeResult] = await pool.query('SELECT COUNT(*) as count FROM article_like WHERE user_id = ?', [user_id]);
        userinfo.like_count = likeResult[0].count;

        userinfo.role = String(userinfo.role); // 闁诲孩顔栭崰鏍箹椤愶箑鏄ユ俊銈勭劍婵粍銇勯幋锝呭姷缂佲偓鐎ｎ喗鍊垫繛鎴炵懐濞堟ɑ銇勯幋婊呭妽缂?
        userinfo.avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${userinfo.avatar}` 
        
        // 闂備礁鎲￠弻锝夊礉瀹ュ鐒垫い鎴ｆ硶閸斿秹鏌涜閿曨亜鐣峰┑瀣亹闁惧繐婀遍崬鎾⒑濮瑰洤鐏╃憸鏉款槹缁岃鲸绻濋崶褏鐣冲銈嗙墦閸婃绮堟径宀€妫い鎾楀啯鐏嗙紓浣虹帛瀹€绋跨暦濮樿埖鐓ラ悗锝庡亞閸樻劖淇婇悙顏勨偓妤呭极鐠囧樊鐒藉ù鍏兼綑鐟欙箓骞栫划鍏夊亾閹颁焦鐎紓鍌欑劍濡繘宕归悽绋跨婵せ鍋撴鐐茬箻瀹曞綊顢欓懖鈺佸笓闂佽崵濮崇拃锕傚垂閹惰棄鏋?
        userinfo.routes = userinfo.role === '0' ? userRouter() : doctorRouter();
        
        return res.send({ code: 200, message: '闂備礁鍚嬮崕鎶藉床閼艰翰浜归柛銉墮缁狅綁鏌熼柇锕€澧い?', data: userinfo });
    } catch (err) {
        console.log(err)
        return res.status(500).send({ code: 500, message: '闂備礁鍚嬮崕鎶藉床閼艰翰浜归柛銉墯閸嬨劑鏌曟繝蹇曠暠闁绘挻娲栬彁闁搞儻绲芥晶鎻捗归悡搴㈠櫤鐎垫澘瀚蹇涱敃閵? '});
    }
}

exports.upavatar = async (req, res) => {
    const { user_id } = req.auth;
    console.log(req.file);
    // 婵犵妲呴崑鈧柛瀣崌閺岋紕浠︾拠鎻掑濠碘€冲级閹倸鐣烽妷鈺傛櫆闁兼亽鍎抽悾鎶芥⒑閸濆嫬鈧煤閿濆應鏋庨柕蹇ョ磿閳绘柨鈹戦悩杈厡闁?
    if (!req.file) {
        return res.cc(400, "濞屸剝婀佹稉濠佺炊閺傚洣娆?");
    }
    // 闂佽绻愮换鎰涘▎鎾冲嚑闁告劏鏅濋々鐑芥煕椤愶絾绀€婵炲懌鍨介弻锟犲磼濞戞瑧鍑￠梺鍦劜缁绘繂鐣烽妷銉悑闁告侗鍙庡杈ㄧ箾閹寸偞灏柨鏇樺€濋獮鍐ㄎ旈崘顏嗭紳闂?
    if (req.file) {
        const ext = path.extname(req.file.originalname);
        const newPath = req.file.path + ext;
        fs.renameSync(req.file.path, newPath);
        const filename = path.basename(newPath);
        console.log("闁插秴鎳￠崥宥呮倵閻ㄥ嫭鏋冩禒璺烘倳:", filename);

        try {
            const sql = "UPDATE users SET avatar = ? WHERE user_id = ?";
            await pool.query(sql, [filename, user_id]);
            const avatar = `${process.env.DB_HOST}:${process.env.PORT}/uploads/${filename}`;
            return res.send({ code: 200, message: '闂備礁鎼ú銈夋偤閵娾晛钃熷┑鐘叉搐缁狅綁鏌熼柇锕€澧い?', data: { avatar } });
        } catch (err) {
            console.log(err)
        }
    }
}




exports.addfamilyfiles = async(req,res) =>{
    //1.濠电偛顕慨瀵哥玻閹舶en闂備礁鍚嬮崕鎶藉床閼艰翰浜归柛锝呭灱
    const { user_id } =req.auth;
    const { familyUserInfo } = req.body;
    // console.log(decryptedData(familyUserInfo)) // 闂佽崵鍠愰悷杈╁緤娴犲鍎婇柟杈剧畱鐟欙箓骞栨潏鍓хɑ闁伙絽宕彁闁搞儻绲芥晶鎻捗?
    const { real_name,birthday,gender,id_card } = decryptedData(familyUserInfo);

    const id_card_encryp = encryptedData(id_card);
    if(!real_name | !birthday | !gender | !id_card) {
        return res.send({code:401,message:'闂佽崵濮村ú銈夊床閺屻儲鏅查柣鎰惈缁€鍐╃箾閸℃绠抽柡鍡樺哺閺屸剝鎷呮笟顖涱棑闂傚倸艌閺呮粎绮嬮幒妤€绠ｉ柟鍝勭Ф缁犳岸姊?'});
    }
    try {
        // 2.闂備線娼荤拹鐔煎礉瀹ュ牄浜归柛鎰靛枛缁€鍌炴煏婢跺牆鈧顢樺ú顏呯厱闁规儳纾暩濡炪倐鏅粻鎾愁嚕婵犳艾唯鐟滃海绮诲▎鎾寸厸濞达絽鎼。鑲┾偓瑙勬尫閻掞箓骞嗛弮鍫濈闁告劖褰冨▓銉х磽閸屾瑧顦︾紒缁樺灥鍗遍柟闂寸鐟欙箓鏌ㄩ弮鍥撶紒鐘冲浮閺屾稑顫濋浣规嫳闂佺粯顨婃禍鍫曞箚閸愵喖绀嬫い鎰剁到閳ь剚濞婇幃妤€鈽夊▎宥勬勃缂備緡鐓夌换婵嬪极瀹ュ懐鏆嗛柛鎰靛枤閸欐劖绻涚€电孝闁逞屽墰閸犳挸危閸儲鈷戦柟缁樺笧瀛濆銈忕畱瀵墎绮欐繝鍥ㄥ亜闁告挷鑳堕幉褰掓煟?
        // 婵犵數鍋涢ˇ顓㈠礉瀹ュ绀堝ù鐓庣摠閺咁剚鎱ㄥ鍡楀箺婵炲牆鐖奸弻鐔烘嫚閳ヨ櫕鐏堢紓浣靛姀妞村摜绮欐径鎰垫晣闁绘劕鐏氶幉濂告⒑缁嬭儻顫﹂柛鏂块閳绘捇骞嬮敃鈧崣濠冦亜閺嶃劏澹樻い顐秮閹妫冨☉娆樻闂佽鍠楅〃濠囧箚閸愵喖绀嬫い鏇楀亾闁绘挴鏅涢湁闁绘ɑ绁撮崑鎾绘偄閻戞﹩娼旈梻浣瑰缁嬫垿寮甸浣规珷鐎广儱妫涢々鐑芥煏婢舵稑顩柛娆屽亾闂佽崵濮村ú銏ゅ垂閸濆嫷娓婚柛灞剧〒閳绘洟鏌ｉ弮鈧鍨洪敐澶嬬厽妞ゎ偒鍓欐俊鐓庘攽椤旀儳浠ч柍褜鍓熷褍螞濡ゅ懎绠栨俊銈呮噺閸庡秹鏌涢弴銊ヤ簮闁?
        const sql = 'SELECT * FROM familyfiles WHERE (real_name = ? AND user_id = ?) OR id_card = ?';
        const [results] = await pool.query(sql, [real_name, user_id, id_card_encryp]);
        if (results.length > 0) {
            return res.send({ code: 400, message: '闁荤喐绮庢晶妤呭箰閸涘﹥娅犻柣妯碱暯閸嬫挾娑甸崨顔俱€愬┑鐐村灴濞佳囥€呮總鍛婃櫜闁糕檧鏅滈弫鐢告⒑閻熸壆鎽犻柛鏃€娲熼獮澶愬礃瀹割喖鏅犻梺鍦帛鐢偤骞楅悩缁樼厱? ',data:{results}});
        }
        // 3.婵犵數鍋涙径鍥礈濠靛棴鑰垮〒姘ｅ亾鐎规洘鑹鹃埢搴ㄥ箛椤掑倻銈烽梻浣侯焾缁诲牓宕曢弻銉ユ辈闁绘梻鍘х粻鍙夈亜閺冨洤浜规慨?
        const sql2 = 'INSERT INTO familyfiles (user_id,real_name,birthday,gender,id_card, id_card_encryp) VALUES (?, ?, ?, ?, ?, ?)';
        await pool.query(sql2, [user_id,real_name,birthday,gender,id_card_encryp,id_card_encryp]);
        return res.send({ code: 200, message: '婵犵數鍎戠紞鈧い鏇嗗嫭鍙忛柣鎰惈缁狅綁鏌熼柇锕€澧い? '});
    } catch (err) {
        console.log(err)
    }
}



exports.getfamilyfiles = async (req, res) => {
    const { user_id } = req.auth;
    try {
        // 濠电偠鎻紞鈧繛澶嬫礋瀵?DATE_FORMAT 闂佽绻愮换鎰涘▎寰盯鍩￠崨顓炵彉闂佺粯鏌ㄩ幗婊勭珶閹邦喒鍋撳▓鍨灈缂佺粯鍔楅埀顒勬涧瀵墎绮欐径鎰紶闁告洦鍘介幉鑽ょ磽娴ｈ娈ｇ紓鍌涙皑閹蹭即宕卞☉娆愭珫閻庡厜鍋撻柛鏇ㄤ簽缁辨岸姊虹粙璺ㄧ缂佸娼ч—鍐磼閻愯尙顦卞┑鐐叉▕娴滄繈鏁嶉弽顬?
        const sql = 'SELECT id, real_name, DATE_FORMAT(birthday, "%Y-%m-%d") as birthday, gender, id_card FROM familyfiles WHERE user_id = ?';
        const [results] = await pool.query(sql, [user_id]);
        // 闂佸搫顦弲婊堝蓟閵娿儍娲冀椤愮喎浜鹃柣鐔告緲椤ㄦ瑧绱掗…鎺旂？闁硅尙澧楅幏鍛村礈閹绘帗顔忛梻浣告啞濮婄粯鎱ㄩ幘顔藉剨闁硅揪闄勯崕宥夋煕閺囥劌浜為柟鐣屽枑缁绘盯宕煎鍛偡缂備胶绮…鍥箖閺夎法鏆嗛柛鎰暞鐢偤鍩€?
        
        if (results.length === 0) {
            return res.send({ code: 200, message: '闁荤喐绮庢晶妤呭箰閸涘﹥娅犻柣妯肩帛閸嬨劑鏌曟繝蹇曠暠闁绘挻娲熼幃妤冩兜閸涱喚銆愬┑鐐村灴濞佳囥€呮總鍛婃櫜闁糕檧鏅滈弫鍨箾閿濆懏绀岄柛鎾寸箖鐎靛ジ宕ㄩ閿灃闂佹儳绻愰崢婊堝极? ',data:{results}});
        }
        return res.send({ code: 200, message: '闂備礁鍚嬮崕鎶藉床閼艰翰浜归柛銉墮缁狅綁鏌熼柇锕€澧い?', data: {results} });
    } catch (err) {
        console.log(err)
    }
}



exports.delfamilyfiles = async (req,res) =>{
    // 1.闂備胶顭堢换鎰版偋閸涱垰鍨濋柣鏍ㄤ粶ken闂備胶鎳撻崲鏌ユ倶濠靛鏄ョ€光偓閸曨剙浠洪梺闈涱煭缁犳垿鎮￠弴銏＄厽闁靛鍎遍悞绲?
    const { user_id } = req.auth;
    // 2.闂備礁鍚嬮崕鎶藉床閼艰翰浜归柛銉㈡櫆閸熷搫霉閿濆浂鐒鹃柣蹇婃櫊濮婂宕熼埡浣插亾濡も偓閳绘捇骞嬮悩顐壕闁汇垹鐏氶崵鈧紓浣靛妽閻擄繝骞嗛崘顔肩妞ゆ劦鍋勯弲娆撴煙閸忓吋鍎楅柛妯圭矙婵℃挳宕掑鍏肩闂佸壊鍋嗛崰搴ㄦ倶閸ヮ剚鐓?
    const { deleteid } = req.body;
    console.log(deleteid)
    // 3.闂佽绻愮换鎰涘☉銏犳瀬闁靛牆顦粻锝夋煟閵堝骸鐏辨繛璇х秮閺屾盯骞掗弬搴撴瀰濠电偛鎳庨柊锝夊箚閸愵喖绀嬫い鎴︽暜閸嬫捇宕掑鍏肩闂佺鍕㈤梻浣告啞濮婄粯鎱ㄩ幘顔藉剨?
    const id = decryptedData(deleteid);
    console.log(id)
    try{
        // 闂備胶顭堢换鎰版偋婵犲洦鍋傞柨鐔哄У閸庢垿鎮楅敐搴″闁哄棗绻橀弻鐔衡偓闈涙啞閻掓寧銇勯埡瀣暤鐎规洘宀搁幃鈺冪磼濡厧缍夐梻浣圭湽閸斿矂宕洪崲楣冩⒑閸濆嫬顏撮柛銊ゅ嵆楠炲棙鎷呯悰鈥充壕婵炴垶顏鍕惰€?
        const sql = 'SELECT id,real_name FROM familyfiles WHERE user_id = ? and id = ?';
        const [results] = await pool.query(sql, [user_id,id]);
        if(results.length === 0){
            return res.send({code:200,message:'闂備礁鎲＄敮鐐寸箾閳ь剚绻涢崨顓㈠弰闁诡垰鍟村畷鐔碱敇閻斿憡顓归梻浣告贡椤ユ劕銆掗崷顓犵當濠㈣泛澶囬崑鎾斥槈濞咁収浜滈敃?'})
        }
        // 闂佽瀛╃粙鎺楁晪濠电姭鍋撴い蹇撶墕缁€鍡樼箾閸℃绠伴柣蹇婃櫊濮?
        const sql2 = 'DELETE FROM familyfiles WHERE user_id = ? and id = ?;' 
        await pool.query(sql2, [user_id,id]);
        return res.send({code:200,message:'闂備礁鎲＄敮鐐寸箾閳ь剚绻涢崨顓㈠弰妤犵偛顑夐獮鍥敆閳ь剟锝?'})
    }catch(err){
        console.log(err)
    }
}

exports.upfamilyfiles = async (req,res) =>{
    // 1.闂備胶顭堢换鎰版偋閸涱垰鍨濋柣鏍ㄤ粶ken闂備胶鎳撻崲鏌ユ倶濠靛鏄ョ€光偓閸曨剙浠洪梺闈涱煭缁犳垿鎮￠弴銏＄厽闁靛鍎遍悞绲?
    const {user_id}=req.auth;
    // 2.闂備礁鍚嬮崕鎶藉床閼艰翰浜归柛銉㈡櫆閸熷搫霉閿濆牜娼愮紒缁㈠灦閺岋繝鍩€椤掑嫬鎹舵い鎾跺枔閺嗙姵绻涢敐鍛闁告挻绻冪€?
    const {updateinfo} = req.body;
    // 3.闂佽崵鍠愰悷杈╁緤娴犲鍎婇柟杈鹃檮閸ゆ梻鈧懓瀚妯煎緤閸ф鍋￠柡鍥ㄧ椤︾兘鏌熸笟鍨鐎殿喓鍔戝畷鐑筋敇閻旂儤娈搁梻?
    const { id,real_name,gender,birthday} = decryptedData(updateinfo);
    console.log(decryptedData(updateinfo))
    try {
        if(!user_id || !id || !real_name || !gender || !birthday){
            return res.send({code:400,message:'闂佽崵濮村ú銈夊床閺屻儲鏅查柣鎰惈缁€鍐╃箾閸℃绠抽柡鍡樺哺閺屸剝鎷呴搹鍦槇婵烇絽娲ら敃顏堢嵁?'})
        }
        // 闂備礁鎲＄敮鍥磹閺嶎厼钃熼柛銉墯閸嬨劑鏌曟繝蹇曠暠闁绘挻娲熼幃鐑藉即濮橆収妯傞梺閫涚┒閸旀垵顕ｉ妸鈺佹嵍妞ゆ挾鍠撻弳鐘绘煟鎼达綆鏀版繛澶嬬☉閳藉妫冨☉杈ㄧ闂佹寧绻傚Λ顓㈠绩閹惰姤鐓欓悗娑櫭慨鍥煙閸欏鈻曠€殿喕鍗抽、娑橆潩椤撶偛澧鹃梺璇插缁嬫帡鏁嬪┑鐘亾?
        const sql = 'SELECT id,real_name FROM familyfiles WHERE user_id = ? and id = ?';
        const [results] = await pool.query(sql, [user_id,id]);
        if(results.length === 0){
            return res.send({code:200,message:'濠电儑绲藉ù鍌炲窗濡ゅ懎鏋佸┑鍌氭啞閸庡秹鏌涢弴銊ュ箺闁哄棗绻橀弻鐔哄鐎ｎ偉鍚傜紓浣诡殔椤﹂亶鍩€椤掍胶鈯曢柨姘節閳?'})
        }
        // 闂佽瀛╃粙鎺楁晪濠电姭鍋撴い蹇撶墕缁€鍡樼箾閸℃顒㈤柛娆忕箻閺岋繝鍩€?
        const sql2 = 'UPDATE familyfiles SET real_name = ?, gender = ?, birthday = ? WHERE user_id = ? and id = ?;'
        await pool.query(sql2, [real_name, gender, birthday, user_id, id]);
        return res.send({code:200,message:'濠电儑绲藉ù鍌炲窗濡ゅ懎鏋佸┑鍌滎焾缁狅綁鏌熼柇锕€澧い?'})
    }catch{

    }
}

exports.updateuserinfo = async (req, res) => {
    const { user_id } = req.auth;
    const { username } = req.body;
    
    if (!username) {
        return res.send({ code: 400, message: '闂備焦妞垮鍧楀礉瀹ュ鏄ユ繛鎴欏灩鐟欙妇鈧箍鍎辩€氼噣鎮峰┑瀣厾闁惧浚鍋勯悘濠囨偣閹邦喖鏋旂紒? '});
    }

    try {
        const sql = 'UPDATE users SET username = ? WHERE user_id = ?';
        await pool.query(sql, [username, user_id]);
        return res.send({ code: 200, message: '闂備礁鎼ú銈夋偤閵娾晛钃熷┑鐘叉搐缁狅綁鏌熼柇锕€澧い? '});
    } catch (err) {
        console.error('Update user info error:', err);
        return res.status(500).send({ code: 500, message: '闂備礁鎼ú銈夋偤閵娾晛钃熷┑鐘插暙缁剁偤寮堕崼顐函鐞? '});
    }
}


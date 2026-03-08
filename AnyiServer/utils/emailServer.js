const nodemailer = require("nodemailer");

// Create a test account or replace with real credentials.
const transporter = nodemailer.createTransport({
    host: "smtp.qq.com",
    port: 587,
    secure: false, // true for 465, false for other ports
    auth: {
        user: "1507902948@qq.com",
        pass: "rpttuqvvtkkjidbb",
    },
});

// 将 sendMail 封装成 Promise，方便在 router 中使用 await
exports.sendMail = (mailOptions) => {
    return new Promise((resolve, reject) => {
        transporter.sendMail(mailOptions, (error, info) => {
            if (error) return reject(error);
            resolve(info);
        });
    });
};

// emailServer.js - 发送注册/验证码邮件
// 参数: email, code, res
exports.emailSignUp = async (email, code, res) => {
    const mailOptions = {
        from: '1507902948@qq.com',
        to: email,
        subject: "欢迎使用健康问诊 - 验证码",
        text: `你的验证码是 ${code}，有效期 5 分钟。`,
        html: `<div style="font-family: Arial,Helvetica,sans-serif;">
                 <p>您好，</p>
                 <p>您正在进行注册/验证，您的验证码是：</p>
                 <p style="font-size:20px; font-weight:700;">${code}</p>
                 <p>该验证码5分钟内有效，请尽快完成验证。</p>
                 <hr/>
                 <p>如果不是您本人操作，请忽略本邮件。</p>
               </div>`,
    }

    try {
        await exports.sendMail(mailOptions);
        return res.send({ code: 200, message: "发送成功" });
    } catch (error) {
        return res.status(500).send({ code: 500, message: "邮件发送失败", error: error.message });
    }
}
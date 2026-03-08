
const { AlipaySdk } = require("alipay-sdk");
  
async function createAlipayUrl(orderInfo) {
   const alipaySdk = new AlipaySdk({
    appId: "9021000156676079",
    privateKey:
      "MIIEvwIBADANBgkqhkiG9w0BAQEFAASCBKkwggSlAgEAAoIBAQCc5Q3M1igNvw9gpwwNd5OSyzWhCYqRUsxjENiBSJGm+eKw/DKFV/AcuxMN0WL8R5yuATZNYeWAQ8ZaSLzcDNW/dUq6FpSaF+NeSXacFvhGJypEEsRIGAJa6b+/x3MBAidaIxy++iahmInPI2OuL+fDZ5QGkyPMUO3cmxvrBt+b9PGgs8cQXAB8H7Z8+AVuYtXhVhNrnOTuuzGbUKCrzEq/Tah+SD2/tNAgAAESEjxquGr97WPa/cIGsFBOdtKpYEMsZrmeWirbmBkvry3ngs2QuhP7BFaVNOlJjYRgpxaI/by6uQ7CuxGe+iRIV1aHs1bhuyk961iT3FxTLfNt00evAgMBAAECggEBAJff4ov2gq9L08br7W7b4a6npzJL2ibyz4bWN75uURAhtJ8+gmkxxu0I6ljl57vuVmzaH4aozVBsSwX6g1c/1WmQUNXyJcdEeIQ8+OQAGDVQlElxIS/ojd8ThtpOZ7UCMLXAZ4M3A05KKpyo1UU4elFdYp06sdyGOrriKxRHgw2jeccbiKoYkxp5yDAkbkMO1m/UPnWy3feRsZs6HeDo4UjeYQSwMXXo803i0LEzLtinzD2NPY9K3fSRb8UBjVgnhK83ajBPsljDKxq+k+uONRq4PPoxB4UoXsBxeDVAf21D4IvXzFR1qlyfKcSz/sgeopETSek2hrmNBnf1G+SQ0oECgYEA1RM5zZgSGCisMiAraZZag0+x8ubxdDJU0OEj4QGuXmEiz9MTn9bXnzfzrRfzkK3Ejy2HuU3LZkIoTkCaKMWISqQkwftA64VGS3a3rQrNJs/DsNC5g7qhiqaw7DtiLKQ/pXuwL5u4GdPSLUfumai+5sQk50Lxo9sfyvo1ZDbAS8MCgYEAvIB6O9HmXBQgJye9klKWpmEsn8zZEq/wtBfPrIJAx48LXQO4HF4i8tT6D9hFqvroebfjheSE4jG2irZOe228F26DE03lx0bdw8m28Z3ACy5IGHQpoV9BzvGQwpopQs74h+nGd0hRrWfRGWYsKWuWc+0TNgzLJ6WcOHxvV+iTkaUCgYEAojneE4tJk308BXn6s4xW440E1gRBJ4++hb40W/a0tITORV7WnSasyjuGWm5W8ftrIPuwT0RMrVGHcHS9Kneimfm5RruuJOM2rvP3Sldj9L3Qp0lzRTkODwt0vpdD2us+zhaLAORVWcytQ+51WiZhGj+SPUT5xyBpZ1fy2Jba95MCgYEAnp+KvL4EGGYDLI/fkbsX9Mh/EbYC0Rvm9NW4t5UgSA3SZSJVEuIQjMG18BFxhtD/QjYBK1HClMl6r717y5frGNixSlRZ0NiMk04yOZ4i1gXLO3C8+4O6UBetVmT95a9fKpgJn6TmvoJHThVRgkV75O+SJACeEC3niQ0FcTdQvtUCgYAURr+Rno2u1rObJgXsjbXtafgloDvdjxnpfzLyOdvprPpIcy6d2Iv83kR2A5GjU0YnpE521kJwt1Q2CilCQG5wZ6SNUVvlfD0If/ct1FrH3/jVGYbmi73SL/BQ0bemU2x5wHDUbS50mpoRKAcfJcDaHjEBlnSTRgeTGlmZMBx/fw==",
    alipayPublicKey:
      "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA3qxNo7d7BWZCWL2bU+6SjdQcaxdkhoFzy02LfKSwxotEK8n+sFshaBgI+sU4BV1LUkHOn7jW3+nMTX4BYbDs7PfpSS3klx+NC9a8GdT00pWm4S8plu8Xb0B50DG4sM83B3jrp8xv1DXQ/fSRQ7N2frOtbA+WupFfsjFNIEDvFxuv5M9XF5wWeCHESjmGZBXNCwI2bbQY5kzIODS8erk6bYGqhXIWjRN/4VO78yOhG8WaHNb1b4u3zipncK0574qNK1OiK590kH57jWcPLZh/ZrsbHyPHHNFJslP+McP3HUV3l72I5/SsNjfdwfwGlq7OOQ19RmVN1P7wMHaS3uWduwIDAQAB",
    gateway: "https://openapi-sandbox.dl.alipaydev.com/gateway.do",
    
  });
  const result = await alipaySdk.pageExec("alipay.trade.wap.pay", {
    bizContent: {
      // out_trade_no: orderInfo.outTradeNo,
      // total_amount: "9.00",
      // subject: "大乐透",
      // product_code: "QUICK_WAP_WAY",
      // seller_id: "2088721084913067",

      out_trade_no: orderInfo.outTradeNo,
      total_amount: String(Number(orderInfo.amount).toFixed(2)),
      subject: String(orderInfo.subject),
      product_code: 'QUICK_WAP_WAY',
      seller_id: "2088721084913067",
      
    //   timeout_express: "2025-12-28 22:25:00",
    //   time_expire: "2025-12-28 21:2:00",
    //   extend_params: {
    //   sys_service_provider_id: "2088511833207846",
    //   hb_fq_seller_percent: "100",
    //   hb_fq_num: "3",
    //   industry_reflux_info:
    //     '{\\"scene_code\\":\\"metro_tradeorder\\",\\"channel\\":\\"xxxx\\",\\"scene_data\\":{\\"asset_name\\":\\"ALIPAY\\"}}',
    //   royalty_freeze: "true",
    //   card_type: "S0JP0000",
    //   },
    //   ext_user_info: {
    //     cert_type: "IDENTITY_CARD",
    //     cert_no: "362334768769238881",
    //     mobile: "16587658765",
    //     name: "李明",
    //     min_age: "18",
    //     need_check_info: "F", 
    //     identity_hash:
    //       "27bfcd1dee4f22c8fe8a2374af9b660419d1361b1c207e9b41a754a113f38fcc",
    //   },
    },
    notifyUrl: 'http://6fcbe60b.r8.cpolar.top/pay/alipay/notify',
    returnUrl: `http://192.168.142.135:5173/pay/success?orderId=${orderInfo.outTradeNo}&amount=${orderInfo.amount}`,
  });
  console.log(result)
  return result;
}

module.exports = { createAlipayUrl };
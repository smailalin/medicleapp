// 数据库明确完毕，考虑订单id，以后后续不止只有支付，还有别的支付也涉及到订单，那么现在就需要把生成这个订单号的方法生生成一个工具，调用就返回一串当前的订单号
// 订单号，格式: ORD+时间戳+随机数

function OrderGenerator() {
    const timestamp = Date.now();
    const random = Math.floor(Math.random() * 10000);
    return `ORD${timestamp}${random}`;
}
console.log(OrderGenerator())
module.exports = OrderGenerator;
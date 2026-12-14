# AI积分发放接口接入文档

## 上报订单（积分发放）

### 接口信息
| 项目 | 内容 |
| --- | --- |
| 请求方式 | `POST` |
| 接口地址 | `${API接口域名}:8089/aivideo/v1/subscription/report` |
| Content-Type | `application/json` |

#### 请求参数
**Query 参数**

无

**Body 参数（raw JSON）**

| 参数名 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| `guid` | String | ✅ | 用户唯一标识 | `"D0E9E040-F18C-462B-8B7F-422DF5C1F05F"` |
| `bid` | String | ✅ | 应用包名 | `"com.LockScreenTest.app"` |
| `version` | String | ✅ | 应用版本 | `"1.0.0"` |
| `order_id` | String | ✅ | 苹果订阅订单号（当前交易ID，建议幂等键） | `"ORDER-20260325-000221"` |
| `original_order_id` | String | ✅ | 苹果订阅原始订单号（同一订阅链路追踪） | `"ORIGINAL-20260325-0221"` |
| `product_id` | String | ✅ | 苹果订阅商品标识（IAP Product ID） | `"com.LockScreenTest.app.purchase.week"` |
| `expire_date` | Int | ✅ | 苹果订阅到期时间戳（Unix 秒） | `1777777777` |

说明：`order_id`、`original_order_id`、`product_id`、`expire_date` 均来自苹果订阅订单信息，请使用苹果返回的真实值上报。

#### 请求示例
```json
{
  "guid": "D0E9E040-F18C-462B-8B7F-422DF5C1F05F",
  "bid": "com.LockScreenTest.app",
  "version": "1.0.0",
  "order_id": "ORDER-20260325-000221",
  "original_order_id": "ORIGINAL-20260325-0221",
  "product_id": "com.LockScreenTest.app.purchase.week",
  "expire_date": 1777777777
}
```

#### 响应示例

**成功响应（HTTP 200）**

```json
{
  "code": 0,
  "data": {
    "user": {
      "guid": "D0E9E040-F18C-462B-8B7F-422DF5C1F05F",
      "bid": "com.LockScreenTest.app",
      "version": "1.0.0",
      "coins": 130,
      "created_at": 1775731145,
      "updated_at": 1775731194
    },
    "order_created": true,
    "order_id": "2000001150385009",
    "product_id": "com.LockScreenTest.app.purchase.week",
    "expire_date": 1775731364,
    "coin_delta": 100,
    "validation_passed": true,
    "validation_env": "test",
    "validation_message": "validation placeholder success"
  },
  "msg": ""
}
```

#### 响应参数说明

| 参数名 | 类型 | 说明 |
| --- | --- | --- |
| `code` | Int | 状态码，`0` 表示成功 |
| `msg` | String | 消息描述 |
| `data` | Object | 返回数据对象 |
| `data.user` | Object | 用户积分信息 |
| `data.user.guid` | String | 用户标识 |
| `data.user.bid` | String | 应用包名 |
| `data.user.version` | String | 应用版本 |
| `data.user.coins` | Int | 当前积分余额（发放后） |
| `data.user.created_at` | Int | 创建时间（Unix 时间戳） |
| `data.user.updated_at` | Int | 更新时间（Unix 时间戳） |
| `data.order_created` | Bool | 订单是否首次创建成功 |
| `data.order_id` | String | 订单号 |
| `data.product_id` | String | 商品标识（IAP Product ID） |
| `data.expire_date` | Int | 订阅到期时间戳（Unix 秒） |
| `data.coin_delta` | Int | 本次积分变动值（发放量） |
| `data.validation_passed` | Bool | 苹果订阅校验是否通过 |
| `data.validation_env` | String | 校验环境（如 `test` / `production`） |
| `data.validation_message` | String | 校验附加信息 |

#### 接入建议
- 仅在支付成功并通过本地或服务端校验后上报。
- 防止重复上报：同一 `order_id` 仅上报一次。
- 上报成功后应重新调用“注册/余额查询”或专用余额接口刷新积分显示。

---

**文档版本**: 1.0.0  
**最后更新**: 2026-04-09  
**技术支持**: AI Video 服务

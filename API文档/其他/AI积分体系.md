# AI 积分接口接入文档（分类 / 模板 / 注册与余额 / 订单上报 / 积分消费）

## 文档定位
本文档是**业务接入指南**，用于快速打通 AI 视频积分体系相关接口，不是完整 OpenAPI 参考手册。

---

## 1. 获取 AI 视频分类

### 接口信息
| 项目 | 内容 |
| --- | --- |
| 请求方式 | `GET` |
| 接口地址 | `${API接口域名}:8089/aivideo/v1/resource/categories` |

#### 请求参数
**Query 参数**

| 参数名 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| `bid` | String | ✅ | 应用包名 | `"com.LockScreenTest.app"` |
| `version` | String | ✅ | 应用版本 | `"1.0.0"` |

**Body 参数（raw JSON）**

无

#### 请求示例
```text
GET ${API接口域名}:8089/aivideo/v1/resource/categories?bid=com.LockScreenTest.app&version=1.0.0
```

#### 结果使用建议
- 用于首页/分类页展示。
- 建议本地短期缓存，降低重复请求。

---

## 2. 获取分类下 AI 视频模板

### 接口信息
| 项目 | 内容 |
| --- | --- |
| 请求方式 | `GET` |
| 接口地址 | `${API接口域名}:8089/aivideo/v1/resource/videos` |

#### 请求参数
**Query 参数**

| 参数名 | 类型 | 必填 | 说明 | 示例 |
| --- | --- | --- | --- | --- |
| `bid` | String | ✅ | 应用包名 | `"com.LockScreenTest.app"` |
| `version` | String | ✅ | 应用版本 | `"1.0.0"` |
| `category` | String | ✅ | 分类标识，来自“分类接口”返回值 | `"fun"` |

**Body 参数（raw JSON）**

无

#### 请求示例
```text
GET ${API接口域名}:8089/aivideo/v1/resource/videos?bid=com.LockScreenTest.app&version=1.0.0&category=fun
```

---

## 3. 用户注册 / 查询积分余额

### 接口信息
| 项目 | 内容 |
| --- | --- |
| 请求方式 | `POST` |
| 接口地址 | `${API接口域名}:8089/aivideo/v1/subscription/register` |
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

#### 请求示例
```json
{
  "guid": "D0E9E040-F18C-462B-8B7F-422DF5C1F05F",
  "bid": "com.LockScreenTest.app",
  "version": "1.0.0"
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
      "coins": 30,
      "created_at": 1775715988,
      "updated_at": 1775716378
    },
    "created": false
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
| `data.user.version` | String | 版本号 |
| `data.user.coins` | Int | 当前积分余额 |
| `data.user.created_at` | Int | 创建时间（Unix 时间戳） |
| `data.user.updated_at` | Int | 更新时间（Unix 时间戳） |
| `data.created` | Bool | 是否新创建用户（`true` 新建，`false` 已存在） |

#### 结果使用建议
- 应用启动后可调用一次，用于初始化账户和刷新积分余额。
- 建议把余额同步到本地状态（如 ViewModel / 本地缓存）。

---

## 4. 上报订单（积分发放）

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
      "guid": "326E225C-7D4D-43FC-9669-4EE81DD684CF",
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

## 5. 消费积分

### 接口信息
| 项目 | 内容 |
| --- | --- |
| 请求方式 | `POST` |
| 接口地址 | `${API接口域名}:8089/aivideo/v1/subscription/use-points` |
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
| `points` | Int | ✅ | 本次消费积分（正整数） | `10` |

#### 请求示例
```json
{
  "guid": "D0E9E040-F18C-462B-8B7F-422DF5C1F05F",
  "bid": "com.LockScreenTest.app",
  "version": "1.0.0",
  "points": 10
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
      "coins": 10,
      "created_at": 1775717427,
      "updated_at": 1775719502
    },
    "used_points": 10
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
| `data.user` | Object | 扣减后的用户积分信息 |
| `data.user.guid` | String | 用户标识 |
| `data.user.bid` | String | 应用包名 |
| `data.user.version` | String | 版本号 |
| `data.user.coins` | Int | 扣减后的剩余积分 |
| `data.user.created_at` | Int | 创建时间（Unix 时间戳） |
| `data.user.updated_at` | Int | 更新时间（Unix 时间戳） |
| `data.used_points` | Int | 本次实际扣减积分 |

#### 接入建议
- 发起 AI 视频任务前先消费积分，成功后再调用视频生成接口。
- 若消费失败（余额不足/参数非法），必须阻断后续生成流程并提示用户。

---

## 6. 响应解析与错误处理

`积分.txt` 未提供完整响应示例与字段定义，以下为接入建议：

1. 统一响应解析
- 建议统一按 `code`、`msg`、`data` 三段式解析。
- 若接口实际返回字段不同，以联调返回为准并在文档追加“字段变更记录”。

2. 错误态处理
- 任一接口失败时，必须进入错误态并提供重试。
- 涉及积分扣减/订单上报失败时，必须记录错误日志（含 `guid`、`order_id`、接口名）。

3. 一致性处理
- 订单上报成功后刷新余额。
- 积分消费成功后本地余额立即减去对应分值，并以服务端结果二次校正。

---

## 7. Swift 接入最小示例
```swift
struct CommonAPIResponse<T: Decodable>: Decodable {
    let code: Int?
    let msg: String?
    let data: T?
}

struct RegisterBody: Encodable {
    let guid: String
    let bid: String
    let version: String
}

struct UsePointsBody: Encodable {
    let guid: String
    let bid: String
    let version: String
    let points: Int
}

func postJSON<Body: Encodable>(url: URL, body: Body) async throws -> Data {
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONEncoder().encode(body)
    let (data, _) = try await URLSession.shared.data(for: request)
    return data
}
```

---

## 8. 接入检查清单
- 各接口均使用完整地址，未混用测试与生产环境。
- 已完成“注册/余额 -> 订单上报 -> 消费积分”主流程串联。
- 已实现失败重试与错误提示。
- 已实现订单幂等和余额刷新逻辑。

---

**文档版本**: 1.0.0  
**最后更新**: 2026-04-08  
**技术支持**: AI Video 服务

# 演唱会日历系统

演唱会档期管理 Web 应用，包含前台展示（日历/场馆档期）和后台管理（增删改查）。
目前可使用网站：https://www.concert-kr.space
纯ai生成，不要问我，我也不懂代码！

## 功能

- **演唱会日历** — 月视图日历，显示每日演唱会
- **场馆档期** — 按场馆查看所有档期（演唱会 + 非演唱会占用）
- **用户反馈** — 前台可提交反馈信息，邮件通知开发者
- **管理后台** — 管理演唱会、场馆、非演唱会档期

## 技术栈

- Node.js + Express 后端
- 原生 HTML/CSS/JS 前端（Tailwind CSS CDN 可选）
- JSON 文件存储
- Nodemailer 邮件通知
- express-session 鉴权

## 数据源与爬虫（官方同步）

演唱会自动从 4 个场馆官网抓取，脚本在 `scripts/` 下，由 Vercel Cron 触发（`vercel.json` 中的 `/api/cron/scrape-all`，每天 UTC 01:37），在 `server.js` 里并行运行。每日邮件报告由另一个 Cron（`/api/cron/daily-report`，UTC 00:23）单独触发。

| 脚本 | 场馆 | 数据源 | 访问方式 | 公开性 |
|------|------|--------|----------|--------|
| `kspo-scraper.mjs` | KSPO DOME(5)、奥林匹克大厅(6)、Ticket Link Live Arena(17) | 奥林匹克公园官网 AJAX 接口（JSON） | 无需登录/密钥 | ✅ 公开 |
| `kuhj-scraper.mjs` | 高丽大化汀(11) | 高丽大官网 history 列表页 | 无需登录/密钥 | ✅ 公开 |
| `yes24-scraper.mjs` | YES24 LIVE HALL(15) | YES24 官网演出列表页 | 无需登录/密钥 | ✅ 公开 |
| `mhlive-scraper.mjs` | 明华 LIVE HALL(16) | zigu.space JSON 接口 | 带 `api-key`（公开写死在官网前端，非秘密） | ⚠️ 公开，key 可能被更换 |

### 抓取规则

- **未来演出**：默认只微信提醒站长、不自动入库（由站长手动翻译标题后再上架）；明华例外——只抓未来并自动入库。
- **历史演出**：自动补入库（明华除外，不补历史）。

### 数据源公开性 / 合法性说明

- 四个数据源抓取的都是**公开的事实性信息**（演出日期、场馆、名称），事实不受版权保护。
- 均**未绕过登录、付费墙**，未抓取私人数据，访问方式温和（限并发 + 重试 + 超时）。
- 这些是网站「前端自用的公开接口/页面」，**不是官方对外发布的开发者 API**；理论上存在极小的「违反服务条款」民事风险，实际风险很低。
- **明华（mhlive）**的 `api-key` 写死在官网前端 JS 里（任何访客可见），属公开 key 而非秘密；若某天明华抓取失效，大概率是该 key 被更换，需从官网前端重新获取。

## 安装

```bash
npm install
cp .env.example .env   # 编辑 .env 填入配置
npm start              # 启动服务器，默认 http://localhost:3001
```

## .env 配置

| 变量 | 说明 | 默认值 |
|------|------|--------|
| `PORT` | 服务端口 | 3001 |
| `SESSION_SECRET` | Session 密钥 | 随机字符串 |
| `ADMIN_USERNAME` | 管理员用户名 | admin |
| `ADMIN_PASSWORD` | 管理员密码 | admin123 |
| `DEV_EMAIL` | 接收反馈的邮箱 | - |
| `SMTP_HOST` | SMTP 服务器 | smtp.gmail.com |
| `SMTP_PORT` | SMTP 端口 | 587 |
| `SMTP_USER` | SMTP 用户名 | - |
| `SMTP_PASS` | SMTP 密码 | - |
| `SMTP_SECURE` | 是否 SSL | false |

## 使用流程

1. 启动后访问 `http://localhost:3001`
2. 前台页面初始为空（无数据）
3. 访问 `/admin` 登录管理后台（默认 admin / admin123）
4. **先添加场馆**，再添加演唱会和非演唱会档期
5. 前台页面即时显示最新数据

## 页面路由

| 路径 | 说明 |
|------|------|
| `/` | 演唱会日历页面 |
| `/venues` | 场馆档期页面 |
| `/admin` | 后台登录 |
| `/admin/dashboard` | 管理仪表盘 |

## API 接口

### 公开接口

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | `/api/concerts` | 获取所有演唱会 |
| GET | `/api/venues` | 获取所有场馆 |
| GET | `/api/venue-bookings?venueId=xxx` | 获取某场馆非演唱会档期 |
| POST | `/api/user-feedback` | 提交反馈 `{name, email, message, page}` |

### 管理接口（需要登录）

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | `/api/admin/login` | 登录 `{username, password}` |
| GET | `/api/admin/check` | 检查登录状态 |
| POST | `/api/admin/logout` | 登出 |
| POST | `/api/admin/concerts` | 创建/更新演唱会 |
| DELETE | `/api/admin/concerts/:id` | 删除演唱会 |
| POST | `/api/admin/venues` | 创建/更新场馆 |
| DELETE | `/api/admin/venues/:id` | 删除场馆 |
| POST | `/api/admin/venue-bookings` | 创建/更新非演唱会档期 |
| DELETE | `/api/admin/venue-bookings/:id` | 删除非演唱会档期 |

## 项目结构

```
concert-calendar/
├── server.js              # 入口
├── package.json
├── .env.example
├── utils/
│   ├── data.js            # JSON 文件读写
│   └── mail.js            # Nodemailer 邮件
├── middleware/
│   └── auth.js            # Session 鉴权
├── routes/
│   ├── api.js             # 公开 API
│   └── admin.js           # 管理 API
├── public/
│   ├── index.html         # 演唱会日历
│   ├── venues.html        # 场馆档期
│   ├── css/style.css
│   ├── js/utils.js
│   └── admin/
│       ├── login.html     # 后台登录
│       └── dashboard.html # 管理仪表盘
└── data/                  # 运行时自动创建 JSON 文件
```

## 注意事项

- 删除场馆时会检查是否有关联的演唱会或档期，有关联则拒绝删除
- 邮件功能未配置 SMTP 时，反馈内容会输出到控制台日志
- 首次使用需先登录后台添加数据，前台才有内容展示

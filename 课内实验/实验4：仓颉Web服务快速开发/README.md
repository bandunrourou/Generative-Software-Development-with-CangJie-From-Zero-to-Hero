# 实验4：仓颉 Web 服务快速开发

## 案例说明

本案例用仓颉实现一个“学生成绩 API”Web 服务：

- 基于 `std.net.TcpServerSocket` / `TcpSocket` 实现 HTTP/1.1 服务；
- 支持健康检查、首页、列表、详情、新增、更新、删除、统计和 404；
- 返回 JSON 或 HTML，正确设置 `Content-Type` 和 `Content-Length`；
- 服务端在后台线程运行，主线程用仓颉 TCP 客户端发送 10 个请求并打印响应；
- 处理 10 个请求后自动退出，便于课堂演示和复现。

> 说明：Cangjie 1.0.5 标准库提供 TCP Socket，未提供高层 HTTP Server 框架。本案例用 TCP 手工实现一个最小 HTTP 服务，帮助理解 Web 服务的底层工作方式。较新的仓颉版本提供 `std.net.http`，可迁移到高层 API。

## 目录结构

```
实验4：仓颉Web服务快速开发/
├── cjpm.toml          # 仓颉工程配置
├── src/
│   └── main.cj        # Web 服务 + 内置测试客户端
├── README.md          # 运行说明
└── 实验报告-实验3.docx
```

## 环境要求

- 仓颉 SDK 1.0.5（或与课程环境一致的版本）
- CodeArts IDE for Cangjie（或命令行 cjc/cjpm）
- Windows 10/11 x86_64

## 运行方式

### 方式一：CodeArts / cjpm（推荐）

1. 打开 CodeArts，选择“文件 → 打开”，打开本实验文件夹。
2. 确认 `Cangjie Sdk Path` 指向本机 SDK 安装目录。
3. 在终端执行：

```bash
cjpm run
```

### 方式二：命令行 cjc

```powershell
. "D:\Program\Cangjie\envsetup.ps1"
cjc .\src\main.cj -o .\experiment4.exe
.\experiment4.exe
```

## API 一览

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | `/health` | 健康检查 |
| GET | `/` | 简单 HTML 首页 |
| GET | `/api/students` | 学生列表 |
| GET | `/api/students/{id}` | 学生详情 |
| GET | `/api/stats` | 成绩统计 |
| POST | `/api/students?id=...&name=...&score=...` | 新增学生 |
| PUT | `/api/students/{id}?score=...` | 更新成绩 |
| DELETE | `/api/students/{id}` | 删除学生 |

## 预期输出（摘要）

```text
Server listening on http://127.0.0.1:8080
[1] GET /health HTTP/1.1 -> 200 OK
[2] GET / HTTP/1.1 -> 200 OK
[3] GET /api/students HTTP/1.1 -> 200 OK
...
[10] GET /not-found HTTP/1.1 -> 404 Not Found
Server stopped after 10 requests.

>>> GET /api/students
HTTP/1.1 200 OK
{"code":0,"count":3,"data":[{"id":"S001","name":"Alice","score":92},...]}

>>> GET /api/stats
HTTP/1.1 200 OK
{"code":0,"data":{"count":3,"total":275,"average":91.67,"max":{"name":"Cara","score":95},"min":{"name":"David","score":88}}}
```

## 说明

- 服务端与客户端在同一进程中：`spawn` 启动服务线程，`SyncCounter` 等待端口绑定，主线程发送请求。
- 为便于复现，服务处理 `MAX_REQUESTS = 10` 个请求后退出；生产环境应改为长期运行。
- 请求参数使用查询字符串，避免手写 JSON 解析；生产环境建议使用 JSON 请求体和参数校验库。
- 源文件使用 UTF-8 编码，请勿用不支持 UTF-8 的编辑器另存。

## 运行提示

若命令行运行提示运行库加载失败，请确认已执行 envsetup.ps1 且 CANGJIE_HOME/Path 正确，或直接在 CodeArts 中运行。

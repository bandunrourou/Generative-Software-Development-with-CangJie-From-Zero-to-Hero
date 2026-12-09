# 实验6：AI 增强的 DevOps 流水线

## 案例说明

本案例用仓颉实现一个“AI 增强的 DevOps 流水线模拟器”，演示从代码提交到金丝雀发布、健康检查、自动回滚的完整链路。流水线包含 8 个阶段：

1. Checkout：拉取提交；
2. Build：构建；
3. Unit Test：执行 12 个订单服务测试；
4. Security Scan：安全扫描 + AI 分诊；
5. Risk Assessment：AI 风险评分，决定发布策略；
6. Canary Deploy：10% 金丝雀；
7. Canary Health Check：检查错误率、P95、CPU；
8. Rollback：指标不健康时自动回滚。

本案例的预期结局是：金丝雀错误率 4.80%、P95 620ms 超过阈值，流水线自动回滚到 v1.8.2。这是一次“安全失败”，坏版本没有进入全量。

## 目录结构

```
实验6：AI增强的DevOps流水线/
├── cjpm.toml          # 仓颉工程配置
├── src/
│   └── main.cj        # 流水线、测试、安全分诊、日志分析、风险评分、回滚
├── README.md          # 运行说明
├── AI_DEVOPS.md       # AI 提示词、分诊记录与人工决策
└── 实验报告-实验6.docx
```

## 环境要求

- 仓颉 SDK 1.0.5（或与课程环境一致的版本）
- CodeArts IDE for Cangjie 或命令行 cjc/cjpm
- Windows 10/11 x86_64

## 运行方式

### 方式一：CodeArts / cjpm（推荐）

```bash
cjpm run
```

### 方式二：命令行 cjc

```powershell
. "D:\Program\Cangjie\envsetup.ps1"
cjc .\src\main.cj -o .\experiment6.exe
.\experiment6.exe
```

如需保存流水线报告：

```powershell
.\experiment6.exe > pipeline_report.md
```

## 预期结果（摘要）

- 测试：12/12 通过，通过率 100.00%，覆盖率 83.00%；
- 安全：3 条发现，AI 分诊后 Critical 0、High 0、Medium 1、Low 2；
- 风险：18/100，Medium，策略为 10% 金丝雀；
- 金丝雀：错误率 4.80%（阈值 2.00%），P95 620ms（阈值 500ms），不健康；
- 动作：自动回滚到 v1.8.2，MTTR 4 分钟；
- 最终状态：ROLLED_BACK；
- DORA：交付周期 42 分钟，部署频率 12 次/周，变更失败率 20.00%，MTTR 4 分钟。

## 说明

- 案例用确定性规则模拟 AI 分诊、日志分析和风险评分，保证课堂可复现；真实环境可替换为模型 API。
- 覆盖率 83.00% 是 CI 上报的输入指标，本程序不做插桩。
- S1 是测试夹具中的演示密钥，AI 将 High 降为 Low，但必须人工确认；未确认的 High→Low 降级仍会阻塞流水线。
- 本案例故意让金丝雀失败，以演示自动回滚和安全发布，不代表流水线失败。
- 源文件使用 UTF-8 编码，请勿用不支持 UTF-8 的编辑器另存。

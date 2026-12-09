# 实验5：AI 辅助测试与代码审查

## 案例说明

本案例实现一个“AI 辅助测试与代码审查工作台”：

1. 用 `ScoreService` 接口描述成绩等级、平均分、单词计数三个功能；
2. 提供 `BuggyScoreService`（含 3 类真实缺陷）和 `FixedScoreService`（修复版）；
3. 用 `ReviewAssistant` 模拟 AI 代码审查，按 Critical/High/Medium/Low 输出 7 条发现；
4. 用 17 个测试用例分别运行修复前和修复后代码，对比通过率；
5. 用 `CoverageReport` 检查 14 个分支的覆盖情况；
6. 全部代码使用仓颉编写，不依赖外部测试框架或大模型 API。

## 目录结构

```
实验5：AI辅助测试与代码审查/
├── cjpm.toml          # 仓颉工程配置
├── src/
│   └── main.cj        # 缺陷版本、修复版本、测试、审查与覆盖报告
├── README.md          # 运行说明
├── AI_REVIEW.md       # AI 审查提示词、发现与修正记录
└── 实验报告-实验5.docx
```

## 环境要求

- 仓颉 SDK 1.0.5（或与课程环境一致的版本）
- CodeArts IDE for Cangjie（或命令行 cjc/cjpm）
- Windows 10/11 x86_64

## 运行方式

### 方式一：CodeArts / cjpm（推荐）

```bash
cjpm run
```

### 方式二：命令行 cjc

```powershell
. "D:\Program\Cangjie\envsetup.ps1"
cjc .\src\main.cj -o .\experiment5.exe
.\experiment5.exe
```

## 预期结果（摘要）

- AI 审查：7 条发现，Critical 2、High 2、Medium 2、Low 1；
- 修复前：17 个测试通过 10 个，失败 7 个，通过率 58.82%；
- 修复后：17 个测试全部通过，通过率 100.00%；
- 分支覆盖：14/14 = 100.00%。

## 说明

- 案例用预置的 `ReviewAssistant` 发现模拟 AI 审查输出，真实课堂可让 AI 助手生成审查意见后再导入 `ReviewFinding`。
- 测试使用自研的轻量测试运行器，便于展示 PASS/FAIL 和通过率；生产环境建议使用 `std.unittest`。
- 覆盖报告是“分支检查清单”，不是编译器插桩覆盖率；真实项目应使用 `cjpm test --coverage` 或 `cjcov`。
- 源文件使用 UTF-8 编码，请勿用不支持 UTF-8 的编辑器另存。

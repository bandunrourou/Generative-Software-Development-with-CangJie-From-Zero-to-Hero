# AI 审查记录（实验5）

## 1. 使用原则

- AI 用于生成审查清单、测试用例和修复建议；
- 所有审查意见必须由测试或人工复核确认；
- 不把密钥、隐私数据或未公开代码粘贴到外部模型；
- 报告中如实标注 AI 的贡献与人工修改。

## 2. 代码审查提示词

```text
角色：你是一名严格的仓颉代码审查员。
任务：审查 ScoreService 的三个实现：scoreLevel、average、countWords。
重点：正确性、边界、类型转换、字符串处理、可维护性。
输出：
1. 问题清单（位置 + 问题 + 严重级别）
2. 修复建议
3. 需要补充的测试
要求：不要编造不存在的 API；不确定时明确说明。
```

## 3. AI 审查发现

| 编号 | 严重级别 | 类型 | 位置 | 问题 | 修复建议 |
|---|---|---|---|---|---|
| R1 | Critical | 缺陷 | scoreLevel:90 | 90 分被判定为“良好” | >=90 分支改为“优秀” |
| R2 | Critical | 缺陷 | average:non-empty | Int64 相除截断小数 | 转 Float64 后再除 |
| R3 | High | 缺陷 | countWords:empty | 空串返回 1 | 空输入返回 0 |
| R4 | High | 缺陷 | countWords:separator | 只统计空格，忽略制表符/换行 | 按空白字符集合处理 |
| R5 | Medium | 代码异味 | scoreLevel:magic | 90/80/70/60 魔法数 | 提取命名常量 |
| R6 | Medium | 代码异味 | average:empty | 返回 0.0 无法区分“无数据” | 返回 Option 或明确错误 |
| R7 | Low | 代码异味 | countWords:naming | spaces 变量语义不清 | 使用 count/inWord |

## 4. 测试生成提示词

```text
为 ScoreService 生成测试清单，覆盖：
- scoreLevel：0、59、60、69、70、79、80、89、90、100、-1、101
- average：空数组、单元素、能整除、不能整除
- countWords：空串、单单词、多单词、连续空格、制表符/换行
输出：测试名称 + 输入 + 预期结果 + 分类（正常/边界/异常）
```

## 5. 测试与审查的对应关系

| AI 发现 | 对应失败测试 | 修复后结果 |
|---|---|---|
| R1 | scoreLevel(90)、scoreLevel(100) | PASS |
| R2 | average([90,81])、average([100,99,97]) | PASS |
| R3 | countWords(empty) | PASS |
| R4 | countWords(hello tab world) | PASS |
| R5 | 无直接失败，代码审查确认 | 保留（待重构） |
| R6 | 无直接失败，代码审查确认 | 保留（待改进） |
| R7 | 无直接失败，代码审查确认 | 已重命名 |

## 6. 修复记录

- scoreLevel：将 `>=90` 分支的返回值从“良好”改为“优秀”；
- average：`Float64(total / scores.size)` 改为 `Float64(total) / Float64(scores.size)`；
- countWords：从“空格数 + 1”改为 `inWord` 状态机，识别空格、制表符、换行和回车；
- 变量命名：`spaces` 改为 `count` 与 `inWord`；
- 保留项：魔法数可提取常量，空数组语义可改为 Option，作为后续重构任务。

## 7. 声明

本案例的审查清单与测试用例由 AI 辅助生成，随后经过人工筛选、编译和运行验证。严重级别与修复方式由人工确认。

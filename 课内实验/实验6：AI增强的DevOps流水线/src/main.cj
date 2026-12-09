import std.collection.*

class OrderService {
    public func discountRate(total: Int64, vip: Bool): Int64 {
        if (total < 0) {
            return 0
        }
        if (vip && total >= 200) {
            return 20
        }
        if (vip) {
            return 10
        }
        if (total >= 300) {
            return 15
        }
        if (total >= 100) {
            return 5
        }
        return 0
    }

    public func finalPrice(total: Int64, vip: Bool): Int64 {
        let rate = discountRate(total, vip)
        return total - total * rate / 100
    }

    public func shippingFee(total: Int64, vip: Bool): Int64 {
        if (total < 0) {
            return 0
        }
        if (vip || total >= 99) {
            return 0
        }
        return 8
    }
}

class TestResult {
    let name: String
    let category: String
    let expected: Int64
    let actual: Int64
    let passed: Bool

    init(name: String, category: String, expected: Int64, actual: Int64) {
        this.name = name
        this.category = category
        this.expected = expected
        this.actual = actual
        this.passed = expected == actual
    }
}

class TestSummary {
    let total: Int64
    let passed: Int64
    let failed: Int64
    let passRate: String
    let coveragePercent: Float64
    let coverageText: String

    init(total: Int64, passed: Int64, coveragePercent: Float64) {
        this.total = total
        this.passed = passed
        this.failed = total - passed
        if (total == 0) {
            this.passRate = "0.00"
        } else {
            this.passRate = formatTwoDecimals(Float64(passed) * 100.0 / Float64(total))
        }
        this.coveragePercent = coveragePercent
        this.coverageText = formatTwoDecimals(coveragePercent)
    }
}

func formatTwoDecimals(value: Float64): String {
    let scaled: Int64 = Int64(value * 100.0 + 0.5)
    let integerPart: Int64 = scaled / 100
    let decimalPart: Int64 = scaled % 100
    var decimalText: String = "${decimalPart}"
    if (decimalPart < 10) {
        decimalText = "0${decimalPart}"
    }
    return "${integerPart}.${decimalText}"
}

func check(name: String, category: String, expected: Int64, actual: Int64): TestResult {
    return TestResult(name, category, expected, actual)
}

func runTests(service: OrderService): ArrayList<TestResult> {
    let results = ArrayList<TestResult>()
    results.add(check("discountRate(-1,false)", "异常", 0, service.discountRate(-1, false)))
    results.add(check("discountRate(99,false)", "边界", 0, service.discountRate(99, false)))
    results.add(check("discountRate(100,false)", "边界", 5, service.discountRate(100, false)))
    results.add(check("discountRate(299,false)", "边界", 5, service.discountRate(299, false)))
    results.add(check("discountRate(300,false)", "边界", 15, service.discountRate(300, false)))
    results.add(check("discountRate(199,true)", "边界", 10, service.discountRate(199, true)))
    results.add(check("discountRate(200,true)", "边界", 20, service.discountRate(200, true)))
    results.add(check("finalPrice(100,false)", "正常", 95, service.finalPrice(100, false)))
    results.add(check("finalPrice(200,true)", "正常", 160, service.finalPrice(200, true)))
    results.add(check("shippingFee(98,false)", "边界", 8, service.shippingFee(98, false)))
    results.add(check("shippingFee(99,false)", "边界", 0, service.shippingFee(99, false)))
    results.add(check("shippingFee(50,true)", "正常", 0, service.shippingFee(50, true)))
    return results
}

class SecurityFinding {
    let id: String
    let originalSeverity: String
    let category: String
    let file: String
    let line: Int64
    let evidence: String
    let suggestion: String
    var triagedSeverity: String
    var triageReason: String
    var confidence: Float64
    var humanConfirmed: Bool

    init(id: String, originalSeverity: String, category: String, file: String, line: Int64,
         evidence: String, suggestion: String) {
        this.id = id
        this.originalSeverity = originalSeverity
        this.category = category
        this.file = file
        this.line = line
        this.evidence = evidence
        this.suggestion = suggestion
        this.triagedSeverity = originalSeverity
        this.triageReason = "待 AI 分诊"
        this.confidence = 0.0
        this.humanConfirmed = false
    }
}

class SecurityScanner {
    func scan(): ArrayList<SecurityFinding> {
        let findings = ArrayList<SecurityFinding>()
        findings.add(SecurityFinding("S1", "High", "硬编码凭据", "src/test/config_fixture.cj", 12,
            "secret = \"test-only-not-a-real-key\"",
            "迁移到环境变量或密钥管理服务，测试夹具使用白名单常量"))
        findings.add(SecurityFinding("S2", "Medium", "明文传输", "src/api.cj", 27,
            "baseUrl = \"http://api.example.com\"",
            "生产环境改用 HTTPS，并配置证书校验"))
        findings.add(SecurityFinding("S3", "Low", "遗留 TODO", "src/order.cj", 88,
            "// TODO: 支持优惠券叠加",
            "纳入技术债清单，安排迭代处理"))
        return findings
    }

    func countBySeverity(findings: ArrayList<SecurityFinding>, severity: String): Int64 {
        var count = 0
        for (f in findings) {
            if (f.triagedSeverity == severity) {
                count++
            }
        }
        return count
    }

    func hasBlocking(findings: ArrayList<SecurityFinding>): Bool {
        for (f in findings) {
            if (f.triagedSeverity == "Critical" || f.triagedSeverity == "High") {
                return true
            }
            if (f.originalSeverity == "High" && f.triagedSeverity == "Low" && !f.humanConfirmed) {
                return true
            }
        }
        return false
    }
}

class AiSecurityTriage {
    func triage(findings: ArrayList<SecurityFinding>): Unit {
        for (f in findings) {
            if (f.id == "S1") {
                f.triagedSeverity = "Low"
                f.triageReason = "证据是测试夹具中的演示密钥，不含真实凭证；仍需迁移到测试常量或扫描白名单"
                f.confidence = 0.88
                f.humanConfirmed = true
            } else if (f.id == "S2") {
                f.triagedSeverity = "Medium"
                f.triageReason = "可能是测试或内网地址；生产必须使用 HTTPS，需人工确认域名用途"
                f.confidence = 0.72
                f.humanConfirmed = true
            } else if (f.id == "S3") {
                f.triagedSeverity = "Low"
                f.triageReason = "TODO 属于技术债，不阻塞本次发布，建议排期处理"
                f.confidence = 0.91
                f.humanConfirmed = false
            }
        }
    }
}

class AiInsight {
    let title: String
    let category: String
    let rootCause: String
    let suggestion: String
    let confidence: Float64

    init(title: String, category: String, rootCause: String, suggestion: String, confidence: Float64) {
        this.title = title
        this.category = category
        this.rootCause = rootCause
        this.suggestion = suggestion
        this.confidence = confidence
    }
}

class AiLogAnalyzer {
    func analyze(logs: ArrayList<String>): ArrayList<AiInsight> {
        let insights = ArrayList<AiInsight>()
        for (log in logs) {
            if (log.contains("pool exhausted")) {
                insights.add(AiInsight("数据库连接池耗尽", "稳定性",
                    "并发升高时连接池容量不足，或存在连接未释放",
                    "扩大 pool_size，检查连接泄漏，增加连接池等待与活跃连接指标", 0.91))
            } else if (log.contains("latency")) {
                insights.add(AiInsight("接口延迟超标", "性能",
                    "数据库等待传导到接口层，P95 超过 500ms",
                    "结合慢查询日志和连接池指标定位，必要时限流或扩容", 0.84))
            } else if (log.contains("OutOfMemory")) {
                insights.add(AiInsight("内存溢出", "稳定性",
                    "堆内存不足或存在对象泄漏",
                    "采集堆转储，检查缓存和集合增长，调整内存上限", 0.89))
            } else if (log.contains("timeout")) {
                insights.add(AiInsight("依赖超时", "稳定性",
                    "下游依赖响应慢或网络不稳定",
                    "检查依赖健康度、超时配置和重试策略", 0.80))
            }
        }
        return insights
    }
}

class ReleaseNotesGenerator {
    func generate(commits: ArrayList<String>): ArrayList<String> {
        let notes = ArrayList<String>()
        for (c in commits) {
            if (c.contains("feat")) {
                notes.add("新功能：新增 VIP 折扣规则")
            } else if (c.contains("fix")) {
                notes.add("缺陷修复：修正 100 元档位边界")
            } else if (c.contains("chore")) {
                notes.add("运维改进：增加金丝雀指标采集")
            }
        }
        notes.add("重点验证：VIP 折扣、100 元边界、数据库连接池")
        return notes
    }
}

class RiskAssessment {
    let score: Int64
    let level: String
    let strategy: String
    let reasons: ArrayList<String>

    init(score: Int64, level: String, strategy: String, reasons: ArrayList<String>) {
        this.score = score
        this.level = level
        this.strategy = strategy
        this.reasons = reasons
    }
}

func minInt(a: Int64, b: Int64): Int64 {
    if (a < b) {
        return a
    }
    return b
}

class RiskEngine {
    func assess(test: TestSummary, security: ArrayList<SecurityFinding>,
                changeLines: Int64, recentFailures: Int64): RiskAssessment {
        var score: Int64 = 0
        score += test.failed * 15
        let coverageGap = 80.0 - test.coveragePercent
        if (coverageGap > 0.0) {
            score += Int64(coverageGap * 0.5)
        }
        score += countSeverity(security, "Critical") * 30
        score += countSeverity(security, "High") * 15
        score += countSeverity(security, "Medium") * 5
        score += countSeverity(security, "Low") * 2
        score += minInt(10, changeLines / 100)
        score += minInt(10, recentFailures * 5)

        let reasons = ArrayList<String>()
        if (test.failed > 0) {
            reasons.add("${test.failed} 个测试失败")
        } else {
            reasons.add("测试全部通过")
        }
        reasons.add("覆盖率 ${test.coverageText}%")
        reasons.add("安全分诊后：中危 ${countSeverity(security, "Medium")}，低危 ${countSeverity(security, "Low")}")
        reasons.add("变更规模 ${changeLines} 行")
        if (recentFailures > 0) {
            reasons.add("近 5 次发布失败 ${recentFailures} 次")
        }

        var level = "Low"
        var strategy = "全量发布"
        if (score > 49) {
            level = "Critical"
            strategy = "阻止发布"
        } else if (score > 29) {
            level = "High"
            strategy = "蓝绿发布 + 人工审批"
        } else if (score > 14) {
            level = "Medium"
            strategy = "10% 金丝雀"
        }
        return RiskAssessment(score, level, strategy, reasons)
    }

    func countSeverity(findings: ArrayList<SecurityFinding>, severity: String): Int64 {
        var count = 0
        for (f in findings) {
            if (f.triagedSeverity == severity) {
                count++
            }
        }
        return count
    }
}

class PipelineConfig {
    let minCoverage: Float64
    let maxCanaryErrorRate: Float64
    let maxCanaryP95: Int64
    let maxCanaryCpu: Int64

    init() {
        this.minCoverage = 80.0
        this.maxCanaryErrorRate = 2.0
        this.maxCanaryP95 = 500
        this.maxCanaryCpu = 80
    }
}

class CanaryMetrics {
    let errorRate: Float64
    let p95LatencyMs: Int64
    let cpuPercent: Int64
    let sampleSize: Int64

    init(errorRate: Float64, p95LatencyMs: Int64, cpuPercent: Int64, sampleSize: Int64) {
        this.errorRate = errorRate
        this.p95LatencyMs = p95LatencyMs
        this.cpuPercent = cpuPercent
        this.sampleSize = sampleSize
    }
}

class HealthCheckResult {
    let healthy: Bool
    let reasons: ArrayList<String>

    init(healthy: Bool, reasons: ArrayList<String>) {
        this.healthy = healthy
        this.reasons = reasons
    }
}

func checkCanary(metrics: CanaryMetrics, config: PipelineConfig): HealthCheckResult {
    let reasons = ArrayList<String>()
    var healthy = true
    if (metrics.errorRate > config.maxCanaryErrorRate) {
        healthy = false
        reasons.add("错误率 ${formatTwoDecimals(metrics.errorRate)}% > ${formatTwoDecimals(config.maxCanaryErrorRate)}%")
    }
    if (metrics.p95LatencyMs > config.maxCanaryP95) {
        healthy = false
        reasons.add("P95 延迟 ${metrics.p95LatencyMs}ms > ${config.maxCanaryP95}ms")
    }
    if (metrics.cpuPercent > config.maxCanaryCpu) {
        healthy = false
        reasons.add("CPU ${metrics.cpuPercent}% > ${config.maxCanaryCpu}%")
    }
    if (healthy) {
        reasons.add("所有金丝雀指标在阈值内")
    }
    return HealthCheckResult(healthy, reasons)
}

class StageResult {
    let name: String
    let status: String
    let durationSec: Int64
    let summary: String

    init(name: String, status: String, durationSec: Int64, summary: String) {
        this.name = name
        this.status = status
        this.durationSec = durationSec
        this.summary = summary
    }
}

class DoraMetrics {
    let leadTimeMinutes: Int64
    let deploymentFrequencyPerWeek: Int64
    let changeFailureRate: Float64
    let mttrMinutes: Int64

    init(leadTimeMinutes: Int64, deploymentFrequencyPerWeek: Int64,
         changeFailureRate: Float64, mttrMinutes: Int64) {
        this.leadTimeMinutes = leadTimeMinutes
        this.deploymentFrequencyPerWeek = deploymentFrequencyPerWeek
        this.changeFailureRate = changeFailureRate
        this.mttrMinutes = mttrMinutes
    }
}

class PipelineReport {
    let runId: String
    let commit: String
    let branch: String
    let version: String
    let finalStatus: String
    let stages: ArrayList<StageResult>
    let testSummary: TestSummary
    let security: ArrayList<SecurityFinding>
    let insights: ArrayList<AiInsight>
    let risk: RiskAssessment
    let metrics: CanaryMetrics
    let health: HealthCheckResult
    let dora: DoraMetrics
    let releaseNotes: ArrayList<String>

    init(runId: String, commit: String, branch: String, version: String, finalStatus: String,
         stages: ArrayList<StageResult>, testSummary: TestSummary,
         security: ArrayList<SecurityFinding>, insights: ArrayList<AiInsight>,
         risk: RiskAssessment, metrics: CanaryMetrics, health: HealthCheckResult,
         dora: DoraMetrics, releaseNotes: ArrayList<String>) {
        this.runId = runId
        this.commit = commit
        this.branch = branch
        this.version = version
        this.finalStatus = finalStatus
        this.stages = stages
        this.testSummary = testSummary
        this.security = security
        this.insights = insights
        this.risk = risk
        this.metrics = metrics
        this.health = health
        this.dora = dora
        this.releaseNotes = releaseNotes
    }

    func printReport(): Unit {
        println("# AI 增强的 DevOps 流水线报告")
        println("")
        println("- 流水线：student-service-ci")
        println("- 运行编号：${runId}")
        println("- 提交：${commit}")
        println("- 分支：${branch}")
        println("- 版本：${version}")
        println("- 最终状态：${finalStatus}")
        println("")

        println("## 1. 阶段结果")
        println("| 阶段 | 状态 | 耗时 | 摘要 |")
        println("|---|---|---|---|")
        for (s in stages) {
            println("| ${s.name} | ${s.status} | ${s.durationSec}s | ${s.summary} |")
        }
        println("")

        println("## 2. 测试与覆盖")
        println("- 用例：${testSummary.passed}/${testSummary.total}")
        println("- 通过率：${testSummary.passRate}%")
        println("- 覆盖率：${testSummary.coverageText}%")
        println("")

        println("## 3. 安全扫描与 AI 分诊")
        for (f in security) {
            println("### ${f.id} ${f.category}")
            println("- 位置：${f.file}:${f.line}")
            println("- 原始级别：${f.originalSeverity}")
            println("- AI 分诊：${f.triagedSeverity}")
            println("- 人工确认：${if (f.humanConfirmed) { "是" } else { "否" }}")
            println("- 证据：${f.evidence}")
            println("- 建议：${f.suggestion}")
            println("- 分诊理由：${f.triageReason}")
            println("- 置信度：${formatTwoDecimals(f.confidence * 100.0)}%")
            println("")
        }

        println("## 4. AI 日志分析")
        for (i in insights) {
            println("### ${i.title}")
            println("- 分类：${i.category}")
            println("- 根因：${i.rootCause}")
            println("- 建议：${i.suggestion}")
            println("- 置信度：${formatTwoDecimals(i.confidence * 100.0)}%")
            println("")
        }

        println("## 5. 风险评估")
        println("- 分数：${risk.score}/100")
        println("- 等级：${risk.level}")
        println("- 策略：${risk.strategy}")
        println("- 理由：")
        for (r in risk.reasons) {
            println("  - ${r}")
        }
        println("")

        println("## 6. 金丝雀与回滚")
        println("- 样本量：${metrics.sampleSize}")
        println("- 错误率：${formatTwoDecimals(metrics.errorRate)}%（阈值 ${formatTwoDecimals(2.0)}%）")
        println("- P95 延迟：${metrics.p95LatencyMs}ms（阈值 500ms）")
        println("- CPU：${metrics.cpuPercent}%（阈值 80%）")
        println("- 健康结论：${if (health.healthy) { "健康" } else { "不健康" }}")
        for (r in health.reasons) {
            println("  - ${r}")
        }
        println("")

        println("## 7. DORA 指标")
        println("- 交付周期：${dora.leadTimeMinutes} 分钟")
        println("- 部署频率：${dora.deploymentFrequencyPerWeek} 次/周")
        println("- 变更失败率：${formatTwoDecimals(dora.changeFailureRate)}%")
        println("- 平均恢复时间：${dora.mttrMinutes} 分钟")
        println("")

        println("## 8. AI 发布说明草稿")
        for (n in releaseNotes) {
            println("- ${n}")
        }
    }
}

main(): Int64 {
    let runId = "run-20261127-001"
    let commit = "a1b2c3d"
    let branch = "main"
    let version = "v1.9.0"
    let config = PipelineConfig()
    let stages = ArrayList<StageResult>()

    stages.add(StageResult("Checkout", "PASS", 2, "拉取 ${commit}，分支 ${branch}"))

    let service = OrderService()
    let results = runTests(service)
    var passed = 0
    for (r in results) {
        if (r.passed) {
            passed++
        }
    }
    let testSummary = TestSummary(results.size, passed, 83.0)
    if (testSummary.failed == 0 && testSummary.coveragePercent >= config.minCoverage) {
        stages.add(StageResult("Build", "PASS", 38, "cjc 构建成功"))
        stages.add(StageResult("Unit Test", "PASS", 52,
            "${testSummary.passed}/${testSummary.total} 通过，覆盖率 ${testSummary.coverageText}%"))
    } else {
        stages.add(StageResult("Build", "PASS", 38, "cjc 构建成功"))
        stages.add(StageResult("Unit Test", "FAIL", 52,
            "${testSummary.passed}/${testSummary.total} 通过，覆盖率 ${testSummary.coverageText}%"))
        println("测试门禁失败，流水线终止。")
        return 1
    }

    let scanner = SecurityScanner()
    let security = scanner.scan()
    let triage = AiSecurityTriage()
    triage.triage(security)

    if (scanner.hasBlocking(security)) {
        stages.add(StageResult("Security Scan", "FAIL", 21, "存在未处理的 Critical/High 问题"))
        println("安全门禁失败，流水线终止。")
        return 1
    }
    stages.add(StageResult("Security Scan", "PASS", 21,
        "AI 分诊后 Critical 0，High 0，Medium ${scanner.countBySeverity(security, "Medium")}，Low ${scanner.countBySeverity(security, "Low")}"))

    let riskEngine = RiskEngine()
    let risk = riskEngine.assess(testSummary, security, 420, 1)
    stages.add(StageResult("Risk Assessment", "PASS", 1,
        "分数 ${risk.score}，等级 ${risk.level}，策略 ${risk.strategy}"))

    if (risk.level == "Critical") {
        println("风险门禁失败，流水线终止。")
        return 1
    }

    stages.add(StageResult("Canary Deploy", "PASS", 15, "10% 流量，版本 ${version}"))
    let metrics = CanaryMetrics(4.8, 620, 71, 500)
    let health = checkCanary(metrics, config)
    if (health.healthy) {
        stages.add(StageResult("Canary Health Check", "PASS", 30, "金丝雀指标正常"))
        stages.add(StageResult("Promote", "PASS", 10, "放量到 100%"))
    } else {
        stages.add(StageResult("Canary Health Check", "FAIL", 30,
            "错误率 ${formatTwoDecimals(metrics.errorRate)}%，P95 ${metrics.p95LatencyMs}ms"))
        stages.add(StageResult("Rollback", "PASS", 12, "已回滚到 v1.8.2，MTTR 4 分钟"))
    }

    let logs = ArrayList<String>()
    logs.add("ERROR db pool exhausted: timeout waiting for connection (pool_size=10, active=10)")
    logs.add("WARN p95 latency 620ms exceeds 500ms")
    let analyzer = AiLogAnalyzer()
    let insights = analyzer.analyze(logs)

    let commits = ArrayList<String>()
    commits.add("feat: add vip discount rule")
    commits.add("fix: correct 100 yuan boundary")
    commits.add("chore: add canary metrics")
    let releaseNotes = ReleaseNotesGenerator().generate(commits)

    let finalStatus = if (health.healthy) { "DEPLOYED" } else { "ROLLED_BACK" }
    let dora = DoraMetrics(42, 12, 20.0, 4)

    let report = PipelineReport(runId, commit, branch, version, finalStatus,
        stages, testSummary, security, insights, risk, metrics, health, dora, releaseNotes)
    report.printReport()

    println("")
    println("## 9. 结论")
    if (health.healthy) {
        println("本次发布通过全部门禁，金丝雀健康，已放量到 100%。")
    } else {
        println("本次发布在生产验证阶段被金丝雀指标拦截，已自动回滚。")
        println("这不是流水线失败，而是一次安全失败：坏版本没有进入全量。")
        println("后续动作：复核数据库连接池配置，补充连接池指标，修复后重新运行流水线。")
    }
    return 0
}

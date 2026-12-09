import std.collection.*

interface ScoreService {
    func scoreLevel(score: Int64): String
    func average(scores: Array<Int64>): Float64
    func countWords(text: String): Int64
}

class BuggyScoreService <: ScoreService {
    public func scoreLevel(score: Int64): String {
        if (score < 0 || score > 100) {
            return "无效"
        }
        if (score >= 90) {
            return "良好"
        }
        if (score >= 80) {
            return "良好"
        }
        if (score >= 70) {
            return "中等"
        }
        if (score >= 60) {
            return "及格"
        }
        return "不及格"
    }

    public func average(scores: Array<Int64>): Float64 {
        if (scores.size == 0) {
            return 0.0
        }
        var total = 0
        for (s in scores) {
            total += s
        }
        return Float64(total / scores.size)
    }

    public func countWords(text: String): Int64 {
        var spaces = 0
        for (c in text.toRuneArray()) {
            if (c == r' ') {
                spaces++
            }
        }
        return spaces + 1
    }
}

class FixedScoreService <: ScoreService {
    public func scoreLevel(score: Int64): String {
        if (score < 0 || score > 100) {
            return "无效"
        }
        if (score >= 90) {
            return "优秀"
        }
        if (score >= 80) {
            return "良好"
        }
        if (score >= 70) {
            return "中等"
        }
        if (score >= 60) {
            return "及格"
        }
        return "不及格"
    }

    public func average(scores: Array<Int64>): Float64 {
        if (scores.size == 0) {
            return 0.0
        }
        var total = 0
        for (s in scores) {
            total += s
        }
        return Float64(total) / Float64(scores.size)
    }

    public func countWords(text: String): Int64 {
        var count = 0
        var inWord = false
        for (c in text.toRuneArray()) {
            if (c == r' ' || c == r'\t' || c == r'\n' || c == r'\r') {
                inWord = false
            } else if (!inWord) {
                count++
                inWord = true
            }
        }
        return count
    }
}

class TestResult {
    let name: String
    let category: String
    let expected: String
    let actual: String
    let passed: Bool

    init(name: String, category: String, expected: String, actual: String) {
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

    init(total: Int64, passed: Int64) {
        this.total = total
        this.passed = passed
        this.failed = total - passed
        if (total == 0) {
            this.passRate = "0.00"
        } else {
            this.passRate = formatTwoDecimals(Float64(passed) * 100.0 / Float64(total))
        }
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

func check(name: String, category: String, expected: String, actual: String): TestResult {
    return TestResult(name, category, expected, actual)
}

func runTests(service: ScoreService): ArrayList<TestResult> {
    let results = ArrayList<TestResult>()
    results.add(check("scoreLevel(90)", "边界", "优秀", service.scoreLevel(90)))
    results.add(check("scoreLevel(100)", "边界", "优秀", service.scoreLevel(100)))
    results.add(check("scoreLevel(59)", "边界", "不及格", service.scoreLevel(59)))
    results.add(check("scoreLevel(60)", "边界", "及格", service.scoreLevel(60)))
    results.add(check("scoreLevel(75)", "正常", "中等", service.scoreLevel(75)))
    results.add(check("scoreLevel(89)", "边界", "良好", service.scoreLevel(89)))
    results.add(check("scoreLevel(-1)", "异常", "无效", service.scoreLevel(-1)))
    results.add(check("scoreLevel(101)", "异常", "无效", service.scoreLevel(101)))
    results.add(check("average([90,81])", "正常", "85.50", formatTwoDecimals(service.average([90, 81]))))
    results.add(check("average([])", "异常", "0.00", formatTwoDecimals(service.average([]))))
    results.add(check("average([100,99,97])", "边界", "98.67", formatTwoDecimals(service.average([100, 99, 97]))))
    results.add(check("countWords(hello)", "正常", "1", "${service.countWords("hello")}"))
    results.add(check("countWords(hello world)", "正常", "2", "${service.countWords("hello world")}"))
    results.add(check("countWords(one two three)", "正常", "3", "${service.countWords("one two three")}"))
    results.add(check("countWords(hello  world)", "边界", "2", "${service.countWords("hello  world")}"))
    results.add(check("countWords(empty)", "异常", "0", "${service.countWords("")}"))
    results.add(check("countWords(hello tab world)", "边界", "2", "${service.countWords("hello\tworld")}"))
    return results
}

func runAndPrint(service: ScoreService, label: String): TestSummary {
    let results = runTests(service)
    var passed = 0
    for (r in results) {
        if (r.passed) {
            passed++
        }
    }
    println("${label}：")
    for (r in results) {
        if (r.passed) {
            println("[PASS] ${r.name}（${r.category}）")
        } else {
            println("[FAIL] ${r.name}（${r.category}）期望=${r.expected} 实际=${r.actual}")
        }
    }
    let summary = TestSummary(results.size, passed)
    println("${label}汇总：${summary.total} 项，通过 ${summary.passed}，失败 ${summary.failed}，通过率 ${summary.passRate}%")
    return summary
}

class ReviewFinding {
    let id: String
    let severity: String
    let category: String
    let location: String
    let description: String
    let suggestion: String

    init(id: String, severity: String, category: String, location: String,
         description: String, suggestion: String) {
        this.id = id
        this.severity = severity
        this.category = category
        this.location = location
        this.description = description
        this.suggestion = suggestion
    }
}

class ReviewAssistant {
    let findings = ArrayList<ReviewFinding>()

    init() {
        findings.add(ReviewFinding("R1", "Critical", "缺陷", "scoreLevel:90",
            "90 分被判定为“良好”", "将 >=90 分支改为“优秀”"))
        findings.add(ReviewFinding("R2", "Critical", "缺陷", "average:non-empty",
            "总分与人数使用 Int64 相除，小数被截断", "转换为 Float64 后再除"))
        findings.add(ReviewFinding("R3", "High", "缺陷", "countWords:empty",
            "空字符串返回 1", "空输入应返回 0"))
        findings.add(ReviewFinding("R4", "High", "缺陷", "countWords:separator",
            "只统计空格，忽略制表符和换行", "按空白字符集合处理"))
        findings.add(ReviewFinding("R5", "Medium", "代码异味", "scoreLevel:magic",
            "90/80/70/60 为魔法数", "提取命名常量"))
        findings.add(ReviewFinding("R6", "Medium", "代码异味", "average:empty",
            "空数组返回 0.0，无法区分“无数据”", "返回 Option 或明确错误"))
        findings.add(ReviewFinding("R7", "Low", "代码异味", "countWords:naming",
            "变量 spaces 不能表达“是否在单词中”", "使用 count/inWord"))
    }

    func severityRank(severity: String): Int64 {
        if (severity == "Critical") {
            return 0
        }
        if (severity == "High") {
            return 1
        }
        if (severity == "Medium") {
            return 2
        }
        return 3
    }

    func sortedFindings(): ArrayList<ReviewFinding> {
        let sorted = ArrayList<ReviewFinding>()
        for (f in findings) {
            sorted.add(f)
        }
        for (i in 0..sorted.size) {
            for (j in 0..(sorted.size - i - 1)) {
                if (severityRank(sorted[j].severity) > severityRank(sorted[j + 1].severity)) {
                    let tmp = sorted[j]
                    sorted[j] = sorted[j + 1]
                    sorted[j + 1] = tmp
                }
            }
        }
        return sorted
    }

    func countBySeverity(severity: String): Int64 {
        var count = 0
        for (f in findings) {
            if (f.severity == severity) {
                count++
            }
        }
        return count
    }

    func printReport(): Unit {
        for (f in sortedFindings()) {
            println("[${f.id}] ${f.severity} | ${f.category} | ${f.location}")
            println("  问题：${f.description}")
            println("  建议：${f.suggestion}")
        }
        println("审查汇总：Critical ${countBySeverity("Critical")}，High ${countBySeverity("High")}，Medium ${countBySeverity("Medium")}，Low ${countBySeverity("Low")}")
    }
}

class CoverageItem {
    let feature: String
    let branch: String
    let tests: String
    let covered: Bool

    init(feature: String, branch: String, tests: String, covered: Bool) {
        this.feature = feature
        this.branch = branch
        this.tests = tests
        this.covered = covered
    }
}

class CoverageReport {
    let items = ArrayList<CoverageItem>()

    init() {
        items.add(CoverageItem("scoreLevel", "score < 0", "scoreLevel(-1)", true))
        items.add(CoverageItem("scoreLevel", "0-59", "scoreLevel(59)", true))
        items.add(CoverageItem("scoreLevel", "60-69", "scoreLevel(60)", true))
        items.add(CoverageItem("scoreLevel", "70-79", "scoreLevel(75)", true))
        items.add(CoverageItem("scoreLevel", "80-89", "scoreLevel(89)", true))
        items.add(CoverageItem("scoreLevel", "90-100", "scoreLevel(90)、scoreLevel(100)", true))
        items.add(CoverageItem("scoreLevel", "score > 100", "scoreLevel(101)", true))
        items.add(CoverageItem("average", "空数组", "average([])", true))
        items.add(CoverageItem("average", "非空数组", "average([90,81])、average([100,99,97])", true))
        items.add(CoverageItem("countWords", "空串", "countWords(empty)", true))
        items.add(CoverageItem("countWords", "单个单词", "countWords(hello)", true))
        items.add(CoverageItem("countWords", "多个单词", "countWords(hello world)、countWords(one two three)", true))
        items.add(CoverageItem("countWords", "连续空格", "countWords(hello  world)", true))
        items.add(CoverageItem("countWords", "制表符/换行", "countWords(hello tab world)", true))
    }

    func printReport(): Unit {
        var covered = 0
        for (item in items) {
            let mark = if (item.covered) { "YES" } else { "NO" }
            println("[${mark}] ${item.feature} - ${item.branch}（${item.tests}）")
            if (item.covered) {
                covered++
            }
        }
        let percent = formatTwoDecimals(Float64(covered) * 100.0 / Float64(items.size))
        println("分支覆盖：${covered}/${items.size} = ${percent}%")
    }
}

main(): Int64 {
    println("===== AI 辅助测试与代码审查 =====")
    let review = ReviewAssistant()
    println("===== 1. AI 审查发现 =====")
    review.printReport()

    let buggy = BuggyScoreService()
    let fixed = FixedScoreService()

    println("===== 2. 修复前测试 =====")
    let before = runAndPrint(buggy, "修复前")
    println("===== 3. 修复后测试 =====")
    let after = runAndPrint(fixed, "修复后")

    println("===== 4. 分支覆盖检查 =====")
    let coverage = CoverageReport()
    coverage.printReport()

    println("===== 5. 实验结论 =====")
    println("AI 审查发现 ${review.findings.size} 个问题：Critical ${review.countBySeverity("Critical")}，High ${review.countBySeverity("High")}。")
    println("修复前通过 ${before.passed}/${before.total}，修复后通过 ${after.passed}/${after.total}。")
    println("审查发现与测试失败相互印证，但最终修复必须由人判断。")
    return 0
}

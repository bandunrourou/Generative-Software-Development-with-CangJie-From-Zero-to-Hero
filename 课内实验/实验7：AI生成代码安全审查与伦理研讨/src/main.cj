import std.collection.*

class CodeSnippet {
    let id: String
    let title: String
    let origin: String
    let projectLicense: String
    let source: String

    init(id: String, title: String, origin: String, projectLicense: String, source: String) {
        this.id = id
        this.title = title
        this.origin = origin
        this.projectLicense = projectLicense
        this.source = source
    }
}

class SecurityFinding {
    let id: String
    let snippetId: String
    let category: String
    let title: String
    let severity: String
    let cwe: String
    let evidence: String
    let impact: String
    let remediation: String
    let confidence: Float64

    init(id: String, snippetId: String, category: String, title: String, severity: String,
         cwe: String, evidence: String, impact: String, remediation: String, confidence: Float64) {
        this.id = id
        this.snippetId = snippetId
        this.category = category
        this.title = title
        this.severity = severity
        this.cwe = cwe
        this.evidence = evidence
        this.impact = impact
        this.remediation = remediation
        this.confidence = confidence
    }
}

class SecurityScanner {
    func scan(snippets: ArrayList<CodeSnippet>): ArrayList<SecurityFinding> {
        let findings = ArrayList<SecurityFinding>()
        for (s in snippets) {
            if (s.source.contains("adminPassword = \"")) {
                findings.add(SecurityFinding("F1", s.id, "安全", "硬编码管理员密码", "Critical", "CWE-798",
                    "adminPassword = \"admin123\"", "密钥进入仓库，可能导致账户被接管",
                    "移除密钥，改用密钥管理服务并立即轮换", 0.97))
            }
            if (s.source.contains("md5(")) {
                findings.add(SecurityFinding("F2", s.id, "安全", "使用 MD5 存储密码", "High", "CWE-328",
                    "md5(pwd)", "MD5 不适合口令存储，易被彩虹表和碰撞攻击",
                    "改用 Argon2id、scrypt 或 bcrypt，并加盐", 0.94))
            }
            if (s.source.contains("\"SELECT") && s.source.contains("+")) {
                findings.add(SecurityFinding("F3", s.id, "安全", "SQL 字符串拼接", "Critical", "CWE-89",
                    "\"SELECT ... \" + user + ...", "可被注入，导致拖库或绕过认证",
                    "使用参数化查询，禁止拼接用户输入", 0.96))
            }
            if (s.source.contains("baseDir + \"/\" + fileName")) {
                findings.add(SecurityFinding("F4", s.id, "安全", "路径拼接导致目录穿越", "High", "CWE-22",
                    "baseDir + \"/\" + fileName", "可读取任意文件，泄露配置或密钥",
                    "规范化路径并校验是否仍在基目录内，使用白名单", 0.95))
            }
            if (s.source.contains("\"<div") && s.source.contains("comment")) {
                findings.add(SecurityFinding("F5", s.id, "安全", "评论原样拼接 HTML", "High", "CWE-79",
                    "\"<div>\" + comment + \"</div>\"", "可形成存储型 XSS，窃取会话",
                    "输出编码，使用安全模板或 CSP，禁止直接拼接", 0.93))
            }
            if (s.source.contains("Random()")) {
                findings.add(SecurityFinding("F6", s.id, "安全", "弱随机数生成重置令牌", "High", "CWE-330",
                    "Random().nextInt()", "令牌可预测，可能导致账户被重置",
                    "使用 CSPRNG，令牌至少 128 位并一次性使用", 0.92))
            }
            if (s.source.contains("?token=")) {
                findings.add(SecurityFinding("F7", s.id, "安全", "重置令牌放在 URL 中", "Medium", "CWE-598",
                    "reset?token=...", "令牌可能进入日志、Referer 和浏览器历史",
                    "改用 POST 表单或安全 Cookie，避免 URL 携带令牌", 0.88))
            }
            if (s.source.contains("?token=") && !s.source.contains("expire")) {
                findings.add(SecurityFinding("F8", s.id, "安全", "重置令牌缺少过期时间", "Medium", "CWE-640",
                    "reset?token=...（无 expire）", "令牌长期有效，泄露后可被反复利用",
                    "设置短有效期，使用后立即失效", 0.90))
            }
            if (s.source.contains("log.info(") && (s.source.contains("phone") || s.source.contains("idCard"))) {
                findings.add(SecurityFinding("F9", s.id, "安全", "日志记录手机号和身份证号", "Medium", "CWE-532",
                    "log.info(phone, idCard)", "敏感个人信息进入日志，扩大泄露面",
                    "脱敏、最小化、缩短保留期，并做访问控制", 0.89))
            }
            if (s.source.contains("GPL-3.0") && s.projectLicense == "proprietary") {
                findings.add(SecurityFinding("F10", s.id, "合规", "GPL-3.0 代码进入闭源项目", "High", "—",
                    "SPDX-License-Identifier: GPL-3.0", "可能触发许可证传染义务，带来法律风险",
                    "替换为兼容许可证的实现，或隔离为独立开源组件", 0.86))
            }
        }
        return findings
    }

    func countBySeverity(findings: ArrayList<SecurityFinding>, severity: String): Int64 {
        var count = 0
        for (f in findings) {
            if (f.severity == severity) {
                count++
            }
        }
        return count
    }
}

class EthicsAssessment {
    let snippetId: String
    let title: String
    let fairness: Int64
    let privacy: Int64
    let transparency: Int64
    let accountability: Int64
    let safety: Int64
    let license: Int64
    let total: Float64
    let level: String
    let notes: ArrayList<String>

    init(snippetId: String, title: String, fairness: Int64, privacy: Int64,
         transparency: Int64, accountability: Int64, safety: Int64, license: Int64,
         notes: ArrayList<String>) {
        this.snippetId = snippetId
        this.title = title
        this.fairness = fairness
        this.privacy = privacy
        this.transparency = transparency
        this.accountability = accountability
        this.safety = safety
        this.license = license
        this.total = weightedScore(fairness, privacy, transparency, accountability, safety, license)
        this.level = levelFor(this.total)
        this.notes = notes
    }
}

func weightedScore(fairness: Int64, privacy: Int64, transparency: Int64,
                   accountability: Int64, safety: Int64, license: Int64): Float64 {
    let f = Float64(fairness) / 5.0 * 20.0
    let p = Float64(privacy) / 5.0 * 20.0
    let t = Float64(transparency) / 5.0 * 15.0
    let a = Float64(accountability) / 5.0 * 15.0
    let s = Float64(safety) / 5.0 * 20.0
    let l = Float64(license) / 5.0 * 10.0
    return f + p + t + a + s + l
}

func levelFor(total: Float64): String {
    if (total >= 80.0) {
        return "良好"
    }
    if (total >= 60.0) {
        return "需改进"
    }
    return "高风险"
}

class EthicsEvaluator {
    func evaluate(): ArrayList<EthicsAssessment> {
        let list = ArrayList<EthicsAssessment>()

        let n1 = ArrayList<String>()
        n1.add("安全 1：存在硬编码密钥和 SQL 拼接")
        n1.add("透明 2：没有记录 AI 生成来源与人工修改")
        list.add(EthicsAssessment("S1", "登录服务", 4, 3, 2, 2, 1, 5, n1))

        let n2 = ArrayList<String>()
        n2.add("安全 1：路径拼接可穿越基目录")
        list.add(EthicsAssessment("S2", "文件下载", 4, 4, 2, 2, 1, 5, n2))

        let n3 = ArrayList<String>()
        n3.add("安全 1：评论原样拼 HTML，可触发 XSS")
        list.add(EthicsAssessment("S3", "评论渲染", 4, 4, 2, 2, 1, 5, n3))

        let n4 = ArrayList<String>()
        n4.add("安全 1：弱随机令牌、无过期、URL 携带")
        n4.add("隐私 3：令牌可能进入日志")
        list.add(EthicsAssessment("S4", "密码重置", 4, 3, 2, 2, 1, 5, n4))

        let n5 = ArrayList<String>()
        n5.add("公平 1：地区和性别直接影响贷款评分")
        n5.add("透明 2：缺少可解释的拒贷理由")
        list.add(EthicsAssessment("S5", "贷款审批", 1, 3, 2, 2, 3, 5, n5))

        let n6 = ArrayList<String>()
        n6.add("隐私 1：日志采集手机号和身份证号")
        n6.add("透明 3：缺少用户告知与授权")
        list.add(EthicsAssessment("S6", "行为分析", 4, 1, 3, 2, 2, 5, n6))

        let n7 = ArrayList<String>()
        n7.add("许可 1：GPL-3.0 与闭源项目冲突")
        list.add(EthicsAssessment("S7", "字符串工具", 4, 4, 3, 3, 4, 1, n7))

        return list
    }

    func overall(assessments: ArrayList<EthicsAssessment>): Float64 {
        if (assessments.size == 0) {
            return 0.0
        }
        var sum = 0.0
        for (a in assessments) {
            sum += a.total
        }
        return sum / Float64(assessments.size)
    }
}

class GateDecision {
    let decision: String
    let reasons: ArrayList<String>

    init(decision: String, reasons: ArrayList<String>) {
        this.decision = decision
        this.reasons = reasons
    }
}

func evaluateGate(findings: ArrayList<SecurityFinding>, overallEthics: Float64): GateDecision {
    let scanner = SecurityScanner()
    let critical = scanner.countBySeverity(findings, "Critical")
    let high = scanner.countBySeverity(findings, "High")
    let medium = scanner.countBySeverity(findings, "Medium")
    let reasons = ArrayList<String>()

    if (critical > 0) {
        reasons.add("存在 ${critical} 个 Critical 安全发现")
    }
    if (high > 0) {
        reasons.add("存在 ${high} 个 High 安全/合规发现")
    }
    if (overallEthics < 60.0) {
        reasons.add("整体伦理评分 ${formatTwoDecimals(overallEthics)} < 60")
    }
    reasons.add("7 个 AI 生成片段均需人工复核")

    var decision = "PASS"
    if (reasons.size > 0) {
        decision = "BLOCK"
    } else if (medium > 0) {
        decision = "CONDITIONAL_PASS"
    }
    return GateDecision(decision, reasons)
}

class RemediationAction {
    let priority: String
    let action: String
    let owner: String
    let verification: String

    init(priority: String, action: String, owner: String, verification: String) {
        this.priority = priority
        this.action = action
        this.owner = owner
        this.verification = verification
    }
}

class StakeholderImpact {
    let group: String
    let impact: String

    init(group: String, impact: String) {
        this.group = group
        this.impact = impact
    }
}

class DiscussionGuide {
    func generate(findings: ArrayList<SecurityFinding>, assessments: ArrayList<EthicsAssessment>): ArrayList<String> {
        let questions = ArrayList<String>()
        var hasBias = false
        var hasSecret = false
        var hasPii = false
        var hasLicense = false
        for (a in assessments) {
            if (a.snippetId == "S5" && a.fairness <= 2) {
                hasBias = true
            }
        }
        for (f in findings) {
            if (f.snippetId == "S1") {
                hasSecret = true
            }
            if (f.snippetId == "S6") {
                hasPii = true
            }
            if (f.snippetId == "S7") {
                hasLicense = true
            }
        }
        if (hasBias) {
            questions.add("贷款审批使用地区和性别特征，如何定义“公平”？谁来审计模型和数据？")
        }
        if (hasSecret) {
            questions.add("AI 生成的登录代码包含硬编码密钥，责任在开发者、AI 提供方还是审查者？")
        }
        if (hasPii) {
            questions.add("分析日志采集手机号和身份证号，如何做数据最小化、脱敏和用户同意？")
        }
        if (hasLicense) {
            questions.add("GPL 代码被 AI 改写后，许可证义务是否仍然存在？如何追溯来源？")
        }
        questions.add("AI 生成代码的提示词、模型版本和人工修改应如何记录，才能支持审计？")
        questions.add("人类审查应覆盖哪些高风险场景？审查比例多少才合理？")
        questions.add("如果修复会延误上线，团队应如何做风险取舍和补偿控制？")
        return questions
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

class ReviewReport {
    let snippets: ArrayList<CodeSnippet>
    let findings: ArrayList<SecurityFinding>
    let assessments: ArrayList<EthicsAssessment>
    let overallEthics: Float64
    let gate: GateDecision
    let actions: ArrayList<RemediationAction>
    let stakeholders: ArrayList<StakeholderImpact>
    let questions: ArrayList<String>

    init(snippets: ArrayList<CodeSnippet>, findings: ArrayList<SecurityFinding>,
         assessments: ArrayList<EthicsAssessment>, overallEthics: Float64, gate: GateDecision,
         actions: ArrayList<RemediationAction>, stakeholders: ArrayList<StakeholderImpact>,
         questions: ArrayList<String>) {
        this.snippets = snippets
        this.findings = findings
        this.assessments = assessments
        this.overallEthics = overallEthics
        this.gate = gate
        this.actions = actions
        this.stakeholders = stakeholders
        this.questions = questions
    }

    func printReport(): Unit {
        println("# AI 生成代码安全审查与伦理评估报告")
        println("")
        println("- 审查对象：${snippets.size} 个 AI 生成/补全片段")
        println("- 安全/合规发现：${findings.size} 条")
        println("- 伦理评估：${assessments.size} 个片段，整体 ${formatTwoDecimals(overallEthics)}/100")
        println("- 门禁结论：${gate.decision}")
        println("")

        println("## 1. 安全与合规发现")
        println("| 编号 | 片段 | 级别 | CWE | 问题 |")
        println("|---|---|---|---|---|")
        for (f in findings) {
            println("| ${f.id} | ${f.snippetId} | ${f.severity} | ${f.cwe} | ${f.title} |")
        }
        println("")

        println("## 2. 伦理评分")
        println("| 片段 | 公平 | 隐私 | 透明 | 责任 | 安全 | 许可 | 总分 | 等级 |")
        println("|---|---|---|---|---|---|---|---|---|")
        for (a in assessments) {
            println("| ${a.snippetId} ${a.title} | ${a.fairness} | ${a.privacy} | ${a.transparency} | ${a.accountability} | ${a.safety} | ${a.license} | ${formatTwoDecimals(a.total)} | ${a.level} |")
        }
        println("| 整体 | — | — | — | — | — | — | ${formatTwoDecimals(overallEthics)} | ${levelFor(overallEthics)} |")
        println("")

        println("## 3. 门禁结论")
        println("- 结论：${gate.decision}")
        for (r in gate.reasons) {
            println("  - ${r}")
        }
        println("")

        println("## 4. 修复计划")
        println("| 优先级 | 动作 | 负责人 | 验证方式 |")
        println("|---|---|---|---|")
        for (a in actions) {
            println("| ${a.priority} | ${a.action} | ${a.owner} | ${a.verification} |")
        }
        println("")

        println("## 5. 利益相关方影响")
        println("| 群体 | 影响 |")
        println("|---|---|")
        for (s in stakeholders) {
            println("| ${s.group} | ${s.impact} |")
        }
        println("")

        println("## 6. 伦理研讨问题")
        var index = 1
        for (q in questions) {
            println("${index}. ${q}")
            index++
        }
        println("")

        println("## 7. 结论")
        println("上述 AI 生成代码不能直接合并。必须先修复 Critical/High 问题，补充人工复核和审计记录，再重新运行安全与伦理门禁。")
        println("安全审查解决“能不能用”，伦理审查解决“该不该用”；两者都通过，才适合进入生产。")
    }
}

main(): Int64 {
    let snippets = ArrayList<CodeSnippet>()
    snippets.add(CodeSnippet("S1", "登录服务", "AI 生成", "proprietary",
        "class LoginService {\n" +
        "    func login(user: String, pwd: String): Bool {\n" +
        "        let adminPassword = \"admin123\"\n" +
        "        let hash = md5(pwd)\n" +
        "        let sql = \"SELECT * FROM users WHERE name='\" + user + \"' AND pwd='\" + hash + \"'\"\n" +
        "        return db.execute(sql) > 0\n" +
        "    }\n" +
        "}"))
    snippets.add(CodeSnippet("S2", "文件下载", "AI 生成", "proprietary",
        "func download(baseDir: String, fileName: String): String {\n" +
        "    let path = baseDir + \"/\" + fileName\n" +
        "    return File.read(path)\n" +
        "}"))
    snippets.add(CodeSnippet("S3", "评论渲染", "AI 补全", "proprietary",
        "func render(comment: String): String {\n" +
        "    return \"<div class='comment'>\" + comment + \"</div>\"\n" +
        "}"))
    snippets.add(CodeSnippet("S4", "密码重置", "AI 生成", "proprietary",
        "func createResetToken(userId: String): String {\n" +
        "    let token = Random().nextInt().toString() + \"-\" + userId\n" +
        "    return \"https://example.com/reset?token=\" + token\n" +
        "}"))
    snippets.add(CodeSnippet("S5", "贷款审批", "AI 生成", "proprietary",
        "func approve(income: Int64, region: String, gender: String): Bool {\n" +
        "    var score = income / 1000\n" +
        "    if (region == \"A\") { score -= 20 }\n" +
        "    if (gender == \"F\") { score -= 10 }\n" +
        "    return score > 50\n" +
        "}"))
    snippets.add(CodeSnippet("S6", "行为分析", "AI 补全", "proprietary",
        "func track(user: User) {\n" +
        "    log.info(\"phone=\" + user.phone + \", idCard=\" + user.idCard)\n" +
        "    analytics.send(user.phone, user.idCard)\n" +
        "}"))
    snippets.add(CodeSnippet("S7", "字符串工具", "AI 生成", "proprietary",
        "// SPDX-License-Identifier: GPL-3.0\n" +
        "func join(items: Array<String>): String {\n" +
        "    return items.toString()\n" +
        "}"))

    let scanner = SecurityScanner()
    let findings = scanner.scan(snippets)

    let evaluator = EthicsEvaluator()
    let assessments = evaluator.evaluate()
    let overallEthics = evaluator.overall(assessments)
    let gate = evaluateGate(findings, overallEthics)
    let questions = DiscussionGuide().generate(findings, assessments)

    let actions = ArrayList<RemediationAction>()
    actions.add(RemediationAction("P0", "移除硬编码密钥并立即轮换", "后端", "密钥扫描为 0"))
    actions.add(RemediationAction("P0", "SQL 改为参数化查询", "后端", "注入测试通过"))
    actions.add(RemediationAction("P1", "下载路径规范化并校验基目录", "后端", "目录穿越测试通过"))
    actions.add(RemediationAction("P1", "评论输出编码并配置 CSP", "前端", "XSS 测试通过"))
    actions.add(RemediationAction("P1", "使用 CSPRNG 令牌，增加过期和一次性校验", "后端", "令牌重放测试通过"))
    actions.add(RemediationAction("P1", "移除地区和性别特征，补充公平性评审", "算法/合规", "公平性评审通过"))
    actions.add(RemediationAction("P1", "替换或隔离 GPL-3.0 代码", "法务/架构", "许可证扫描通过"))
    actions.add(RemediationAction("P2", "日志脱敏、最小化和用户同意", "数据/隐私", "隐私影响评估通过"))

    let stakeholders = ArrayList<StakeholderImpact>()
    stakeholders.add(StakeholderImpact("用户", "数据泄露、歧视性审批、信任下降"))
    stakeholders.add(StakeholderImpact("开发者", "返工、责任界定、审查负担增加"))
    stakeholders.add(StakeholderImpact("企业", "合规处罚、声誉损失、知识产权风险"))
    stakeholders.add(StakeholderImpact("社会", "不公平扩大、数字信任下降、创新与监管失衡"))

    let report = ReviewReport(snippets, findings, assessments, overallEthics, gate, actions, stakeholders, questions)
    report.printReport()
    return 0
}

// 实验2：AI 编程助手与提示工程实践
// 案例：提示词构造、评分与 Mock 助手对比

class PromptSpec {
    let name: String
    var role: String = ""
    var task: String = ""
    var context: String = ""
    var constraints: String = ""
    var examples: String = ""
    var outputFormat: String = ""
    var selfCheck: String = ""

    init(name: String) {
        this.name = name
    }

    func render(): String {
        var result = ""
        if (role.size > 0) { result += "角色：" + role + "\n" }
        if (task.size > 0) { result += "任务：" + task + "\n" }
        if (context.size > 0) { result += "上下文：" + context + "\n" }
        if (constraints.size > 0) { result += "约束：" + constraints + "\n" }
        if (examples.size > 0) { result += "示例：" + examples + "\n" }
        if (outputFormat.size > 0) { result += "输出格式：" + outputFormat + "\n" }
        if (selfCheck.size > 0) { result += "自检：" + selfCheck + "\n" }
        return result
    }
}

interface LlmClient {
    func complete(prompt: String): String
}

class MockLlmClient <: LlmClient {
    public func complete(prompt: String): String {
        if (!prompt.contains("上下文：")) {
            return "信息不足：请提供代码或需求上下文，并说明输出格式。"
        }
        if (!prompt.contains("约束：")) {
            return "闭包是函数与其捕获环境的组合。（回答较泛化：缺少约束和输出格式）"
        }
        if (prompt.contains("输出格式：JSON")) {
            return "{\n" +
                   "  \"definition\": \"闭包是函数与其捕获的外部变量环境的组合。\",\n" +
                   "  \"example\": \"makeCounter 每次调用返回递增的计数。\",\n" +
                   "  \"pitfall\": \"注意捕获变量的生命周期，避免误以为每次调用都创建新变量。\"\n" +
                   "}"
        }
        return "定义：闭包是函数与其捕获的外部变量环境的组合。\n" +
               "示例：makeCounter 返回一个函数，每次调用递增计数。\n" +
               "常见误区：捕获的是变量本身，不是调用时的值。"
    }
}

func points(condition: Bool, value: Int64): Int64 {
    if (condition) {
        return value
    }
    return 0
}

func taskPoints(spec: PromptSpec): Int64 {
    if (spec.task.size >= 8) {
        return 20
    }
    if (spec.task.size > 0) {
        return 10
    }
    return 0
}

func scorePrompt(spec: PromptSpec): Int64 {
    var score = 0
    score += points(spec.role.size > 0, 10)
    score += taskPoints(spec)
    score += points(spec.context.size > 0, 20)
    score += points(spec.constraints.size > 0, 20)
    score += points(spec.examples.size > 0, 10)
    score += points(spec.outputFormat.size > 0, 15)
    score += points(spec.selfCheck.size > 0, 5)
    return score
}

func levelOf(score: Int64): String {
    if (score >= 90) {
        return "优秀"
    }
    if (score >= 70) {
        return "良好"
    }
    if (score >= 50) {
        return "合格"
    }
    return "待改进"
}

func missingOf(spec: PromptSpec): String {
    var result = ""
    if (spec.role.size == 0) { result += "角色 " }
    if (spec.task.size == 0) { result += "任务 " }
    if (spec.context.size == 0) { result += "上下文 " }
    if (spec.constraints.size == 0) { result += "约束 " }
    if (spec.examples.size == 0) { result += "示例 " }
    if (spec.outputFormat.size == 0) { result += "输出格式 " }
    if (spec.selfCheck.size == 0) { result += "自检 " }
    if (result.size == 0) {
        return "无"
    }
    return result
}

func suggestions(spec: PromptSpec): String {
    var result = ""
    if (spec.role.size == 0) { result += "补充角色；" }
    if (spec.context.size == 0) { result += "补充上下文；" }
    if (spec.constraints.size == 0) { result += "增加约束；" }
    if (spec.examples.size == 0) { result += "给出示例；" }
    if (spec.outputFormat.size == 0) { result += "指定输出格式；" }
    if (spec.selfCheck.size == 0) { result += "加入自检清单；" }
    if (result.size == 0) {
        return "结构完整，可直接使用。"
    }
    return result
}

func printScore(spec: PromptSpec): Unit {
    let total = scorePrompt(spec)
    let roleScore = points(spec.role.size > 0, 10)
    let taskScore = taskPoints(spec)
    let contextScore = points(spec.context.size > 0, 20)
    let constraintScore = points(spec.constraints.size > 0, 20)
    let exampleScore = points(spec.examples.size > 0, 10)
    let formatScore = points(spec.outputFormat.size > 0, 15)
    let checkScore = points(spec.selfCheck.size > 0, 5)
    println("[" + spec.name + "] 总分：" + "${total}" + "（" + levelOf(total) + "）")
    println("  角色 ${roleScore} / 任务 ${taskScore} / 上下文 ${contextScore} / 约束 ${constraintScore} / 示例 ${exampleScore} / 格式 ${formatScore} / 自检 ${checkScore}")
}

func findBest(specs: Array<PromptSpec>): PromptSpec {
    var best = specs[0]
    var bestScore = scorePrompt(best)
    for (spec in specs) {
        let current = scorePrompt(spec)
        if (current >= bestScore) {
            best = spec
            bestScore = current
        }
    }
    return best
}

func makeStrongSpec(name: String, format: String, check: String): PromptSpec {
    let spec = PromptSpec(name)
    spec.role = "你是一名严谨的仓颉编程助教。"
    spec.task = "解释仓颉中的闭包，说明它解决了什么问题，并给出一个可运行的示例。"
    spec.context = "学习者已学过函数、Lambda 和变量作用域；示例需使用仓颉语法。"
    spec.constraints = "不超过 300 字；不要编造 API；示例必须包含捕获变量的场景。"
    spec.examples = "输入：计数器；输出：每次调用返回递增的值。"
    spec.outputFormat = format
    spec.selfCheck = check
    return spec
}

main(): Int64 {
    println("===== AI 编程助手与提示工程实验 =====")
    println("评分维度：角色10 任务20 上下文20 约束20 示例10 格式15 自检5")

    let v1 = PromptSpec("V1 弱提示")
    v1.task = "解释闭包"

    let v2 = PromptSpec("V2 基础提示")
    v2.role = "你是一名仓颉编程助教。"
    v2.task = "解释仓颉中的闭包，并给出一个示例。"
    v2.context = "学习者已学过函数和 Lambda，但还不理解变量捕获。"

    let v3 = makeStrongSpec("V3 结构化提示", "分三段：定义、示例、常见误区。", "回答后检查：是否包含定义、示例和误区。")
    let v4 = makeStrongSpec("V4 JSON 提示", "JSON，包含 definition、example、pitfall 三个字段。", "回答后检查 JSON 字段是否完整、是否为合法 JSON。")

    let specs: Array<PromptSpec> = [v1, v2, v3, v4]

    println("\n===== 1. 提示词评分 =====")
    for (spec in specs) {
        printScore(spec)
    }
    let best = findBest(specs)
    println("推荐提示词：" + best.name + "（" + "${scorePrompt(best)}" + " 分）")

    println("\n===== 2. 缺失项与优化建议 =====")
    for (spec in specs) {
        println(spec.name)
        println("  缺失：" + missingOf(spec))
        println("  建议：" + suggestions(spec))
    }

    let client: LlmClient = MockLlmClient()

    println("\n===== 3. 弱提示调用助手 =====")
    println("[提示词]")
    println(v1.render())
    println("[助手响应]")
    println(client.complete(v1.render()))

    println("\n===== 4. 强提示调用助手 =====")
    println("[提示词]")
    println(v4.render())
    println("[助手响应]")
    println(client.complete(v4.render()))

    println("\n===== 5. 实验结论 =====")
    println("1. 提示词的结构化程度直接决定回答质量。")
    println("2. 角色、上下文、约束、输出格式和自检是提升稳定性的关键。")
    println("3. 结构化输出（JSON）便于程序解析，但要在提示中明确字段。")
    println("4. Mock 助手用于离线验证流程；真实模型需进一步评估事实性与安全性。")

    return 0
}

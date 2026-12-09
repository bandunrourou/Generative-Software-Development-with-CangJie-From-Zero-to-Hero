// 实验1：仓颉语言基础编程练习
// 案例：学生信息与成绩处理
// 运行方式：cjpm run（推荐）或 cjc main.cj -o experiment1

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

func grade(score: Int64): String {
    if (score < 0 || score > 100) {
        return "无效成绩"
    }
    match (score / 10) {
        case 10 | 9 => "优秀"
        case 8 => "良好"
        case 7 => "中等"
        case 6 => "及格"
        case _ => "不及格"
    }
}

func printStudentInfo(): Unit {
    let name: String = "张同学"
    let studentId: String = "20260001"
    let age: Int64 = 19
    let height: Float64 = 1.75
    let isUndergraduate: Bool = true
    var completedCredits: Int64 = 12

    println("===== 1. 个人信息 =====")
    println("姓名：${name}")
    println("学号：${studentId}")
    println("年龄：${age}")
    println("身高：${height} 米")
    println("是否本科生：${isUndergraduate}")
    println("已完成学分：${completedCredits}")
    completedCredits += 3
    println("增加 3 学分后：${completedCredits}")
}

func analyzeScores(): Unit {
    let scores: Array<Int64> = [90, 85, 78, 92, 88]
    var total: Int64 = 0
    var maxScore: Int64 = scores[0]
    var minScore: Int64 = scores[0]

    for (score in scores) {
        total += score
        if (score > maxScore) {
            maxScore = score
        }
        if (score < minScore) {
            minScore = score
        }
    }

    let average: Float64 = Float64(total) / Float64(scores.size)

    println("===== 2. 成绩分析 =====")
    for (i in 0..scores.size) {
        println("第 ${i + 1} 门：${scores[i]} 分，等级：${grade(scores[i])}")
    }
    println("总分：${total}")
    println("平均分：${formatTwoDecimals(average)}")
    println("最高分：${maxScore}")
    println("最低分：${minScore}")
}

func printMultiplicationTable(): Unit {
    println("===== 3. 九九乘法表 =====")
    for (i in 1..10) {
        var line: String = ""
        for (j in 1..(i + 1)) {
            line += "${j}×${i}=${i * j}  "
        }
        println(line)
    }
}

func countCharacters(text: String): Unit {
    let runes = text.toRuneArray()
    var letters: Int64 = 0
    var digits: Int64 = 0
    var others: Int64 = 0
    for (c in runes) {
        if ((c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z')) {
            letters++
        } else if (c >= r'0' && c <= r'9') {
            digits++
        } else {
            others++
        }
    }
    println("===== 4. 字符串统计 =====")
    println("文本：${text}")
    println("字符总数：${runes.size}")
    println("英文字母：${letters}")
    println("数字：${digits}")
    println("其他字符（空格/汉字/标点）：${others}")
}

func classifyNumber(n: Int64): String {
    if (n > 0) {
        return "正数"
    } else if (n < 0) {
        return "负数"
    } else {
        return "零"
    }
}

func isEven(n: Int64): Bool {
    return n % 2 == 0
}

func parityText(n: Int64): String {
    if (isEven(n)) {
        return "偶数"
    } else {
        return "奇数"
    }
}

func countdown(n: Int64): Unit {
    println("===== 6. 倒计时 =====")
    var i: Int64 = n
    while (i > 0) {
        print("${i} ")
        i--
    }
    println("发射！")
}

main(): Int64 {
    printStudentInfo()
    analyzeScores()
    printMultiplicationTable()
    countCharacters("Cangjie 2026 编程")
    println("===== 5. 数字分类 =====")
    let numbers: Array<Int64> = [-2, 0, 7]
    for (n in numbers) {
        println("${n}：${classifyNumber(n)}，${parityText(n)}")
    }
    countdown(3)
    return 0
}

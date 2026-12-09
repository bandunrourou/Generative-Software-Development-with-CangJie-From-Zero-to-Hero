import std.collection.*

class Student {
    let id: String
    let name: String
    var score: Int64

    init(id: String, name: String, score: Int64) {
        this.id = id
        this.name = name
        this.score = score
    }
}

class StudentManager {
    let students = ArrayList<Student>()

    func count(): Int64 {
        return students.size
    }

    func indexOf(id: String): Int64 {
        for (i in 0..students.size) {
            if (students[i].id == id) {
                return i
            }
        }
        return -1
    }

    func add(id: String, name: String, score: Int64): String {
        if (id.size == 0) {
            return "添加失败：学号不能为空"
        }
        if (name.size == 0) {
            return "添加失败：姓名不能为空"
        }
        if (score < 0 || score > 100) {
            return "添加失败：成绩必须在 0-100 之间"
        }
        if (indexOf(id) >= 0) {
            return "添加失败：学号已存在"
        }
        students.add(Student(id, name, score))
        return "添加成功：${id} ${name} ${score}"
    }

    func updateScore(id: String, newScore: Int64): String {
        let index = indexOf(id)
        if (index < 0) {
            return "更新失败：学号不存在"
        }
        if (newScore < 0 || newScore > 100) {
            return "更新失败：成绩必须在 0-100 之间"
        }
        students[index].score = newScore
        return "更新成功：${id} 的新成绩为 ${newScore}"
    }

    func remove(id: String): String {
        let index = indexOf(id)
        if (index < 0) {
            return "删除失败：学号不存在"
        }
        let removed = students[index]
        students.remove(at: index)
        return "删除成功：${removed.id} ${removed.name}"
    }

    func findScore(id: String): Int64 {
        let index = indexOf(id)
        if (index < 0) {
            return -1
        }
        return students[index].score
    }

    func listAll(): Unit {
        println("学号\t姓名\t成绩")
        for (s in students) {
            println("${s.id}\t${s.name}\t${s.score}")
        }
    }

    func total(): Int64 {
        var sum = 0
        for (s in students) {
            sum += s.score
        }
        return sum
    }

    func average(): Float64 {
        if (students.size == 0) {
            return 0.0
        }
        return Float64(total()) / Float64(students.size)
    }

    func maxStudent(): Student {
        var result = students[0]
        for (s in students) {
            if (s.score > result.score) {
                result = s
            }
        }
        return result
    }

    func minStudent(): Student {
        var result = students[0]
        for (s in students) {
            if (s.score < result.score) {
                result = s
            }
        }
        return result
    }

    func printStatistics(): Unit {
        if (students.size == 0) {
            println("暂无学生数据")
            return
        }
        let maxS = maxStudent()
        let minS = minStudent()
        println("人数：${students.size}")
        println("总分：${total()}")
        println("平均分：${formatTwoDecimals(average())}")
        println("最高分：${maxS.name}（${maxS.score}）")
        println("最低分：${minS.name}（${minS.score}）")
    }

    func sortedByScoreDesc(): ArrayList<Student> {
        let sorted = ArrayList<Student>()
        for (s in students) {
            sorted.add(s)
        }
        for (i in 0..sorted.size) {
            for (j in 0..(sorted.size - i - 1)) {
                if (sorted[j].score < sorted[j + 1].score) {
                    let tmp = sorted[j]
                    sorted[j] = sorted[j + 1]
                    sorted[j + 1] = tmp
                }
            }
        }
        return sorted
    }

    func printRanking(): Unit {
        if (students.size == 0) {
            println("暂无学生数据")
            return
        }
        let sorted = sortedByScoreDesc()
        for (i in 0..sorted.size) {
            println("第 ${i + 1} 名：${sorted[i].name}（${sorted[i].score}）")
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

func check(name: String, condition: Bool): Unit {
    if (condition) {
        println("PASS ${name}")
    } else {
        println("FAIL ${name}")
    }
}

func runSelfTests(): Unit {
    println("===== 6. 自测 =====")
    let m = StudentManager()
    check("空管理器平均分为0", m.average() == 0.0)
    check("添加合法学生", m.add("T001", "测试甲", 88).contains("成功"))
    check("拒绝重复学号", m.add("T001", "测试乙", 90).contains("失败"))
    check("拒绝非法成绩", m.add("T002", "测试乙", 101).contains("失败"))
    check("更新成绩", m.updateScore("T001", 95).contains("成功"))
    check("查询更新结果", m.findScore("T001") == 95)
    check("删除学生", m.remove("T001").contains("成功"))
    check("删除后数量为0", m.count() == 0)
    check("删除不存在学生", m.remove("T999").contains("失败"))
    println("自测完成")
}

main(): Int64 {
    println("===== AI 辅助仓颉应用开发：学生成绩管理 =====")
    let manager = StudentManager()

    println("===== 1. 添加学生 =====")
    println(manager.add("S001", "张三", 92))
    println(manager.add("S002", "李四", 85))
    println(manager.add("S003", "王五", 78))
    println(manager.add("S004", "赵六", 90))
    println(manager.add("S002", "重复", 60))
    println(manager.add("S005", "钱七", 120))
    println(manager.add("", "空白", 80))

    println("===== 2. 学生列表 =====")
    manager.listAll()

    println("===== 3. 成绩统计 =====")
    manager.printStatistics()

    println("===== 4. 成绩排名 =====")
    manager.printRanking()

    println("===== 5. 更新与删除 =====")
    println(manager.updateScore("S003", 95))
    println(manager.remove("S002"))
    manager.listAll()

    runSelfTests()

    println("===== 7. 实验结论 =====")
    println("AI 生成代码必须经过审查、测试和运行验证。")
    println("业务规则应集中在 Manager 中，便于测试和复用。")
    println("边界条件（重复学号、非法成绩、空列表）必须显式处理。")
    return 0
}

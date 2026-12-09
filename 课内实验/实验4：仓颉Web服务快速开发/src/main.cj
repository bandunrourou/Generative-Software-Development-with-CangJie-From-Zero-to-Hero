import std.net.*
import std.sync.*
import std.collection.*
import std.convert.*

let PORT: UInt16 = 8080
let MAX_REQUESTS: Int64 = 10
let JSON_TYPE: String = "application/json; charset=utf-8"
let HTML_TYPE: String = "text/html; charset=utf-8"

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

class StudentStore {
    let students = ArrayList<Student>()

    init() {
        students.add(Student("S001", "Alice", 92))
        students.add(Student("S002", "Bob", 85))
        students.add(Student("S003", "Cara", 78))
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
            return "id 不能为空"
        }
        if (name.size == 0) {
            return "name 不能为空"
        }
        if (score < 0 || score > 100) {
            return "score 必须在 0-100 之间"
        }
        if (indexOf(id) >= 0) {
            return "id 已存在"
        }
        students.add(Student(id, name, score))
        return ""
    }

    func updateScore(id: String, newScore: Int64): String {
        let index = indexOf(id)
        if (index < 0) {
            return "学生不存在"
        }
        if (newScore < 0 || newScore > 100) {
            return "score 必须在 0-100 之间"
        }
        students[index].score = newScore
        return ""
    }

    func remove(id: String): Bool {
        let index = indexOf(id)
        if (index < 0) {
            return false
        }
        students.remove(at: index)
        return true
    }

    func studentJson(s: Student): String {
        return "{\"id\":\"" + s.id + "\",\"name\":\"" + s.name + "\",\"score\":" + "${s.score}" + "}"
    }

    func findJson(id: String): String {
        let index = indexOf(id)
        if (index < 0) {
            return ""
        }
        return studentJson(students[index])
    }

    func listJson(): String {
        var result = "{\"code\":0,\"count\":" + "${students.size}" + ",\"data\":["
        for (i in 0..students.size) {
            if (i > 0) {
                result += ","
            }
            result += studentJson(students[i])
        }
        result += "]}"
        return result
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

    func statsJson(): String {
        if (students.size == 0) {
            return "{\"code\":0,\"data\":{\"count\":0,\"total\":0,\"average\":0.00}}"
        }
        let maxS = maxStudent()
        let minS = minStudent()
        return "{\"code\":0,\"data\":{\"count\":" + "${students.size}" +
               ",\"total\":" + "${total()}" +
               ",\"average\":" + formatTwoDecimals(average()) +
               ",\"max\":{\"name\":\"" + maxS.name + "\",\"score\":" + "${maxS.score}" + "}" +
               ",\"min\":{\"name\":\"" + minS.name + "\",\"score\":" + "${minS.score}" + "}}}"
    }
}

class HttpResult {
    let status: String
    let contentType: String
    let body: String

    init(status: String, contentType: String, body: String) {
        this.status = status
        this.contentType = contentType
        this.body = body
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

func errorJson(code: Int64, message: String): String {
    return "{\"code\":" + "${code}" + ",\"message\":\"" + message + "\"}"
}

func healthJson(): String {
    return "{\"status\":\"ok\",\"service\":\"student-api\",\"version\":\"1.0.0\"}"
}

func indexHtml(): String {
    return "<!doctype html><html><head><meta charset=\"utf-8\"><title>Student API</title></head>" +
           "<body><h1>Student API</h1><p>GET /health</p><p>GET /api/students</p>" +
           "<p>GET /api/students/{id}</p><p>GET /api/stats</p>" +
           "<p>POST /api/students?id=S005&amp;name=David&amp;score=88</p>" +
           "<p>PUT /api/students/S003?score=95</p><p>DELETE /api/students/S002</p></body></html>"
}

func queryParam(query: String, key: String): String {
    if (query.size == 0) {
        return ""
    }
    let pairs = query.split("&")
    for (pair in pairs) {
        let kv = pair.split("=")
        if (kv.size == 2 && kv[0] == key) {
            return kv[1]
        }
    }
    return ""
}

func readRequest(client: TcpSocket): String {
    var request = ""
    let buffer = Array<Byte>(4096, repeat: 0)
    while (true) {
        let n = client.read(buffer)
        if (n <= 0) {
            break
        }
        request += String.fromUtf8(buffer[0..n])
        if (request.contains("\r\n\r\n")) {
            break
        }
    }
    return request
}

func httpResponse(status: String, contentType: String, body: String): String {
    return "HTTP/1.1 " + status + "\r\n" +
           "Content-Type: " + contentType + "\r\n" +
           "Content-Length: " + "${body.size}" + "\r\n" +
           "Connection: close\r\n" +
           "\r\n" + body
}

func handleRequest(request: String, store: StudentStore): HttpResult {
    if (request.size == 0) {
        return HttpResult("400 Bad Request", JSON_TYPE, errorJson(400, "empty request"))
    }
    let lines = request.split("\r\n")
    let parts = lines[0].split(" ")
    if (parts.size < 2) {
        return HttpResult("400 Bad Request", JSON_TYPE, errorJson(400, "bad request line"))
    }
    let method = parts[0]
    let target = parts[1]
    var path = target
    var query = ""
    if (target.contains("?")) {
        let segs = target.split("?")
        path = segs[0]
        if (segs.size > 1) {
            query = segs[1]
        }
    }

    if (method == "GET" && path == "/health") {
        return HttpResult("200 OK", JSON_TYPE, healthJson())
    }
    if (method == "GET" && path == "/") {
        return HttpResult("200 OK", HTML_TYPE, indexHtml())
    }
    if (method == "GET" && path == "/api/students") {
        return HttpResult("200 OK", JSON_TYPE, store.listJson())
    }
    if (method == "GET" && path == "/api/stats") {
        return HttpResult("200 OK", JSON_TYPE, store.statsJson())
    }
    if (method == "GET" && path.contains("/api/students/")) {
        let id = path.split("/")[3]
        let json = store.findJson(id)
        if (json.size == 0) {
            return HttpResult("404 Not Found", JSON_TYPE, errorJson(404, "student not found"))
        }
        return HttpResult("200 OK", JSON_TYPE, "{\"code\":0,\"data\":" + json + "}")
    }
    if (method == "POST" && path == "/api/students") {
        let id = queryParam(query, "id")
        let name = queryParam(query, "name")
        let scoreText = queryParam(query, "score")
        if (scoreText.size == 0) {
            return HttpResult("400 Bad Request", JSON_TYPE, errorJson(400, "score is required"))
        }
        var score = 0
        try {
            score = Int64.parse(scoreText)
        } catch (e: Exception) {
            return HttpResult("400 Bad Request", JSON_TYPE, errorJson(400, "score must be an integer"))
        }
        let msg = store.add(id, name, score)
        if (msg.size > 0) {
            return HttpResult("400 Bad Request", JSON_TYPE, errorJson(400, msg))
        }
        return HttpResult("201 Created", JSON_TYPE,
            "{\"code\":0,\"message\":\"created\",\"data\":" + store.findJson(id) + "}")
    }
    if (method == "PUT" && path.contains("/api/students/")) {
        let id = path.split("/")[3]
        let scoreText = queryParam(query, "score")
        if (scoreText.size == 0) {
            return HttpResult("400 Bad Request", JSON_TYPE, errorJson(400, "score is required"))
        }
        var score = 0
        try {
            score = Int64.parse(scoreText)
        } catch (e: Exception) {
            return HttpResult("400 Bad Request", JSON_TYPE, errorJson(400, "score must be an integer"))
        }
        let msg = store.updateScore(id, score)
        if (msg.size > 0) {
            return HttpResult("400 Bad Request", JSON_TYPE, errorJson(400, msg))
        }
        return HttpResult("200 OK", JSON_TYPE,
            "{\"code\":0,\"message\":\"updated\",\"data\":" + store.findJson(id) + "}")
    }
    if (method == "DELETE" && path.contains("/api/students/")) {
        let id = path.split("/")[3]
        if (!store.remove(id)) {
            return HttpResult("404 Not Found", JSON_TYPE, errorJson(404, "student not found"))
        }
        return HttpResult("200 OK", JSON_TYPE,
            "{\"code\":0,\"message\":\"deleted\",\"id\":\"" + id + "\"}")
    }
    return HttpResult("404 Not Found", JSON_TYPE, errorJson(404, "route not found"))
}

func runServer(maxRequests: Int64, ready: SyncCounter): Unit {
    try (server = TcpServerSocket(bindAt: PORT)) {
        server.bind()
        ready.dec()
        println("Server listening on http://127.0.0.1:${PORT}")
        let store = StudentStore()
        for (i in 0..maxRequests) {
            try (client = server.accept()) {
                let request = readRequest(client)
                let result = handleRequest(request, store)
                let response = httpResponse(result.status, result.contentType, result.body)
                client.write(response.toArray())
                if (request.size > 0) {
                    let firstLine = request.split("\r\n")[0]
                    println("[${i + 1}] ${firstLine} -> ${result.status}")
                }
            }
        }
        println("Server stopped after ${maxRequests} requests.")
    }
}

func sendRequest(method: String, target: String): String {
    var result = ""
    try (socket = TcpSocket("127.0.0.1", PORT)) {
        socket.connect()
        let request = method + " " + target + " HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n"
        socket.write(request.toArray())
        let buffer = Array<Byte>(8192, repeat: 0)
        while (true) {
            let n = socket.read(buffer)
            if (n <= 0) {
                break
            }
            result += String.fromUtf8(buffer[0..n])
        }
    }
    return result
}

func responseStatus(response: String): String {
    let lines = response.split("\r\n")
    if (lines.size > 0) {
        return lines[0]
    }
    return ""
}

func responseBody(response: String): String {
    let parts = response.split("\r\n\r\n")
    if (parts.size >= 2) {
        return parts[1]
    }
    return ""
}

func demo(method: String, target: String): Unit {
    let response = sendRequest(method, target)
    println("")
    println(">>> ${method} ${target}")
    println(responseStatus(response))
    println(responseBody(response))
}

main(): Int64 {
    println("===== 仓颉 Web 服务快速开发：学生成绩 API =====")
    let ready = SyncCounter(1)
    let future = spawn {
        runServer(MAX_REQUESTS, ready)
    }
    ready.waitUntilZero()

    demo("GET", "/health")
    demo("GET", "/")
    demo("GET", "/api/students")
    demo("GET", "/api/students/S001")
    demo("POST", "/api/students?id=S005&name=David&score=88")
    demo("PUT", "/api/students/S003?score=95")
    demo("DELETE", "/api/students/S002")
    demo("GET", "/api/students")
    demo("GET", "/api/stats")
    demo("GET", "/not-found")

    future.get()
    println("")
    println("===== 实验结论 =====")
    println("HTTP 服务 = TCP 连接 + 请求解析 + 路由 + 响应构造。")
    println("JSON 响应必须带 Content-Type 和正确的 Content-Length。")
    println("业务规则、HTTP 状态码和错误信息要分层处理。")
    return 0
}

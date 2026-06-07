# 4. DeepSeek API集成与流式输出实现

---

## API客户端封装

支持：

```
class DeepSeekApi
```

参数：

```
baseUrl
apiKey
timeout
```

例如：

```
https://api.deepseek.com/v1
```

未来切换代理：

```
https://your-proxy.com/v1
```

无需修改业务代码。

---

## 请求格式

```
{
  "model":"deepseek-chat",
  "messages":[
    {
      "role":"user",
      "content":"你好"
    }
  ],
  "stream":true
}
```

---

## SSE流监听

核心思路：

```text
Dio
 ↓
ResponseType.stream
 ↓
UTF8Decoder
 ↓
LineSplitter
 ↓
解析data:
 ↓
实时更新UI
```

关键逻辑：

```text
收到token
↓
拼接字符串
↓
notifyListeners()
↓
页面刷新
```

---

## UI绑定方案

推荐：

```text
Provider
+
Consumer
```

而不是：

```text
FutureBuilder
```

因为：

```text
FutureBuilder无法处理持续流
```

---

## 流式输出效果

例如返回：

```text
Flutter
很
适合
开发
AI应用
```

界面显示：

```text
F
Fl
Flu
Flut
Flutt
Flutter
...
```

最终形成完整回答。

---

## Mock流式方案

开发阶段无需API：

```dart
MockStreamService
```

模拟：

```text
这是一段模拟回复内容
```

拆分：

```text
这
是
一
段
模
拟
回
复
...
```

每隔：

```
50ms
```

发送一次。

效果与真实SSE一致。

---



## 浅色主题

GPT网页版风格：

```text
背景:
#FFFFFF

用户消息:
#DCF8C6

AI消息:
#F5F5F5
```

---

## 深色主题

GPT Dark Mode风格：

```text
背景:
#202123

聊天区域:
#343541

用户消息:
#2A2B32

AI消息:
#444654
```

---

## 消息气泡组件

组件：

```text
MessageBubble
```

区分：

```dart
enum MessageRole {
  user,
  assistant
}
```

显示：

```text
用户
    靠右
    绿色气泡

AI
    靠左
    灰色气泡
```

支持：

```text
Markdown
代码块
复制按钮
流式更新
```

---

## 输入栏组件

结构：

```text
┌────────────────────┐
│ TextField     Send │
└────────────────────┘
```

支持：

```text
自动增高
最大6行
发送按钮状态控制
```

---

## 侧边栏组件

结构：

```text
+ New Chat

Today
  Flutter学习
  DeepSeek接入

Yesterday
  Provider问题

Last 7 Days
  项目规划
```

时间分组：

```
Today
Yesterday
Last 7 Days
Older
```

---
/// 可携带用户可读错误说明的异常接口（自定义 AI 错误/流内错误共用）。
library;

abstract interface class AiErrorMessage {
  String? get message;
}

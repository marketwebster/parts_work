import 'package:flutter/services.dart';

const _channel = MethodChannel('parts_work/share');

/// Opens the Android share sheet with the conversation as plain text.
Future<void> shareConversationText({
  required String text,
  required String subject,
}) {
  return _channel.invokeMethod<void>('shareText', {
    'text': text,
    'subject': subject,
  });
}

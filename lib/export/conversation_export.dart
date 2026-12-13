import 'package:intl/intl.dart';
import 'package:parts_work/data/models.dart';

String exportConversation({
  required String title,
  required List<Part> parts,
  required List<ChatMessage> messages,
}) {
  final stamp = DateFormat('d MMM yyyy, h:mm a');
  final buffer = StringBuffer()
    ..writeln(title.trim())
    ..writeln()
    ..writeln('Parts');
  final orderedParts = [...parts]
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  for (final part in orderedParts) {
    buffer.writeln('- ${part.name}');
  }
  buffer.writeln();
  if (messages.isEmpty) {
    buffer.writeln('No messages yet.');
  } else {
    final orderedMessages = [...messages]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final message in orderedMessages) {
      buffer
        ..writeln(stamp.format(message.createdAt))
        ..writeln(message.partName)
        ..writeln(message.body.trim())
        ..writeln();
    }
  }
  return buffer.toString().trimRight();
}

String exportFileName(String title) {
  final slug = title
      .trim()
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final shortened = slug.length > 48 ? slug.substring(0, 48) : slug;
  return '${shortened.isEmpty ? 'conversation' : shortened}.txt';
}

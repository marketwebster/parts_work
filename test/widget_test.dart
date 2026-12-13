import 'package:flutter_test/flutter_test.dart';
import 'package:parts_work/data/models.dart';
import 'package:parts_work/export/conversation_export.dart';

void main() {
  test('export includes the title, parts, and messages in order', () {
    final text = exportConversation(
      title: 'Understanding My Procrastination',
      parts: const [
        Part(
          id: 2,
          conversationId: 1,
          name: 'The Worried One',
          colorIndex: 1,
          tailDirection: 1,
          sortOrder: 1,
        ),
        Part(
          id: 1,
          conversationId: 1,
          name: 'The Protector',
          colorIndex: 0,
          tailDirection: 0,
          sortOrder: 0,
        ),
      ],
      messages: [
        ChatMessage(
          id: 1,
          partId: 1,
          partName: 'The Protector',
          colorIndex: 0,
          tailDirection: 0,
          body: "I don't want you to get hurt.",
          createdAt: DateTime.utc(1970, 1, 1, 12),
        ),
        ChatMessage(
          id: 2,
          partId: 2,
          partName: 'The Worried One',
          colorIndex: 1,
          tailDirection: 1,
          body: 'What if we fail?',
          createdAt: DateTime.utc(1970, 1, 1, 12, 30),
        ),
      ],
    );

    expect(text.startsWith('Understanding My Procrastination'), isTrue);
    expect(
      text.indexOf('- The Protector'),
      lessThan(text.indexOf('- The Worried One')),
    );
    expect(
      text.indexOf("The Protector\nI don't want you to get hurt."),
      lessThan(text.indexOf('The Worried One\nWhat if we fail?')),
    );
  });

  test('file name drops characters that are unsafe in a file name', () {
    expect(
      exportFileName('Understanding My Procrastination'),
      'Understanding-My-Procrastination.txt',
    );
    expect(exportFileName('   '), 'conversation.txt');
  });
}

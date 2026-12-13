enum TailDirection {
  bottomRight,
  bottomLeft,
  topLeft,
  topRight;

  static TailDirection fromStored(int value) {
    return TailDirection.values[value % TailDirection.values.length];
  }

  bool get alignsEnd =>
      this == TailDirection.bottomRight || this == TailDirection.topRight;

  bool get tailOnTop =>
      this == TailDirection.topLeft || this == TailDirection.topRight;
}

class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.preview,
  });

  final int id;
  final String title;
  final DateTime updatedAt;
  final String? preview;
}

class Part {
  const Part({
    required this.id,
    required this.conversationId,
    required this.name,
    required this.colorIndex,
    required this.tailDirection,
    required this.sortOrder,
  });

  final int id;
  final int conversationId;
  final String name;
  final int colorIndex;
  final int tailDirection;
  final int sortOrder;

  TailDirection get direction => TailDirection.fromStored(tailDirection);
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.partId,
    required this.partName,
    required this.colorIndex,
    required this.tailDirection,
    required this.body,
    required this.createdAt,
  });

  final int id;
  final int partId;
  final String partName;
  final int colorIndex;
  final int tailDirection;
  final String body;
  final DateTime createdAt;

  TailDirection get direction => TailDirection.fromStored(tailDirection);
}

class ConversationDetails {
  const ConversationDetails({
    required this.id,
    required this.title,
    required this.parts,
    required this.messages,
  });

  final int id;
  final String title;
  final List<Part> parts;
  final List<ChatMessage> messages;
}

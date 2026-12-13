import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:parts_work/data/models.dart';
import 'package:parts_work/data/repository.dart';
import 'package:parts_work/export/conversation_export.dart';
import 'package:parts_work/export/share_conversation.dart';
import 'package:parts_work/theme.dart';
import 'package:parts_work/widgets/message_bubble.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.repository,
    required this.conversationId,
  });

  final ConversationRepository repository;
  final int conversationId;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _draft = TextEditingController();
  final _scroll = ScrollController();
  ConversationDetails? _details;
  bool _loading = true;
  int? _selectedPartId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final details = await widget.repository.getConversation(
      widget.conversationId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _details = details;
      _loading = false;
      final parts = details?.parts ?? const <Part>[];
      final selected = _selectedPartId;
      if (selected == null || !parts.any((part) => part.id == selected)) {
        _selectedPartId = parts.isEmpty ? null : parts.first.id;
      }
    });
    _scrollToLatest();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) {
        return;
      }
      _scroll.jumpTo(0);
    });
  }

  Future<void> _send() async {
    final partId = _selectedPartId;
    final body = _draft.text;
    if (partId == null || body.trim().isEmpty) {
      return;
    }
    _draft.clear();
    await widget.repository.addMessage(
      conversationId: widget.conversationId,
      partId: partId,
      body: body,
    );
    await _load();
  }

  Future<void> _editTitle() async {
    final details = _details;
    if (details == null) {
      return;
    }
    final controller = TextEditingController(text: details.title);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Conversation title'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 80,
          decoration: const InputDecoration(counterText: ''),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final title = controller.text;
    controller.dispose();
    if (saved != true) {
      return;
    }
    await widget.repository.renameConversation(
      id: widget.conversationId,
      title: title,
      fallback: 'Untitled conversation',
    );
    await _load();
  }

  Future<void> _editParts() async {
    final parts = _details?.parts ?? const <Part>[];
    if (parts.isEmpty) {
      return;
    }
    final controllers = [
      for (final part in parts) TextEditingController(text: part.name),
    ];
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Part names'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < parts.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: controllers[index],
                    maxLength: 40,
                    decoration: InputDecoration(
                      counterText: '',
                      labelText: 'Part ${parts[index].sortOrder + 1}',
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final names = {
      for (var index = 0; index < parts.length; index++)
        parts[index].id: controllers[index].text,
    };
    for (final controller in controllers) {
      controller.dispose();
    }
    if (saved != true) {
      return;
    }
    await widget.repository.renameParts(
      conversationId: widget.conversationId,
      names: names,
    );
    await _load();
  }

  Future<void> _export() async {
    final details = _details;
    if (details == null) {
      return;
    }
    final text = exportConversation(
      title: details.title,
      parts: details.parts,
      messages: details.messages,
    );
    try {
      await shareConversationText(text: text, subject: details.title);
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the share sheet.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = _details;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              details?.title ?? 'Parts Work',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (details != null)
              Text(
                '${details.parts.length} parts',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: details == null ? null : _export,
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Export',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'title') {
                _editTitle();
              } else if (value == 'parts') {
                _editParts();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'title', child: Text('Edit title')),
              PopupMenuItem(value: 'parts', child: Text('Edit part names')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : details == null
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text('This conversation is no longer on the device.'),
              )
            : Column(
                children: [
                  Expanded(child: _messageList(details)),
                  _composer(details),
                ],
              ),
      ),
    );
  }

  Widget _messageList(ConversationDetails details) {
    if (details.messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Choose a part, then write in that part\'s voice.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    final brightness = Theme.of(context).brightness;
    final messages = details.messages;
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        final older = index == messages.length - 1
            ? null
            : messages[messages.length - 2 - index];
        final sameDay =
            older != null && _sameDay(older.createdAt, message.createdAt);
        final grouped = older?.partId == message.partId && sameDay;
        return Padding(
          padding: EdgeInsets.only(top: grouped ? 3 : 8),
          child: Column(
            children: [
              if (!sameDay) DayDivider(label: _formatDay(message.createdAt)),
              MessageBubble(
                partName: message.partName,
                body: message.body,
                createdAt: message.createdAt,
                direction: message.direction,
                colors: partColors(message.colorIndex, brightness),
                showName: !grouped,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _composer(ConversationDetails details) {
    final brightness = Theme.of(context).brightness;
    final selected =
        details.parts
            .where((part) => part.id == _selectedPartId)
            .firstOrNull ??
        (details.parts.isEmpty ? null : details.parts.first);
    final colors = selected == null
        ? null
        : partColors(selected.colorIndex, brightness);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Speaking as',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final part in details.parts) ...[
                    _PartChip(
                      name: part.name,
                      colors: partColors(part.colorIndex, brightness),
                      selected: part.id == selected?.id,
                      onTap: () => setState(() => _selectedPartId = part.id),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _draft,
                    minLines: 1,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: selected == null
                          ? 'Choose a part'
                          : 'Write as ${selected.name}',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _draft.text.trim().isEmpty ? null : _send,
                  style: IconButton.styleFrom(
                    backgroundColor:
                        colors?.content ?? Theme.of(context).colorScheme.primary,
                    foregroundColor:
                        colors?.bubble ?? Theme.of(context).colorScheme.onPrimary,
                    disabledBackgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                  ),
                  icon: const Icon(Icons.send),
                  tooltip: 'Send',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PartChip extends StatelessWidget {
  const _PartChip({
    required this.name,
    required this.colors,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final PartColors colors;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? colors.bubble
          : Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: StadiumBorder(
        side: selected ? BorderSide(color: colors.content, width: 1.5) : BorderSide.none,
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: colors.content,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected
                        ? colors.content
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _formatDay(DateTime time) {
  final now = DateTime.now();
  final date = DateTime(time.year, time.month, time.day);
  final today = DateTime(now.year, now.month, now.day);
  if (date == today) {
    return 'Today';
  }
  if (date == today.subtract(const Duration(days: 1))) {
    return 'Yesterday';
  }
  return DateFormat('d MMM yyyy').format(time);
}

import 'package:flutter/material.dart';
import 'package:parts_work/data/repository.dart';
import 'package:parts_work/screens/conversation_screen.dart';
import 'package:parts_work/theme.dart';

class NewConversationScreen extends StatefulWidget {
  const NewConversationScreen({super.key, required this.repository});

  final ConversationRepository repository;

  @override
  State<NewConversationScreen> createState() => _NewConversationScreenState();
}

class _NewConversationScreenState extends State<NewConversationScreen> {
  static const _placeholders = [
    'e.g. The Protector',
    'e.g. The Worried One',
    'e.g. The Ambitious One',
    'e.g. The Part That Avoids',
    'e.g. The Part That Wants Change',
  ];

  int _partCount = 0;
  final List<TextEditingController> _names = [];
  bool _creating = false;

  @override
  void dispose() {
    for (final controller in _names) {
      controller.dispose();
    }
    super.dispose();
  }

  void _selectCount(int count) {
    setState(() {
      _partCount = count;
      while (_names.length < count) {
        _names.add(TextEditingController());
      }
      while (_names.length > count) {
        _names.removeLast().dispose();
      }
    });
  }

  Future<void> _start() async {
    if (_creating || _partCount < 2) {
      return;
    }
    setState(() => _creating = true);
    final id = await widget.repository.createConversation(
      title: 'Untitled conversation',
      partNames: [for (final name in _names) name.text],
    );
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ConversationScreen(
          repository: widget.repository,
          conversationId: id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: const Text('New conversation')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  Text(
                    'How many parts will take part?',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Each part gets its own colour and speech bubble. Names are optional — leave a field blank to keep Part 1, Part 2, and so on.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      for (var count = 2; count <= 5; count++) ...[
                        if (count > 2) const SizedBox(width: 8),
                        Expanded(
                          child: _CountButton(
                            count: count,
                            selected: _partCount == count,
                            onTap: () => _selectCount(count),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (_partCount >= 2) ...[
                    const SizedBox(height: 24),
                    for (var index = 0; index < _names.length; index++) ...[
                      TextField(
                        key: ValueKey('part-$index'),
                        controller: _names[index],
                        maxLength: 40,
                        decoration: InputDecoration(
                          labelText: 'Part ${index + 1}',
                          hintText: _placeholders[index],
                          counterText: '',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(14),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: partColors(index, brightness).content,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
            if (_partCount >= 2)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _creating ? null : _start,
                    child: const Text('Start conversation'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CountButton extends StatelessWidget {
  const _CountButton({
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outline,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: 72,
          child: Center(
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

class MiniChatApp extends StatelessWidget {
  const MiniChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF38BDF8),
      brightness: Brightness.dark,
      surface: const Color(0xFF0F172A),
    );

    return MaterialApp(
      title: 'Mini Chat',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: darkColorScheme,
        scaffoldBackgroundColor: const Color(0xFF0B1120),
      ),
      home: const ChatScreen(),
    );
  }
}

enum Sender { other, me }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.sender,
    required this.englishText,
    required this.timestamp,
    this.teluguText,
    this.showTelugu = false,
  });

  final String id;
  final Sender sender;
  final String englishText;
  final String? teluguText;
  final String timestamp;
  bool showTelugu;

  bool get canTranslate => teluguText != null && teluguText!.isNotEmpty;

  String get activeText =>
      (showTelugu && canTranslate) ? teluguText! : englishText;
}

final List<ChatMessage> kInitialMessages = [
  ChatMessage(
    id: '1',
    sender: Sender.other,
    englishText: 'Hey, are you joining the standup at 10?',
    teluguText: 'హలో, మీరు 10 గంటలకు స్టాండప్‌కు వస్తున్నారా?',
    timestamp: '09:55 AM',
  ),
  ChatMessage(
    id: '2',
    sender: Sender.me,
    englishText: 'Yes, pushing the PR now and then joining.',
    teluguText: 'అవును, ఇప్పుడు PR పుష్ చేసి ఆపై జాయిన్ అవుతాను.',
    timestamp: '09:56 AM',
  ),
  ChatMessage(
    id: '3',
    sender: Sender.other,
    englishText: 'Cool, did you update the API contract?',
    teluguText: 'సరే, మీరు API కాంట్రాక్ట్ అప్‌డేట్ చేశారా?',
    timestamp: '09:57 AM',
  ),
  ChatMessage(
    id: '4',
    sender: Sender.me,
    englishText: 'Added the new pagination fields in v2.',
    teluguText: 'v2 లో కొత్త pagination ఫీల్డ్స్ చేర్చాను.',
    timestamp: '09:58 AM',
  ),
  ChatMessage(
    id: '5',
    sender: Sender.other,
    englishText: 'Awesome, thanks!',
    teluguText: 'అద్భుతం, ధన్యవాదాలు!',
    timestamp: '09:59 AM',
  ),
];

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = List<ChatMessage>.from(kInitialMessages);
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final trimmed = _textController.text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final newMessage = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sender: Sender.me,
      englishText: trimmed,
      teluguText: null,
      timestamp: _formatCurrentTime(TimeOfDay.now()),
    );

    setState(() {
      _messages.add(newMessage);
      _textController.clear();
    });

    _scrollToBottom();
  }

  void _toggleTranslation(String messageId) {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index == -1 || !_messages[index].canTranslate) {
      return;
    }

    setState(() {
      _messages[index].showTelugu = !_messages[index].showTelugu;
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String _formatCurrentTime(TimeOfDay time) {
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Chat'),
        centerTitle: false,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: MessageList(
                messages: _messages,
                scrollController: _scrollController,
                onToggleTranslate: _toggleTranslation,
              ),
            ),
            MessageComposer(
              controller: _textController,
              onSend: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}

class MessageList extends StatelessWidget {
  const MessageList({
    super.key,
    required this.messages,
    required this.scrollController,
    required this.onToggleTranslate,
  });

  final List<ChatMessage> messages;
  final ScrollController scrollController;
  final ValueChanged<String> onToggleTranslate;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return MessageBubble(
          message: message,
          onToggleTranslate: () => onToggleTranslate(message.id),
        );
      },
    );
  }
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.onToggleTranslate,
  });

  final ChatMessage message;
  final VoidCallback onToggleTranslate;

  @override
  Widget build(BuildContext context) {
    final isMe = message.sender == Sender.me;
    final colorScheme = Theme.of(context).colorScheme;

    final bubbleColor = isMe
        ? colorScheme.primaryContainer
        : const Color(0xFF1E293B);
    final textColor = isMe
        ? colorScheme.onPrimaryContainer
        : const Color(0xFFF1F5F9);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.76,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.activeText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: textColor,
                            height: 1.35,
                          ),
                    ),
                    if (message.canTranslate) ...[
                      const SizedBox(height: 6),
                      _TranslateChip(
                        isShowingTelugu: message.showTelugu,
                        onPressed: onToggleTranslate,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              message.timestamp,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF94A3B8),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TranslateChip extends StatelessWidget {
  const _TranslateChip({
    required this.isShowingTelugu,
    required this.onPressed,
  });

  final bool isShowingTelugu;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.translate, size: 13, color: Color(0xFF38BDF8)),
            const SizedBox(width: 4),
            Text(
              isShowingTelugu ? 'Show English' : 'Translate',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF38BDF8),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class MessageComposer extends StatelessWidget {
  const MessageComposer({
    super.key,
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        border: Border(
          top: BorderSide(color: Color(0xFF1E293B)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'Type a message...',
                filled: true,
                fillColor: const Color(0xFF1E293B),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: onSend,
            style: IconButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            icon: const Icon(Icons.send_rounded, size: 20),
            tooltip: 'Send',
          ),
        ],
      ),
    );
  }
}
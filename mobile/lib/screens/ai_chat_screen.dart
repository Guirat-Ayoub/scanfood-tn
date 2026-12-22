import 'package:flutter/material.dart';

import '../models/ai_conversation_model.dart';
import '../models/ai_message_model.dart';
import '../services/ai_service.dart';
import '../theme/app_colors.dart';
import 'ai_conversations_screen.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final AIService _aiService = AIService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<AIMessageModel> _messages = [];

  int? _conversationId;
  bool _isLoading = false;
  bool _isLoadingConversation = false;

  final List<Map<String, dynamic>> _suggestions = [
    {
      'icon': Icons.account_balance_wallet_outlined,
      'title': 'My spending',
      'message': '9addech sraft chhar hedha?',
    },
    {
      'icon': Icons.restaurant_menu,
      'title': 'Recipe ideas',
      'message': 'Chnowa najm ntayeb lyom?',
    },
    {
      'icon': Icons.savings_outlined,
      'title': 'My budget',
      'message': '9addech ba9ili mel budget?',
    },
    {
      'icon': Icons.lightbulb_outline,
      'title': 'Save money',
      'message': 'Kifeh najm n9allel masroufi?',
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    if (message.isEmpty || _isLoading || _isLoadingConversation) {
      return;
    }

    setState(() {
      _isLoading = true;
      _messages.add(
        AIMessageModel(
          id: -DateTime.now().microsecondsSinceEpoch,
          role: 'user',
          content: message,
          createdAt: DateTime.now(),
        ),
      );
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      final result = await _aiService.sendMessage(
        message: message,
        conversationId: _conversationId,
      );

      if (!mounted) return;

      setState(() {
        _conversationId = result['conversation_id'] as int;
        _messages.add(result['message'] as AIMessageModel);
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _messages.removeWhere(
          (item) =>
              item.role == 'user' && item.content == message && item.id < 0,
        );
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  void _sendSuggestion(String message) {
    _messageController.text = message;
    _sendMessage();
  }

  Future<void> _openHistory() async {
    if (_isLoading || _isLoadingConversation) return;

    final conversation = await Navigator.push<AIConversationModel>(
      context,
      MaterialPageRoute(builder: (context) => const AIConversationsScreen()),
    );

    if (!mounted || conversation == null) return;

    await _loadConversation(conversation);
  }

  Future<void> _loadConversation(AIConversationModel conversation) async {
    setState(() {
      _isLoadingConversation = true;
      _conversationId = conversation.id;
      _messages.clear();
    });

    try {
      final messages = await _aiService.getConversation(conversation.id);

      if (!mounted) return;

      setState(() {
        _messages.addAll(messages);
        _isLoadingConversation = false;
      });

      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingConversation = false;
        _conversationId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  void _startNewConversation() {
    if (_isLoading || _isLoadingConversation) return;

    setState(() {
      _conversationId = null;
      _messages.clear();
      _messageController.clear();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F1),
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: Colors.white24,
              child: Icon(Icons.auto_awesome, color: Colors.white, size: 21),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ScanFood AI',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Your food assistant',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.normal),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Chat history',
            onPressed: _openHistory,
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'New conversation',
            onPressed: _startNewConversation,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child:
                _isLoadingConversation
                    ? const Center(child: CircularProgressIndicator())
                    : _messages.isEmpty
                    ? _buildWelcome()
                    : _buildMessageList(),
          ),
          if (_isLoading) _buildTypingIndicator(),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 35),
          Center(
            child: Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: const Color(0xFFE7F1E9),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 42,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Center(
            child: Text(
              'Marhbé bik fi ScanFood AI!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Your personal assistant for food, recipes and spending.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(height: 35),
          const Text(
            'What can I help you with?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF26372D),
            ),
          ),
          const SizedBox(height: 14),
          ..._suggestions.map(
            (suggestion) => _buildSuggestionCard(
              icon: suggestion['icon'] as IconData,
              title: suggestion['title'] as String,
              message: suggestion['message'] as String,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: _isLoading ? null : () => _sendSuggestion(message),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEAEAEA)),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.darkGreen, size: 22),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF26372D),
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.black38,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        return _buildMessageBubble(_messages[index]);
      },
    );
  }

  Widget _buildMessageBubble(AIMessageModel message) {
    final time = message.createdAt.toLocal();
    final formattedTime =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: message.isUser ? AppColors.darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border:
              message.isUser
                  ? null
                  : Border.all(color: const Color(0xFFEAEAEA)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!message.isUser) ...[
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 13,
                    color: AppColors.darkGreen,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'ScanFood AI',
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
            ],
            SelectableText(
              message.content,
              style: TextStyle(
                color: message.isUser ? Colors.white : const Color(0xFF26372D),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 7),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                formattedTime,
                style: TextStyle(
                  color: message.isUser ? Colors.white70 : Colors.black45,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: Color(0xFFE7F1E9),
            child: Icon(
              Icons.auto_awesome,
              size: 16,
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(width: 9),
          Text(
            'ScanFood AI is thinking...',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
          SizedBox(width: 8),
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    final hasText = _messageController.text.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEAEAEA))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              enabled: !_isLoadingConversation && !_isLoading,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Ask ScanFood AI anything...',
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color:
                  hasText && !_isLoading && !_isLoadingConversation
                      ? AppColors.darkGreen
                      : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed:
                  hasText && !_isLoading && !_isLoadingConversation
                      ? _sendMessage
                      : null,
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

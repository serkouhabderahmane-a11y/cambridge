import 'dart:async';
import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/presentation/services/seller_unified_chat_service.dart';
import 'package:flutter/material.dart';

class DeterministicInboxScreen extends StatefulWidget {
  const DeterministicInboxScreen({super.key});

  static const routeName = '/Deterministic-Inbox-Screen';

  @override
  _DeterministicInboxScreenState createState() => _DeterministicInboxScreenState();
}

class _DeterministicInboxScreenState extends State<DeterministicInboxScreen> {
  late final SellerUnifiedChatService _chatService;
  StreamSubscription<List<SellerChatContact>>? _inboxSubscription;
  
  List<SellerChatContact> _contacts = [];
  bool _isLoading = true;
  String? _error;
  int? _myUserId;

  @override
  void initState() {
    super.initState();
    _chatService = SellerUnifiedChatService();
    _initialize();
  }

  Future<void> _initialize() async {
    await _chatService.initialize();
    _myUserId = _chatService.myUserId;
    
    _inboxSubscription = _chatService.inboxStream.listen(
      (contacts) {
        if (mounted) {
          setState(() {
            _contacts = contacts;
            _isLoading = false;
          });
        }
      },
      onError: (e) {
        if (mounted) {
          setState(() {
            _error = e.toString();
            _isLoading = false;
          });
        }
      },
    );
    
    _chatService.startInboxPolling();
  }

  @override
  void dispose() {
    _inboxSubscription?.cancel();
    _chatService.stopInboxPolling();
    _chatService.dispose();
    super.dispose();
  }

  void _openChat(SellerChatContact contact) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeterministicChatScreen(
          conversationId: contact.conversationId,
          otherUserName: contact.otherUserName,
          otherUserProfileImage: contact.otherUserProfileImage,
        ),
      ),
    );
  }

  void _startNewChat() {
    showDialog(
      context: context,
      builder: (context) => _StartChatDialog(
        onStartChat: (customerId) async {
          await _startConversationWithCustomer(customerId);
        },
      ),
    );
  }

  Future<void> _startConversationWithCustomer(int customerId) async {
    if (_myUserId == null) {
      await _chatService.initialize();
      _myUserId = _chatService.myUserId;
    }

    try {
      final conversation = await _chatService.getOrCreateConversationDeterministic(
        myUserId: _myUserId!,
        otherUserId: customerId,
      );

      if (mounted) {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DeterministicChatScreen(
              conversationId: conversation.id,
              otherUserId: customerId,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start chat: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Inbox'),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment),
            onPressed: _startNewChat,
            tooltip: 'Start new chat',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _error = null;
                  _isLoading = true;
                });
                _initialize();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No conversations yet',
              style: TextStyle(fontSize: 20, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start a conversation with a customer',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _startNewChat,
              icon: const Icon(Icons.add),
              label: const Text('Start Chat'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final contacts = await _chatService.getAllConversations();
        if (mounted) {
          setState(() => _contacts = contacts);
        }
      },
      child: ListView.separated(
        itemCount: _contacts.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, index) {
          final contact = _contacts[index];
          return _buildContactItem(contact);
        },
      ),
    );
  }

  Widget _buildContactItem(SellerChatContact contact) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: contact.otherUserProfileImage.isNotEmpty
            ? NetworkImage(contact.otherUserProfileImage)
            : null,
        child: contact.otherUserProfileImage.isEmpty
            ? Text(contact.otherUserName.isNotEmpty ? contact.otherUserName[0].toUpperCase() : '?')
            : null,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              contact.otherUserName,
              style: TextStyle(
                fontWeight: contact.hasUnreadMessages ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
          Text(
            _formatTime(contact.lastMessageTime),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              contact.lastMessage.isNotEmpty ? contact.lastMessage : 'No messages yet',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: contact.hasUnreadMessages ? FontWeight.bold : FontWeight.normal,
                color: contact.hasUnreadMessages ? Colors.black : Colors.grey,
              ),
            ),
          ),
          if (contact.hasUnreadMessages)
            Container(
              margin: const EdgeInsets.only(left: 8),
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
      onTap: () => _openChat(contact),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${time.day}/${time.month}';
  }
}

class _StartChatDialog extends StatefulWidget {
  final Function(int customerId) onStartChat;

  const _StartChatDialog({required this.onStartChat});

  @override
  State<_StartChatDialog> createState() => _StartChatDialogState();
}

class _StartChatDialogState extends State<_StartChatDialog> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startChat() {
    final idText = _controller.text.trim();
    if (idText.isEmpty) {
      setState(() => _error = 'Please enter a customer ID');
      return;
    }

    final customerId = int.tryParse(idText);
    if (customerId == null || customerId <= 0) {
      setState(() => _error = 'Invalid customer ID');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    widget.onStartChat(customerId);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Start New Chat'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Customer ID',
              hintText: 'Enter customer ID',
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _startChat,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Start'),
        ),
      ],
    );
  }
}

class DeterministicChatScreen extends StatefulWidget {
  final int conversationId;
  final int? otherUserId;
  final String? otherUserName;
  final String? otherUserProfileImage;

  const DeterministicChatScreen({
    super.key,
    required this.conversationId,
    this.otherUserId,
    this.otherUserName,
    this.otherUserProfileImage,
  });

  @override
  State<DeterministicChatScreen> createState() => _DeterministicChatScreenState();
}

class _DeterministicChatScreenState extends State<DeterministicChatScreen> with WidgetsBindingObserver {
  late final SellerUnifiedChatService _chatService;
  StreamSubscription<ChatUpdate>? _updateSubscription;
  
  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  String? _error;
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _chatService = SellerUnifiedChatService();
    _initialize();
  }

  Future<void> _initialize() async {
    await _chatService.initialize();
    
    _updateSubscription = _chatService.chatUpdates.listen((update) {
      if (update.conversationId != widget.conversationId) return;
      
      setState(() {
        _messages = update.messages;
        _isLoading = false;
      });
      
      _scrollToBottom();
      
      if (update.type == ChatUpdateType.messageSent) {
        _checkUnreadAndMarkRead();
      }
    });
    
    _loadInitialMessages();
    _chatService.startChatPolling(widget.conversationId);
  }

  Future<void> _loadInitialMessages() async {
    try {
      final messages = await _chatService.fetchInitialMessages(widget.conversationId);
      if (mounted) {
        setState(() {
          _messages = messages;
          _isLoading = false;
        });
        _scrollToBottom();
        _checkUnreadAndMarkRead();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _checkUnreadAndMarkRead() {
    final hasUnread = _messages.any((m) => !m.isMine(_chatService.myUserId ?? 0) && !m.isRead);
    if (hasUnread) {
      _chatService.markAsRead(widget.conversationId);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _chatService.startChatPolling(widget.conversationId);
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        _chatService.stopChatPolling();
        break;
      default:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _updateSubscription?.cancel();
    _chatService.stopChatPolling();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _messageController.clear();

    final success = await _chatService.sendMessage(widget.conversationId, content);

    if (mounted) {
      setState(() => _isSending = false);
      
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to send message')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: widget.otherUserProfileImage?.isNotEmpty == true
                  ? NetworkImage(widget.otherUserProfileImage!)
                  : null,
              child: widget.otherUserProfileImage?.isEmpty != false
                  ? Text((widget.otherUserName ?? 'U')[0].toUpperCase())
                  : null,
            ),
            const SizedBox(width: 12),
            Text(widget.otherUserName ?? 'Chat'),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadInitialMessages,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_messages.isEmpty) {
      return const Center(
        child: Text(
          'No messages yet\nStart the conversation!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final isMine = message.isMine(_chatService.myUserId ?? 0);
        
        return Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isMine ? Colors.blue : Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              message.content,
              style: TextStyle(
                color: isMine ? Colors.white : Colors.black,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _isSending ? null : _sendMessage,
              icon: _isSending
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }
}

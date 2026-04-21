import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_seller_clean/src/presentation/services/optimized_chat_service.dart';

import '/src/presentation/screens/chat/widgets/message.dart';
import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import '../../../core/color_constants.dart';

class ChatScreen extends StatefulWidget {
  static const routeName = "/Chat-Screen";
  final Customer? provider;
  final int? clientId;

  const ChatScreen({super.key, this.provider, this.clientId});

  @override
  ChatScreenState createState() => ChatScreenState();
}

class ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  static const String _tag = 'CHAT_SCREEN';
  
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  
  late final ChatPollingService _chatService;
  StreamSubscription<ChatUpdate>? _updateSubscription;
  
  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;
  String _clientUrl = "";
  String _clientName = "";
  String _sellerUrl = "";
  int _conversationId = 0;
  bool _isInitialized = false;

  void _log(String message, {String? tag}) {
    developer.log('[$tag ?? _tag] $message', name: tag ?? _tag);
  }

  @override
  void initState() {
    super.initState();
    _log('[LIFECYCLE] initState called');
    _chatService = ChatPollingService();
    WidgetsBinding.instance.addObserver(this);
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    print('===========================================');
    print('[CHAT] _initializeChat() STARTING');
    print('===========================================');
    
    try {
      await _chatService.initialize();
      
      final int? clientId = widget.clientId ?? widget.provider?.id;
      final String? customerIdStr = widget.provider?.id?.toString();
      
      print('[CHAT] widget.clientId: ${widget.clientId}');
      print('[CHAT] widget.provider?.id: ${widget.provider?.id}');
      print('[CHAT] clientId (used): $clientId');
      print('[CHAT] provider.fullName: ${widget.provider?.fullName ?? "NULL"}');
      
      if (clientId == null && widget.provider?.id == null) {
        print('[CHAT] ERROR - Both clientId and provider.id are NULL!');
        _stopLoadingWithError('Invalid customer data. Please go back and try again.');
        return;
      }
      
      final int finalClientId = clientId ?? widget.provider!.id!;
      _clientName = widget.provider?.fullName ?? '';
      _conversationId = finalClientId;
      
      print('[CHAT] Final clientId: $finalClientId');
      print('[CHAT] Fetching initial messages...');
      
      final messages = await _chatService.fetchInitialMessages(finalClientId, true);
      
      print('[CHAT] fetchInitialMessages returned ${messages.length} messages');
      
      if (mounted) {
        setState(() {
          _messages = messages;
          _isLoading = false;
          _isInitialized = true;
        });
        
        if (messages.isEmpty) {
          print('[CHAT] Showing empty state');
        } else {
          print('[CHAT] Showing ${messages.length} messages');
        }
        
        _scrollToBottom();
        _checkUnreadAndMarkRead();
      }
      
      _chatService.startPolling(_conversationId);
      _chatService.setUserActive(true);
      _listenToUpdates();
      
      print('[CHAT] Initialization COMPLETE');
      print('===========================================');
      
    } catch (e, stack) {
      print('[CHAT] EXCEPTION: $e\n$stack');
      _stopLoadingWithError('Failed to load chat: ${e.toString()}');
    }
  }

  void _stopLoadingWithError(String error) {
    if (mounted) {
      setState(() {
        _isLoading = false;
        _errorMessage = error;
      });
    }
  }

  void _listenToUpdates() {
    _log('[LISTENER] Setting up stream subscription for updates');
    
    _updateSubscription = _chatService.updates.listen(
      (update) {
        _log('[STREAM UPDATE] Type: ${update.type} | Messages: ${update.messages.length}');
        
        if (update.conversationId != _conversationId) {
          _log('[STREAM UPDATE] Skipped - wrong conversationId (expected: $_conversationId, got: ${update.conversationId})');
          return;
        }
        
        final oldCount = _messages.length;
        final newMessages = update.messages;
        
        _log('[STREAM UPDATE] Old count: $oldCount | New count: ${newMessages.length}');
        
        setState(() {
          _messages = newMessages;
        });
        
        if (newMessages.length > oldCount) {
          _log('[STREAM UPDATE] New messages received - scrolling to bottom');
          _scrollToBottom();
        }
        
        if (update.type == ChatUpdateType.messageSent || 
            update.type == ChatUpdateType.statusUpdate) {
          _checkUnreadAndMarkRead();
        }
      },
      onError: (e) {
        _log('[STREAM ERROR] Update stream error: $e', tag: 'CHAT_ERROR');
      },
    );
  }

  void _checkUnreadAndMarkRead() {
    final hasUnread = _messages.any((m) => !m.mine && !m.isRead);
    if (hasUnread) {
      _log('[MARK READ] Found unread messages - marking as read');
      _chatService.markAsRead(_conversationId);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _log('[LIFECYCLE] App lifecycle changed to: $state');
    
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        _chatService.stopPolling();
        _chatService.setUserActive(false);
        _log('[LIFECYCLE] Polling stopped');
        break;
      case AppLifecycleState.resumed:
        _chatService.startPolling(_conversationId);
        _chatService.setUserActive(true);
        _log('[LIFECYCLE] Polling resumed');
        break;
      default:
        break;
    }
  }

  void _onTextChanged(String value) {
    _chatService.setUserActive(value.isNotEmpty);
  }

  Future<void> _sendMessage() async {
    final content = messageController.text.trim();
    
    print('===========================================');
    print('[SEND] _sendMessage called');
    print('[SEND] content length: ${content.length}');
    print('[SEND] _conversationId: $_conversationId');
    print('[SEND] _isSending: $_isSending');
    print('===========================================');
    
    if (content.isEmpty) {
      print('[SEND] ABORTED - empty content');
      return;
    }
    
    if (_isSending) {
      print('[SEND] ABORTED - already sending');
      return;
    }
    
    if (_conversationId == 0) {
      print('[SEND] ABORTED - invalid conversationId (is 0)');
      toastWidget(message: 'Chat not ready. Please try again.', isError: true);
      return;
    }

    setState(() {
      _isSending = true;
      messageController.clear();
    });
    
    print('[SEND] Calling service.sendMessage($_conversationId, "$content")');
    
    final success = await _chatService.sendMessage(_conversationId, content);

    setState(() {
      _isSending = false;
    });
    
    print('[SEND] Result: ${success ? "SUCCESS ✅" : "FAILED ❌"}');
    
    if (!success) {
      print('[SEND] Message failed - showing error toast');
      toastWidget(message: "Failed to send message", isError: true);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      } else {
        _log('[SCROLL] Cannot scroll - scroll controller has no clients', tag: 'CHAT_WARNING');
      }
    });
  }

  @override
  void dispose() {
    _log('[LIFECYCLE] dispose called');
    WidgetsBinding.instance.removeObserver(this);
    _updateSubscription?.cancel();
    _chatService.stopPolling();
    messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 86,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(
                  _clientUrl.isNotEmpty
                      ? _clientUrl
                      : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_clientName.isNotEmpty ? _clientName : widget.provider?.fullName ?? 'User')}&background=random&color=fff&size=128',
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _clientName.isNotEmpty ? _clientName : widget.provider?.fullName ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.shield_outlined,
                    color: ColorConstants().primaryColor,
                  )
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: SizedBox(
              width: 80,
              height: 38,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF2F2F2),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                ),
                child: const Text('Details'),
              ),
            ),
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 3,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _buildContent(),
            ),
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_errorMessage != null) {
      return _buildErrorState();
    }
    
    if (_isLoading) {
      _log('[UI] Showing loading spinner');
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_messages.isEmpty) {
      _log('[UI] Showing empty state');
      return _buildEmptyState();
    }
    
    _log('[UI] Showing message list with ${_messages.length} messages');
    return _buildMessageList();
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load chat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'An unknown error occurred',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                _log('[UI] Retry button pressed');
                setState(() {
                  _errorMessage = null;
                  _isLoading = true;
                });
                _initializeChat();
              },
              child: const Text('Retry'),
            ),
            const SizedBox(height: 32),
            _buildDebugInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            "assets/images/empty_chat.png",
            width: 120,
            height: 120,
          ),
          const SizedBox(height: 20),
          const Text(
            "No messages were sent",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Start a conversation with your client",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black45,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _buildDebugInfo(),
        ],
      ),
    );
  }

  Widget _buildDebugInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🔧 Debug Info',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          _debugRow('conversationId', _conversationId > 0 ? _conversationId.toString() : 'NULL'),
          _debugRow('provider.id', widget.provider?.id?.toString() ?? 'NULL'),
          _debugRow('initialized', _isInitialized.toString()),
        ],
      ),
    );
  }

  Widget _debugRow(String label, String value) {
    final isNull = value == 'NULL';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isNull ? Colors.red : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    _log('[LIST] Building message list with ${_messages.length} messages');
    
    final validMessages = _messages.where((m) {
      final isValid = m.content.trim().isNotEmpty;
      if (!isValid) {
        _log('[CHAT SKIP EMPTY MESSAGE] id: ${m.id} | content: "${m.content}"');
      }
      return isValid;
    }).toList();
    
    if (validMessages.length != _messages.length) {
      _log('[LIST] Filtered ${_messages.length - validMessages.length} invalid messages');
    }
    
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: validMessages.length + 1,
      itemBuilder: (context, index) {
       /* if (index == 2) {
          return _buildDateDivider();
        }
*/
        if (index > validMessages.length) {
          return const SizedBox.shrink();
        }

        final messageIndex = index > 2 ? index - 1 : index;
        if (messageIndex >= validMessages.length) {
          return const SizedBox.shrink();
        }

        final message = validMessages[messageIndex];
        _log('[CHAT RENDER] message ${messageIndex + 1}/${validMessages.length} | id: ${message.id} | content: "${message.content.length > 20 ? '${message.content.substring(0, 20)}...' : message.content}"');
        
        final isLastFromUser = messageIndex == validMessages.length - 1 ||
            (messageIndex + 1 < validMessages.length &&
                validMessages[messageIndex + 1].mine != message.mine);

        return MessageWidget(
          condition: message.mine,
          message: message.content,
          client: _clientUrl,
          seller: _sellerUrl,
          showAvatar: isLastFromUser,
          isRead: message.mine ? message.isRead : true,
          clientName: _clientName,
          sellerName: 'Me',
          messageStatus: message.status.index < MessageStatus.values.length 
              ? message.status 
              : MessageStatus.delivered,
        );
      },
    );
  }

  Widget _buildDateDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          const Text(
            "Your booking request approved on",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const Text(
            "2025-08-02",
            style: TextStyle(color: Colors.black, fontSize: 13),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              "Show order details",
              style: TextStyle(
                color: Colors.grey,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Column(
      children: [
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Column(
            children: [
              const Text("🕓 Typical response time: 2 hours",
                  style: TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.image_outlined),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: messageController,
                              focusNode: _focusNode,
                              onChanged: _onTextChanged,
                              decoration: const InputDecoration(
                                hintText: "Write a message",
                                border: InputBorder.none,
                              ),
                              onFieldSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          GestureDetector(
                            onTap: _isSending ? null : _sendMessage,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _isSending
                                    ? Colors.grey
                                    : const Color(0xFFE0E0E0),
                              ),
                              child: _isSending
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.arrow_upward, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

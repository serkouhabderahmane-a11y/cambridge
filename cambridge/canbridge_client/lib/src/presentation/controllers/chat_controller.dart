import 'dart:async';
import 'package:get/get.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo.dart';
import 'package:canbridge_clean/src/data/models/chat_model.dart';
import 'package:uuid/uuid.dart';

enum MessageStatus { sending, sent, delivered, failed }
enum InitState { idle, loading, success, error }

class ChatMessageItem {
  final int id;
  final String content;
  final String createdAt;
  final int senderId;
  final int receiverId;
  final bool mine;
  bool isRead;
  MessageStatus status;
  final String? clientMessageId;

  ChatMessageItem({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.senderId,
    required this.receiverId,
    required this.mine,
    this.isRead = false,
    this.status = MessageStatus.sent,
    this.clientMessageId,
  });

  factory ChatMessageItem.fromChatMessage(ChatMessage msg) {
    return ChatMessageItem(
      id: msg.id,
      content: msg.content,
      createdAt: msg.createdAt,
      senderId: msg.senderId,
      receiverId: msg.receiverId,
      mine: msg.mine,
      isRead: msg.isRead,
      status: MessageStatus.delivered,
      clientMessageId: msg.clientMessageId,
    );
  }

  ChatMessageItem copyWith({
    int? id,
    String? content,
    String? createdAt,
    int? senderId,
    int? receiverId,
    bool? mine,
    bool? isRead,
    MessageStatus? status,
    String? clientMessageId,
  }) {
    return ChatMessageItem(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      mine: mine ?? this.mine,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      clientMessageId: clientMessageId ?? this.clientMessageId,
    );
  }
}

class ChatController extends GetxController {
  static const bool CHAT_DEBUG = true;
  final ChatRepo _chatRepo;

  ChatController({required ChatRepo chatRepo}) : _chatRepo = chatRepo;

  final RxList<ChatMessageItem> messages = <ChatMessageItem>[].obs;
  final Rx<InitState> initState = InitState.idle.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;
  final RxString error = ''.obs;
  final RxString customerProfileUrl = ''.obs;
  final RxString providerProfileUrl = ''.obs;
  final RxInt conversationId = 0.obs;

  Timer? _pollingTimer;
  final Set<int> _seenMessageIds = {};
  final Set<String> _seenClientMessageIds = {};
  int? _lastMessageTimestamp;
  bool _isScreenVisible = false;
  bool _userIsTyping = false;
  int _consecutiveEmptyPolls = 0;

  static const Duration _normalPollingInterval = Duration(seconds: 5);
  static const Duration _activePollingInterval = Duration(seconds: 2);
  static const Duration _idlePollingInterval = Duration(seconds: 10);

  int? _currentProviderId;
  String? _myId;

  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);

  void _log(String prefix, String message, {bool isError = false, bool isWarning = false}) {
    final emoji = isError ? '❌' : (isWarning ? '⚠️' : '📱');
    print('[$_timestamp] [CHAT CTRL $prefix] $emoji $message');
  }

  void _logSection(String title) {
    print('\n${'=' * 70}');
    print('[$_timestamp] [CHAT CTRL] 🔍 $title');
    print('=' * 70);
  }

  void _logKeyValue(String key, dynamic value) {
    print('[$_timestamp] [CHAT CTRL]   $key: $value');
  }

  void _logFatal(String message) {
    print('\n');
    print('${'#' * 70}');
    print('[$_timestamp] [CHAT CTRL] 💀 FATAL ERROR: $message');
    print('#' * 70);
    print('\n');
  }

  void _logBug(String message) {
    print('\n');
    print('${'!' * 70}');
    print('[$_timestamp] [CHAT CTRL] 🐛 BUG DETECTED: $message');
    print('!' * 70);
    print('\n');
  }

  void setScreenVisible(bool visible) {
    _logSection('LIFECYCLE: SCREEN VISIBILITY CHANGED');
    _logKeyValue('visible', visible);
    _isScreenVisible = visible;
    if (visible) {
      _startPolling();
    } else {
      _stopPolling();
    }
  }

  void setUserTyping(bool isTyping) {
    _userIsTyping = isTyping;
    _updatePollingInterval();
  }

  void _updatePollingInterval() {
    if (!_isScreenVisible) return;
    
    final interval = _userIsTyping 
        ? _activePollingInterval 
        : _normalPollingInterval;
    
    if (_pollingTimer?.isActive == true) {
      _pollingTimer?.cancel();
      _pollingTimer = Timer.periodic(interval, (_) => _pollNewMessages());
    }
  }

  Future<void> initialize(int providerId) async {
    _logSection('========================================');
    _logSection('CHAT ENTRY POINT: initialize()');
    _logSection('========================================');
    
    _log('OPEN', '>>> CHAT SCREEN OPENED');
    _logKeyValue('currentUserId', 'FETCHING...');
    _logKeyValue('otherUserId (providerId)', providerId);
    _logKeyValue('role', 'client');
    _logKeyValue('routeChatId', 'N/A (uses providerId)');
    _logKeyValue('timestamp', DateTime.now().toIso8601String());
    
    // Step 1: Validate providerId
    if (providerId <= 0) {
      _log('INIT', '❌ FATAL: Invalid provider ID: $providerId');
      error.value = 'Invalid provider';
      initState.value = InitState.error;
      isLoading.value = false;
      return;
    }
    
    _currentProviderId = providerId;
    
    // Step 2: Get customer ID
    _logSection('STEP 1: GET CURRENT USER ID');
    _log('AUTH', '>>> Fetching current user ID...');
    _myId = await _chatRepo.getMyId();
    
    _logKeyValue('currentUserId', _myId ?? 'NULL');
    _logKeyValue('otherUserId (providerId)', providerId);
    
    if (_myId == null || _myId!.isEmpty) {
      _logFatal('!!! currentUserId IS NULL OR EMPTY !!!');
      _logFatal('THIS IS THE BUG: Cannot proceed without user ID');
      error.value = 'User not authenticated. Please log in again.';
      initState.value = InitState.error;
      isLoading.value = false;
      return;
    }
    
    _log('AUTH', '✅ currentUserId confirmed: $_myId');
    
    // Step 3: Set loading state
    initState.value = InitState.loading;
    isLoading.value = true;
    _logKeyValue('initState', 'loading');
    _logKeyValue('isLoading', true);
    
    // Step 4: Get or create conversation
    _logSection('STEP 2: GET OR CREATE CONVERSATION');
    _log('CONVERSATION', '>>> Calling _chatRepo.getOrCreateConversation(providerId: $providerId)');
    _logKeyValue('currentUserId', _myId);
    _logKeyValue('otherUserId', providerId);
    
    final convId = await _chatRepo.getOrCreateConversation(
      providerId: providerId,
    );
    
    _logSection('STEP 2: CONVERSATION RESULT');
    _logKeyValue('returnedConversationId', convId ?? 'NULL');
    _logKeyValue('returnedType', convId?.runtimeType.toString() ?? 'N/A');
    
    if (convId == null || convId <= 0) {
      _logFatal('!!! convId IS NULL OR INVALID: $convId !!!');
      _logFatal('THIS IS THE BUG: No conversation ID returned');
      _logBug('If conversation exists but ID not returned, check repository parsing');
      error.value = 'Failed to create conversation. Please try again.';
      initState.value = InitState.error;
      isLoading.value = false;
      return;
    }
    
    conversationId.value = convId;
    _log('CONVERSATION', '✅ conversationId stored in state: ${conversationId.value}');
    
    // Step 5: Fetch messages
    _logSection('STEP 3: FETCH MESSAGES');
    _logKeyValue('conversationIdInState', conversationId.value);
    _log('MESSAGES', '>>> Calling _fetchMessagesInternal(initialFetch: true)');
    
    final success = await _fetchMessagesInternal(initialFetch: true);
    
    if (!success) {
      _log('MESSAGES', '⚠️ WARNING: Failed to fetch messages, but continuing...');
    }
    
    // Step 6: Mark as initialized
    initState.value = InitState.success;
    isLoading.value = false;
    
    _logSection('INITIALIZATION COMPLETE');
    _logKeyValue('initState', 'success');
    _logKeyValue('isLoading', false);
    _logKeyValue('conversationId', conversationId.value);
    _logKeyValue('messagesCount', messages.length);
    
    // ASSERTION: Verify conversationId is set
    if (conversationId.value == 0) {
      _logFatal('ASSERTION FAILED: conversationId is 0 after initialization');
    }
    
    // Step 7: Start polling for new messages
    _startPolling();
    
    _logSection('========================================');
    _logSection('INITIALIZATION COMPLETE');
    _logSection('========================================');
  }

  Future<bool> _fetchMessagesInternal({bool initialFetch = false}) async {
    _logSection(initialFetch ? 'INITIAL MESSAGE FETCH' : 'POLLING MESSAGE FETCH');
    
    if (_currentProviderId == null) {
      _log('FETCH', '⚠️ Skipped - no providerId');
      return false;
    }
    
    _logKeyValue('conversationIdInState', conversationId.value);
    _logKeyValue('currentProviderId', _currentProviderId);
    
    try {
      _log('API', '>>> Fetching messages for provider: $_currentProviderId');
      
      final response = await _chatRepo.getMessages(
        providerId: _currentProviderId!,
        conversationId: conversationId.value > 0 ? conversationId.value : null,
      );

      _logSection('MESSAGE FETCH RESULT');
      _logKeyValue('response', response == null ? 'NULL' : 'NOT_NULL');
      
      if (response == null) {
        _log('API', '❌ Response is NULL');
        if (initialFetch) {
          _logBug('NULL response during initial fetch - this explains empty chat');
          error.value = 'Failed to load messages. Please check your connection.';
        }
        return false;
      }

      _logKeyValue('response.id (conversationId from API)', response.id ?? 'NULL');
      _logKeyValue('response.customer?.fullName', response.customer?.fullName ?? 'NULL');
      _logKeyValue('response.provider?.fullName', response.provider?.fullName ?? 'NULL');
      _logKeyValue('response.messages?.length', response.messages?.length ?? 0);

      // Update conversation data
      if (response.id != null && response.id! > 0) {
        conversationId.value = response.id!;
        _log('STATE', '✅ conversationId updated from API response: ${conversationId.value}');
      }
      customerProfileUrl.value = response.customer?.profilePicture ?? '';
      providerProfileUrl.value = response.provider?.profilePicture ?? '';
      
      final newMessages = response.messages ?? [];
      
      if (initialFetch) {
        _logSection('LOADING INITIAL MESSAGES');
        _seenMessageIds.clear();
        _seenClientMessageIds.clear();
        messages.clear();
        
        _logKeyValue('newMessages.length', newMessages.length);
        
        for (final msg in newMessages) {
          _seenMessageIds.add(msg.id);
          if (msg.clientMessageId != null) {
            _seenClientMessageIds.add(msg.clientMessageId!);
          }
          final timestamp = DateTime.tryParse(msg.createdAtFull)?.millisecondsSinceEpoch;
          if (timestamp != null && 
              (_lastMessageTimestamp == null || timestamp > _lastMessageTimestamp!)) {
            _lastMessageTimestamp = timestamp;
          }
        }
        
        messages.addAll(newMessages.map((m) => ChatMessageItem.fromChatMessage(m)));
        
        _logKeyValue('STATE_messagesCount', messages.length);
        
        if (messages.isEmpty) {
          _log('STATE', '⚠️ WARNING: Chat is EMPTY after loading', isWarning: true);
          _logBug('EMPTY CHAT: messages.length = 0');
        }
        
        // Mark as read if needed
        final hasUnread = messages.any((m) => !m.mine && !m.isRead);
        if (hasUnread && conversationId.value > 0) {
          _markConversationAsRead();
        }
      } else {
        _addMessages(newMessages);
      }

      return true;
    } catch (e, stack) {
      _log('ERROR', '❌ Exception in _fetchMessagesInternal: $e');
      _log('ERROR', 'Stack: $stack');
      if (initialFetch) {
        error.value = 'Failed to load messages';
      }
      return false;
    }
  }

  void _startPolling() {
    if (!_isScreenVisible) {
      _log('POLLING', 'Not starting - screen not visible');
      return;
    }
    _stopPolling();
    _pollingTimer = Timer.periodic(_normalPollingInterval, (_) => _pollNewMessages());
    _log('POLLING', 'Started with interval: ${_normalPollingInterval.inSeconds}s');
  }

  void _stopPolling() {
    if (_pollingTimer?.isActive == true) {
      _log('POLLING', 'Stopping active timer');
    }
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _pollNewMessages() async {
    _logSection('POLLING: FETCH NEW MESSAGES');
    
    if (_currentProviderId == null) {
      _log('POLLING', 'Skipped - no providerId');
      return;
    }
    
    if (conversationId.value <= 0) {
      _log('POLLING', '⚠️ Skipped - NO conversationId in state!', isWarning: true);
      _logBug('BUG: Polling with conversationId = 0 - this is wrong!');
      return;
    }
    
    _logKeyValue('conversationId', conversationId.value);
    
    try {
      final response = await _chatRepo.getMessages(
        providerId: _currentProviderId!,
        conversationId: conversationId.value,
        afterTimestamp: _lastMessageTimestamp,
      );

      if (response == null) {
        _consecutiveEmptyPolls++;
        _adjustPollingForIdle();
        return;
      }

      final newMessages = response.messages ?? [];
      
      _logKeyValue('newMessages.length', newMessages.length);
      
      if (newMessages.isEmpty) {
        _consecutiveEmptyPolls++;
        _adjustPollingForIdle();
        return;
      }

      _consecutiveEmptyPolls = 0;
      _addMessages(newMessages);
      
      // Update conversation data if changed
      if (response.id != null && response.id! > 0 && conversationId.value <= 0) {
        conversationId.value = response.id!;
        _log('STATE', '⚠️ conversationId was 0, updated to: ${conversationId.value}');
      }
      customerProfileUrl.value = response.customer?.profilePicture ?? customerProfileUrl.value;
      providerProfileUrl.value = response.provider?.profilePicture ?? providerProfileUrl.value;
    } catch (e) {
      _log('ERROR', 'Poll failed: $e');
    }
  }

  void _adjustPollingForIdle() {
    if (_consecutiveEmptyPolls >= 3 && _pollingTimer?.isActive == true) {
      _log('POLLING', 'Switching to idle mode (${_consecutiveEmptyPolls} empty polls)');
      _pollingTimer?.cancel();
      _pollingTimer = Timer.periodic(_idlePollingInterval, (_) => _pollNewMessages());
    }
  }

  void _addMessages(List<ChatMessage> newMessages) {
    final toAdd = <ChatMessageItem>[];
    
    for (final msg in newMessages) {
      // Check by server ID first
      final alreadySeenById = _seenMessageIds.contains(msg.id);
      // Also check by clientMessageId if present (for deduplication)
      final alreadySeenByClientId = msg.clientMessageId != null && 
          _seenClientMessageIds.contains(msg.clientMessageId);
      
      if (!alreadySeenById && !alreadySeenByClientId) {
        _seenMessageIds.add(msg.id);
        if (msg.clientMessageId != null) {
          _seenClientMessageIds.add(msg.clientMessageId!);
          _log('MESSAGES', 'Added clientMessageId to seen set: ${msg.clientMessageId}');
        }
        toAdd.add(ChatMessageItem.fromChatMessage(msg));
        
        final timestamp = DateTime.tryParse(msg.createdAtFull)?.millisecondsSinceEpoch;
        if (timestamp != null && 
            (_lastMessageTimestamp == null || timestamp > _lastMessageTimestamp!)) {
          _lastMessageTimestamp = timestamp;
        }
      } else {
        _log('MESSAGES', '⚠️ Skipping duplicate message id=${msg.id}, clientMessageId=${msg.clientMessageId}');
      }
    }

    if (toAdd.isEmpty) return;

    toAdd.sort((a, b) {
      final aTime = DateTime.tryParse(a.createdAt)?.millisecondsSinceEpoch ?? 0;
      final bTime = DateTime.tryParse(b.createdAt)?.millisecondsSinceEpoch ?? 0;
      return aTime.compareTo(bTime);
    });

    messages.addAll(toAdd);
    _log('MESSAGES', 'Added ${toAdd.length} messages. Total: ${messages.length}');

    final hasUnread = toAdd.any((m) => !m.mine && !m.isRead);
    if (hasUnread && conversationId.value > 0) {
      _markConversationAsRead();
    }
  }

  Future<void> refreshMessages() async {
    _logSection('MANUAL REFRESH');
    _logKeyValue('conversationId', conversationId.value);
    await _fetchMessagesInternal(initialFetch: false);
  }

  Future<bool> sendMessage(String content) async {
    _logSection('SEND MESSAGE (MOST CRITICAL)');
    _log('SEND', '>>> sendMessage: "$content"');
    
    _logKeyValue('content_preview', content.length > 30 ? '${content.substring(0, 30)}...' : content);
    _logKeyValue('conversationIdInState', conversationId.value);
    _logKeyValue('otherUserId', _currentProviderId ?? 'NULL');
    
    // CRITICAL ASSERTION
    if (conversationId.value <= 0) {
      _logFatal('!!! FATAL: conversationIdInState IS NULL OR ZERO !!!');
      _logFatal('THIS IS THE BUG: Sending message without conversation ID');
      _logFatal('conversationId = ${conversationId.value}');
      _logBug('This explains why sending creates a new chat');
      _log('SEND', 'Blocked - no valid conversation ID');
      return false;
    }
    
    if (initState.value != InitState.success) {
      _log('SEND', 'Blocked - not initialized (state: ${initState.value})');
      return false;
    }
    
    if (!isInitialized || _currentProviderId == null || content.trim().isEmpty) {
      _log('SEND', 'Blocked - missing data');
      return false;
    }

    if (isSending.value) {
      _log('SEND', 'Blocked - already sending');
      return false;
    }

    isSending.value = true;
    
    // Generate clientMessageId for idempotency (UUID)
    final clientMessageId = const Uuid().v4();
    _logKeyValue('clientMessageId (generated)', clientMessageId);
    
    // CRITICAL ASSERTION: Check message not already in UI by clientMessageId
    final existingByClientId = messages.any((m) => m.clientMessageId == clientMessageId);
    if (existingByClientId) {
      _logFatal('!!! FATAL: Duplicate detected - message with same clientMessageId already in UI !!!');
      _logBug('BUG: Message was added twice with same clientMessageId');
      isSending.value = false;
      return false;
    }
    
    // NO OPTIMISTIC INSERT - Only insert AFTER backend response (Option A)

    try {
      _logSection('SEND: API CALL');
      _logKeyValue('conversationId', conversationId.value);
      _logKeyValue('providerId', _currentProviderId);
      _logKeyValue('payload', '{"providerId": $_currentProviderId, "content": "$content", "clientMessageId": "$clientMessageId"}');
      
      final result = await _chatRepo.sendMessage(
        providerId: _currentProviderId!,
        content: content.trim(),
        clientMessageId: clientMessageId,
      );

      _logSection('SEND: RESULT');
      _logKeyValue('result', result == null ? 'NULL' : 'NOT_NULL');
      _logKeyValue('result?.success', result?.success);
      _logKeyValue('result?.error', result?.error);

      if (result != null && result.success == true) {
        _log('SEND', '✅ API confirmed message sent');
        _log('SEND', '🔄 Fetching updated message list...');
        
        // Fetch latest messages to get the message with server ID
        await _fetchMessagesInternal(initialFetch: false);
        
        // CRITICAL ASSERTION: Verify message now exists in UI
        final messageNowExists = messages.any((m) => m.clientMessageId == clientMessageId);
        if (!messageNowExists) {
          _logBug('⚠️ WARNING: After fetch, message not found in UI (may be in different fetch batch)');
        } else {
          final msg = messages.firstWhere((m) => m.clientMessageId == clientMessageId);
          _log('SEND', '✅ Message found in UI with id=${msg.id}, clientMessageId=$clientMessageId');
        }
        
        _log('SEND SUCCESS', 'Message sent successfully');
        isSending.value = false;
        return true;
      } else {
        _log('SEND', '❌ Failed: ${result?.error}');
        _logBug('Send failed - message NOT added to UI (correct behavior)');
        isSending.value = false;
        return false;
      }
    } catch (e) {
      _log('ERROR', '❌ Send exception: $e');
      _logBug('Send exception - message NOT added to UI (correct behavior)');
      isSending.value = false;
      return false;
    }
  }

  void _updateMessageStatus(int tempId, MessageStatus status) {
    final index = messages.indexWhere((m) => m.id == tempId);
    if (index != -1) {
      messages[index] = messages[index].copyWith(status: status);
      _logKeyValue('Message $tempId status updated to', status);
    }
  }

  Future<void> _markConversationAsRead() async {
    if (conversationId.value <= 0) {
      _log('MARK_READ', '⚠️ Skipped - no conversationId');
      return;
    }
    
    try {
      await _chatRepo.markAsRead(conversationId.value);
      for (int i = 0; i < messages.length; i++) {
        if (!messages[i].mine) {
          messages[i] = messages[i].copyWith(isRead: true);
        }
      }
    } catch (e) {
      _log('MARK_READ', '❌ Failed: $e');
    }
  }

  bool get isInitialized => initState.value == InitState.success;

  void clearCache() {
    _logSection('CLEAR CACHE');
    messages.clear();
    _seenMessageIds.clear();
    _seenClientMessageIds.clear();
    _lastMessageTimestamp = null;
    conversationId.value = 0;
    customerProfileUrl.value = '';
    providerProfileUrl.value = '';
    error.value = '';
    initState.value = InitState.idle;
  }

  @override
  void onClose() {
    _logSection('LIFECYCLE: onClose');
    _logKeyValue('conversationId', conversationId.value);
    _logKeyValue('messagesCount', messages.length);
    _stopPolling();
    clearCache();
    super.onClose();
  }
}

import 'dart:async';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/data/models/conversation_model.dart';
import 'package:canbridge_clean/src/data/repositories/deterministic_chat_repo.dart';

enum DeterministicInitState { idle, loading, success, error }
enum DeterministicMessageStatus { sending, sent, delivered, failed }

class DeterministicChatMessage {
  final int id;
  final String content;
  final int senderId;
  final int receiverId;
  final DateTime createdAt;
  bool isRead;
  DeterministicMessageStatus status;
  final bool isOptimistic;
  final String? tempId;

  DeterministicChatMessage({
    required this.id,
    required this.content,
    required this.senderId,
    required this.receiverId,
    required this.createdAt,
    this.isRead = false,
    this.status = DeterministicMessageStatus.delivered,
    this.isOptimistic = false,
    this.tempId,
  });

  bool get isMine => isOptimistic || id > 0;

  factory DeterministicChatMessage.fromChatMessage(ChatMessage msg, {DeterministicMessageStatus status = DeterministicMessageStatus.delivered}) {
    return DeterministicChatMessage(
      id: msg.id,
      content: msg.content,
      senderId: msg.senderId,
      receiverId: msg.receiverId,
      createdAt: msg.createdAt,
      isRead: msg.isRead,
      status: status,
      isOptimistic: false,
    );
  }

  DeterministicChatMessage copyWith({
    int? id,
    String? content,
    int? senderId,
    int? receiverId,
    DateTime? createdAt,
    bool? isRead,
    DeterministicMessageStatus? status,
    bool? isOptimistic,
    String? tempId,
  }) {
    return DeterministicChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      isOptimistic: isOptimistic ?? this.isOptimistic,
      tempId: tempId ?? this.tempId,
    );
  }
}

class DeterministicChatController extends GetxController {
  final DeterministicChatRepo _chatRepo;

  DeterministicChatController({required DeterministicChatRepo chatRepo}) : _chatRepo = chatRepo;

  final RxList<DeterministicChatMessage> messages = <DeterministicChatMessage>[].obs;
  final Rx<DeterministicInitState> initState = DeterministicInitState.idle.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;
  final RxString error = ''.obs;
  final RxInt conversationId = 0.obs;
  final RxInt otherUserId = 0.obs;
  final RxString otherUserName = ''.obs;
  final RxString otherUserProfileUrl = ''.obs;

  Timer? _pollingTimer;
  final Set<int> _seenMessageIds = {};
  DateTime? _lastMessageTime;
  bool _isScreenVisible = false;
  bool _isInitialized = false;
  int? _myUserId;

  static const Duration _normalPollingInterval = Duration(seconds: 5);
  static const Duration _activePollingInterval = Duration(seconds: 2);
  static const Duration _idlePollingInterval = Duration(seconds: 15);

  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);

  void _log(String prefix, String message) {
    print('[$_timestamp] [DET CHAT $prefix] $message');
  }

  @override
  void onClose() {
    _log('LIFECYCLE', 'onClose called');
    _stopPolling();
    super.onClose();
  }

  void setScreenVisible(bool visible) {
    _isScreenVisible = visible;
    _log('LIFECYCLE', 'Screen visible: $visible');
    
    if (visible) {
      _startPolling();
    } else {
      _stopPolling();
    }
  }

  Future<int?> _getMyUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.get('user_idCustumer') ?? 
                   prefs.get('customer_id') ??
                   prefs.getInt('customer_id');
    
    if (userId == null) return null;
    
    if (userId is int) return userId;
    return int.tryParse(userId.toString());
  }

  Future<void> initializeDeterministic({
    required int providerId,
    String? providerName,
    String? providerProfileUrl,
  }) async {
    _log('INIT', '========================================');
    _log('INIT', '>>> DETERMINISTIC INITIALIZATION START');
    _log('INIT', 'Provider ID: $providerId');
    
    if (_isInitialized && conversationId.value > 0 && otherUserId.value == providerId) {
      _log('INIT', 'Already initialized for this conversation, skipping');
      return;
    }
    
    if (providerId <= 0) {
      _log('INIT ERROR', 'Invalid provider ID');
      error.value = 'Invalid provider';
      initState.value = DeterministicInitState.error;
      return;
    }
    
    initState.value = DeterministicInitState.loading;
    isLoading.value = true;
    error.value = '';
    
    try {
      _myUserId = await _getMyUserId();
      
      if (_myUserId == null) {
        _log('INIT ERROR', 'User not authenticated');
        error.value = 'User not authenticated';
        initState.value = DeterministicInitState.error;
        isLoading.value = false;
        return;
      }
      
      _log('INIT', 'My user ID: $_myUserId');
      
      otherUserId.value = providerId;
      otherUserName.value = providerName ?? 'Provider';
      otherUserProfileUrl.value = providerProfileUrl ?? '';
      
      _log('INIT', 'Getting or creating conversation...');
      
      final conversation = await _chatRepo.getOrCreateConversationDeterministic(
        myUserId: _myUserId!,
        otherUserId: providerId,
      );
      
      if (conversation == null) {
        _log('INIT ERROR', 'Failed to get/create conversation');
        error.value = 'Failed to create conversation';
        initState.value = DeterministicInitState.error;
        isLoading.value = false;
        return;
      }
      
      conversationId.value = conversation.id;
      _log('INIT', 'Conversation ID: ${conversation.id}');
      
      _log('INIT', 'Fetching initial messages...');
      final initialMessages = await _chatRepo.getMessages(
        conversationId: conversation.id,
      );
      
      _loadMessages(initialMessages, isInitial: true);
      
      _isInitialized = true;
      initState.value = DeterministicInitState.success;
      isLoading.value = false;
      
      _log('INIT SUCCESS', 'Initialization complete!');
      _log('STATE', 'Messages: ${messages.length}, Conversation ID: ${conversationId.value}');
      
      _startPolling();
      
    } catch (e, stack) {
      _log('INIT ERROR', 'Exception: $e\n$stack');
      error.value = 'Failed to initialize chat: $e';
      initState.value = DeterministicInitState.error;
      isLoading.value = false;
    }
  }

  void _loadMessages(List<ChatMessage> newMessages, {bool isInitial = false}) {
    if (isInitial) {
      _seenMessageIds.clear();
      messages.clear();
    }
    
    final toAdd = <DeterministicChatMessage>[];
    
    for (final msg in newMessages) {
      if (!_seenMessageIds.contains(msg.id)) {
        _seenMessageIds.add(msg.id);
        toAdd.add(DeterministicChatMessage.fromChatMessage(msg));
        
        if (_lastMessageTime == null || msg.createdAt.isAfter(_lastMessageTime!)) {
          _lastMessageTime = msg.createdAt;
        }
      }
    }
    
    if (toAdd.isEmpty) return;
    
    toAdd.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    messages.addAll(toAdd);
    
    _log('MESSAGES', 'Added ${toAdd.length} messages. Total: ${messages.length}');
    
    final hasUnread = toAdd.any((m) => !m.isMine && !m.isRead);
    if (hasUnread && conversationId.value > 0) {
      _markAsRead();
    }
  }

  void _startPolling() {
    if (!_isScreenVisible) {
      _log('POLLING', 'Not starting - screen not visible');
      return;
    }
    
    if (conversationId.value <= 0) {
      _log('POLLING', 'Not starting - no conversation ID');
      return;
    }
    
    _stopPolling();
    _pollingTimer = Timer.periodic(_normalPollingInterval, (_) => _pollNewMessages());
    _log('POLLING', 'Started with interval: ${_normalPollingInterval.inSeconds}s');
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _pollNewMessages() async {
    if (!_isScreenVisible) return;
    if (conversationId.value <= 0) return;
    
    try {
      final afterTimestamp = _lastMessageTime?.millisecondsSinceEpoch;
      
      final newMessages = await _chatRepo.getMessages(
        conversationId: conversationId.value,
        afterTimestamp: afterTimestamp,
      );
      
      if (newMessages.isNotEmpty) {
        _loadMessages(newMessages);
      }
    } catch (e) {
      _log('POLLING', 'Poll failed: $e');
    }
  }

  Future<void> refreshMessages() async {
    _log('REFRESH', 'Manual refresh triggered');
    
    if (conversationId.value <= 0) return;
    
    final allMessages = await _chatRepo.getMessages(
      conversationId: conversationId.value,
    );
    
    _loadMessages(allMessages, isInitial: true);
  }

  Future<bool> sendMessageDeterministic(String content) async {
    _log('SEND', '>>> sendMessage: "$content"');
    
    if (initState.value != DeterministicInitState.success) {
      _log('SEND', 'Blocked - not initialized');
      return false;
    }
    
    if (conversationId.value <= 0) {
      _log('SEND', 'Blocked - no conversation ID');
      return false;
    }
    
    if (content.trim().isEmpty) {
      _log('SEND', 'Blocked - empty content');
      return false;
    }
    
    if (isSending.value) {
      _log('SEND', 'Blocked - already sending');
      return false;
    }
    
    isSending.value = true;
    
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final optimisticMessage = DeterministicChatMessage(
      id: -DateTime.now().millisecondsSinceEpoch,
      content: content.trim(),
      senderId: _myUserId ?? 0,
      receiverId: otherUserId.value,
      createdAt: DateTime.now(),
      isRead: false,
      status: DeterministicMessageStatus.sending,
      isOptimistic: true,
      tempId: tempId,
    );
    
    messages.add(optimisticMessage);
    _log('SEND', 'Added optimistic message. Total: ${messages.length}');
    
    try {
      final result = await _chatRepo.sendMessage(
        conversationId: conversationId.value,
        content: content.trim(),
      );
      
      if (result.success) {
        final index = messages.indexWhere((m) => m.tempId == tempId);
        
        if (result.message != null) {
          if (index != -1) {
            messages[index] = DeterministicChatMessage.fromChatMessage(
              result.message!,
              status: DeterministicMessageStatus.sent,
            );
          }
          
          if (!_seenMessageIds.contains(result.message!.id)) {
            _seenMessageIds.add(result.message!.id);
          }
        } else if (index != -1) {
          messages[index] = messages[index].copyWith(
            status: DeterministicMessageStatus.sent,
            isOptimistic: false,
          );
        }
        
        _log('SEND SUCCESS', 'Message sent');
        isSending.value = false;
        return true;
      } else {
        _log('SEND ERROR', 'Failed: ${result.error}');
        _updateMessageStatus(tempId, DeterministicMessageStatus.failed);
        isSending.value = false;
        return false;
      }
    } catch (e) {
      _log('SEND ERROR', 'Exception: $e');
      _updateMessageStatus(tempId, DeterministicMessageStatus.failed);
      isSending.value = false;
      return false;
    }
  }

  void _updateMessageStatus(String tempId, DeterministicMessageStatus status) {
    final index = messages.indexWhere((m) => m.tempId == tempId);
    if (index != -1) {
      messages[index] = messages[index].copyWith(status: status);
    }
  }

  Future<void> _markAsRead() async {
    if (conversationId.value <= 0) return;
    
    try {
      await _chatRepo.markAsRead(conversationId.value);
      
      for (int i = 0; i < messages.length; i++) {
        if (!messages[i].isMine) {
          messages[i] = messages[i].copyWith(isRead: true);
        }
      }
    } catch (e) {
      _log('MARK_READ', 'Failed: $e');
    }
  }

  bool get isInitialized => initState.value == DeterministicInitState.success && _isInitialized;

  void clearCache() {
    _log('CACHE', 'Clearing cache');
    messages.clear();
    _seenMessageIds.clear();
    _lastMessageTime = null;
    conversationId.value = 0;
    otherUserId.value = 0;
    otherUserName.value = '';
    otherUserProfileUrl.value = '';
    error.value = '';
    initState.value = DeterministicInitState.idle;
    _isInitialized = false;
    _stopPolling();
  }
}

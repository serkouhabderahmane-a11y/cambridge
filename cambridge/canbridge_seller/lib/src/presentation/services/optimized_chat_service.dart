import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChatLogger {
  static const String _prefix = '📱';
  static const bool CHAT_DEBUG = true;
  
  static void log(String message, {String? name}) {
    final logMessage = name != null ? '[$name] $message' : '$_prefix $message';
    developer.log(logMessage, name: name ?? 'CHAT');
    if (CHAT_DEBUG) {
      print('[${DateTime.now().toIso8601String().substring(11, 19)}] $logMessage');
    }
  }
  
  static void section(String title) {
    final separator = '=' * 70;
    print('\n$separator');
    print('[${DateTime.now().toIso8601String().substring(11, 19)}] 🔍 $title');
    print(separator);
  }
  
  static void keyValue(String key, dynamic value) {
    print('[${DateTime.now().toIso8601String().substring(11, 19)}]   $key: $value');
  }
  
  static void error(String message, {String? name}) {
    final logMessage = name != null ? '[$name] ❌ $message' : '❌ $message';
    developer.log(logMessage, name: name ?? 'CHAT_ERROR');
    print('[${DateTime.now().toIso8601String().substring(11, 19)}] $logMessage');
  }
  
  static void warning(String message, {String? name}) {
    final logMessage = name != null ? '[$name] ⚠️ $message' : '⚠️ $message';
    developer.log(logMessage, name: name ?? 'CHAT_WARNING');
    print('[${DateTime.now().toIso8601String().substring(11, 19)}] $logMessage');
  }
  
  static void fatal(String message) {
    final separator = '#' * 70;
    print('\n$separator');
    print('[${DateTime.now().toIso8601String().substring(11, 19)}] 💀 FATAL: $message');
    print(separator);
    print('\n');
  }
  
  static void bug(String message) {
    final separator = '!' * 70;
    print('\n$separator');
    print('[${DateTime.now().toIso8601String().substring(11, 19)}] 🐛 BUG: $message');
    print(separator);
    print('\n');
  }
  
  static void init({required String? conversationId, required String? customerId}) {
    section('CHAT INIT');
    log('[CHAT INIT] Chat screen opened');
    log('[CHAT INIT] conversationId: ${conversationId ?? "NULL ⚠️"}');
    log('[CHAT INIT] customerId: ${customerId ?? "NULL ⚠️"}');
    if (conversationId == null) {
      warning('[CHAT ERROR] conversationId is NULL - cannot fetch messages');
    }
    if (customerId == null) {
      warning('[CHAT ERROR] customerId is NULL - cannot determine ownership');
    }
  }
  
  static void initStart(String conversationId, String customerId) {
    log('[CHAT INIT START] conversationId: $conversationId | customerId: $customerId');
  }
  
  static void loading({required bool isLoading, String? context}) {
    log('[CHAT LOADING ${isLoading ? "TRUE" : "FALSE"}] ${context ?? ""}');
  }
  
  static void messagesCount(int count) {
    log('[CHAT MESSAGES COUNT] $count');
    if (count == 0) {
      warning('[CHAT EMPTY] No messages in conversation');
    }
  }
  
  static void uiState({required String state, int? messageCount, String? extra}) {
    log('[CHAT UI] State: $state | Messages: ${messageCount ?? "unknown"} | ${extra ?? ""}');
  }
  
  static void sendStart(String conversationId, String content) {
    final displayContent = content.length > 50 
        ? '${content.substring(0, 50)}...' 
        : content;
    log('[CHAT SEND START] conversationId: $conversationId | content: "$displayContent"');
  }
  
  static void sendData(String conversationId, Map<String, dynamic> payload) {
    log('[CHAT SEND DATA] conversationId: $conversationId | payload: $payload');
  }
  
  static void sendSuccess(String conversationId, int messageId) {
    log('[CHAT SEND SUCCESS] conversationId: $conversationId | messageId: $messageId');
  }
  
  static void sendError(String conversationId, String errorMsg, dynamic details) {
    error('[CHAT SEND ERROR] conversationId: $conversationId | error: $errorMsg | details: $details', name: 'CHAT_ERROR');
  }
  
  static void apiStart(String method, String endpoint, {Map<String, dynamic>? payload}) {
    section('API REQUEST: $method $endpoint');
    keyValue('METHOD', method);
    keyValue('ENDPOINT', endpoint);
    if (payload != null) {
      keyValue('PAYLOAD', payload);
    }
  }
  
  static void apiResponse(String endpoint, int statusCode, String? body) {
    keyValue('STATUS_CODE', statusCode);
    final bodyPreview = body != null && body.length > 200 
        ? '${body.substring(0, 200)}...' 
        : body;
    keyValue('RESPONSE_BODY', bodyPreview);
  }
  
  static void apiError(String endpoint, String errorType, dynamic error, StackTrace? stack) {
    error('[CHAT API ERROR] $endpoint | type: $errorType | error: $error', name: 'CHAT_ERROR');
    if (stack != null) {
      log('[CHAT API ERROR] Stack: $stack', name: 'CHAT_ERROR');
    }
  }
  
  static void state(String conversationId, String state, int messageCount) {
    log('[CHAT STATE] conversationId: $conversationId | state: $state | messages: $messageCount');
  }
  
  static void validationError(String field, dynamic value, {String? reason}) {
    warning('[CHAT VALIDATION ERROR] field: $field | value: $value | reason: ${reason ?? "invalid"}');
  }
  
  static void networkError(String conversationId, String errorType, dynamic error) {
    error('[CHAT NETWORK ERROR] conversationId: $conversationId | type: $errorType | error: $error', name: 'CHAT_NETWORK');
  }
  
  static void criticalFailure(String reason, {String? suggestion}) {
    fatal('[CHAT CRITICAL FAILURE] $reason | suggestion: ${suggestion ?? "check logs above"}');
  }
  
  static void dataCheck(String field, dynamic value, {bool isValid = true}) {
    log('[CHAT DATA CHECK] $field: ${value ?? "NULL"} | valid: $isValid');
    if (!isValid) {
      warning('[CHAT DATA CHECK] ⚠️ INVALID DATA for $field');
    }
  }
}

class ChatMessage {
  final int id;
  final String content;
  final DateTime createdAt;
  final int senderId;
  final int receiverId;
  final bool mine;
  final bool isRead;
  final MessageStatus status;

  ChatMessage({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.senderId,
    required this.receiverId,
    required this.mine,
    required this.isRead,
    this.status = MessageStatus.delivered,
  });

  ChatMessage copyWith({
    int? id,
    String? content,
    DateTime? createdAt,
    int? senderId,
    int? receiverId,
    bool? mine,
    bool? isRead,
    MessageStatus? status,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      mine: mine ?? this.mine,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json, String currentUserId) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    final sender = json['sender'];
    final receiver = json['receiver'];
    final senderId = parseInt(sender?['id']);
    final receiverId = parseInt(receiver?['id']);

    return ChatMessage(
      id: parseInt(json['id']),
      content: json['content'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      senderId: senderId,
      receiverId: receiverId,
      mine: currentUserId == senderId.toString(),
      isRead: json['is_read'] == 1 || json['is_read'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'sender_id': senderId,
      'receiver_id': receiverId,
      'is_read': isRead,
      'status': status.name,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatMessage && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum MessageStatus { sending, sent, delivered, failed }

class OptimisticMessage {
  final String tempId;
  final String content;
  final DateTime createdAt;
  final int? receiverId;

  OptimisticMessage({
    required this.tempId,
    required this.content,
    required this.createdAt,
    this.receiverId,
  });
}

class ChatCache {
  final Map<int, List<ChatMessage>> _cache = {};
  final Map<int, DateTime> _lastFetchTime = {};

  List<ChatMessage>? getMessages(int conversationId) => _cache[conversationId];
  
  void setMessages(int conversationId, List<ChatMessage> messages) {
    _cache[conversationId] = messages;
    _lastFetchTime[conversationId] = DateTime.now();
  }

  void addMessages(int conversationId, List<ChatMessage> newMessages) {
    final existing = _cache[conversationId] ?? [];
    final existingIds = existing.map((m) => m.id).toSet();
    final uniqueNew = newMessages.where((m) => !existingIds.contains(m.id)).toList();
    if (uniqueNew.isNotEmpty) {
      _cache[conversationId] = [...existing, ...uniqueNew];
    }
  }

  void addOptimisticMessage(int conversationId, ChatMessage message) {
    final existing = _cache[conversationId] ?? [];
    _cache[conversationId] = [...existing, message];
  }

  void updateMessageStatus(int conversationId, int messageId, MessageStatus status) {
    final messages = _cache[conversationId];
    if (messages == null) return;
    final index = messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      messages[index] = messages[index].copyWith(status: status);
    }
  }

  void removeOptimisticMessage(int conversationId, String tempId) {
    final messages = _cache[conversationId];
    if (messages == null) return;
    _cache[conversationId] = messages.where((m) => m.id != -1 || (m is OptimisticMessageHolder && m.tempId == tempId)).toList();
  }

  DateTime? getLastFetchTime(int conversationId) => _lastFetchTime[conversationId];

  bool shouldRefetch(int conversationId, Duration minInterval) {
    final lastFetch = _lastFetchTime[conversationId];
    if (lastFetch == null) return true;
    return DateTime.now().difference(lastFetch) > minInterval;
  }
}

class OptimisticMessageHolder extends ChatMessage {
  final String tempId;
  
  OptimisticMessageHolder({
    required this.tempId,
    required super.content,
    required super.createdAt,
    required super.senderId,
    required super.receiverId,
  }) : super(id: -1, mine: true, isRead: false, status: MessageStatus.sending);
}

class ChatPollingService {
  static const String baseUrl = "https://canbridge.devarch-digital.com/api";
  static const Duration defaultPollingInterval = Duration(seconds: 5);
  static const Duration minPollingInterval = Duration(seconds: 2);
  static const Duration maxPollingInterval = Duration(seconds: 10);
  static const bool CHAT_DEBUG = true;

  final http.Client _client;
  final ChatCache _cache;
  String? _token;
  String? _userId;
  
  Timer? _pollingTimer;
  int? _currentConversationId;
  Duration _currentInterval = defaultPollingInterval;
  bool _isPollingActive = false;
  bool _isUserActive = false;
  int _consecutiveFailures = 0;
  static const int _maxFailuresBeforeBackoff = 3;

  final StreamController<ChatUpdate> _updateController = StreamController<ChatUpdate>.broadcast();
  Stream<ChatUpdate> get updates => _updateController.stream;

  ChatPollingService({http.Client? client}) : _client = client ?? http.Client(), _cache = ChatCache();

  Future<void> initialize() async {
    ChatLogger.section('SELLER CHAT SERVICE INITIALIZE');
    print('[INIT] Loading token from SharedPreferences...');
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _userId = prefs.getString('user_id');
    
    ChatLogger.keyValue('token_loaded', _token != null);
    ChatLogger.keyValue('token_length', _token?.length ?? 0);
    ChatLogger.keyValue('userId', _userId ?? 'NULL');
    ChatLogger.keyValue('token_preview', _token != null ? '${_token!.substring(0, _token!.length > 10 ? 10 : _token!.length)}...' : 'NULL');
    
    if (_token == null) {
      ChatLogger.fatal('[INIT] TOKEN IS NULL - Cannot authenticate API requests!');
    }
    if (_userId == null) {
      ChatLogger.warning('[INIT] userId IS NULL');
    }
  }

  void startPolling(int conversationId) {
    ChatLogger.section('START POLLING');
    ChatLogger.keyValue('conversationId', conversationId);
    
    if (conversationId <= 0) {
      ChatLogger.fatal('[POLLING] Cannot start polling with invalid conversationId: $conversationId');
      return;
    }
    
    _currentConversationId = conversationId;
    _isPollingActive = true;
    _currentInterval = defaultPollingInterval;
    _schedulePolling();
  }

  void stopPolling() {
    ChatLogger.section('STOP POLLING');
    _isPollingActive = false;
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void setUserActive(bool active) {
    _isUserActive = active;
    if (_isPollingActive) {
      _currentInterval = active ? minPollingInterval : defaultPollingInterval;
      _reschedulePolling();
    }
  }

  void _schedulePolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer(_currentInterval, () async {
      if (_isPollingActive && _currentConversationId != null) {
        await _fetchNewMessages(_currentConversationId!);
        _schedulePolling();
      }
    });
    ChatLogger.log('[SCHEDULE] Next poll in ${_currentInterval.inSeconds}s');
  }

  void _reschedulePolling() {
    if (_pollingTimer?.isActive ?? false) {
      _schedulePolling();
    }
  }

  Future<List<ChatMessage>> fetchInitialMessages(int clientId, bool showLoading, {int? conversationId}) async {
    final cacheKey = conversationId ?? clientId;
    ChatLogger.section('FETCH INITIAL MESSAGES');
    ChatLogger.keyValue('clientId', clientId);
    ChatLogger.keyValue('conversationId (cacheKey)', cacheKey);
    ChatLogger.keyValue('showLoading', showLoading);
    
    if (_token == null) {
      ChatLogger.fatal('[INIT] Token is null, calling initialize()');
      await initialize();
    }
    
    if (_token == null) {
      ChatLogger.fatal('[INIT] STILL null after initialize - cannot proceed!');
      return [];
    }
    
    try {
      ChatLogger.apiStart('GET', '/provider/conversation/user/$clientId');
      
      final response = await _makeRequest(
        '/provider/conversation/user/$clientId',
      );
      
      if (response != null) {
        final data = response['data'];
        
        ChatLogger.keyValue('data_type', data.runtimeType.toString());
        ChatLogger.keyValue('data_keys', data is Map ? data.keys.toList() : 'N/A');
        
        final List<dynamic> messageData = data['messages'] ?? [];
        ChatLogger.keyValue('messages_count', messageData.length);
        
        final newMessages = messageData
            .map((e) => ChatMessage.fromJson(e, _userId ?? ''))
            .toList();
        
        newMessages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        _cache.setMessages(cacheKey, newMessages);
        _consecutiveFailures = 0;
        _resetPollingInterval();
        
        ChatLogger.log('[INIT] Parsed ${newMessages.length} messages');
        
        if (newMessages.isEmpty) {
          ChatLogger.warning('[INIT] Chat is EMPTY');
        } else {
          for (int i = 0; i < newMessages.length; i++) {
            final msg = newMessages[i];
            ChatLogger.keyValue('  [$i] id=${msg.id}', 'content="${msg.content.substring(0, msg.content.length > 30 ? 30 : msg.content.length)}..." mine=${msg.mine}');
          }
        }
        
        _updateController.add(ChatUpdate(
          conversationId: cacheKey,
          messages: _cache.getMessages(cacheKey) ?? [],
          type: ChatUpdateType.initialLoad,
        ));
        
        return newMessages;
      } else {
        ChatLogger.error('[INIT] FAILED - response was null', name: 'INIT');
      }
    } catch (e, stack) {
      ChatLogger.error('[INIT] EXCEPTION: $e\n$stack', name: 'INIT');
    }
    return [];
  }

  Future<void> _fetchNewMessages(int clientId) async {
    if (_token == null) {
      ChatLogger.warning('[POLL] Token null, initializing...');
      await initialize();
    }
    
    try {
      final response = await _makeRequest(
        '/provider/conversation/user/$clientId',
      );
      
      if (response != null) {
        final data = response['data'];
        final List<dynamic> messageData = data['messages'] ?? [];
        
        ChatLogger.keyValue('poll_messages_count', messageData.length);
        
        final newMessages = messageData
            .map((e) => ChatMessage.fromJson(e, _userId ?? ''))
            .toList();
        
        _cache.addMessages(clientId, newMessages);
        _consecutiveFailures = 0;
        _resetPollingInterval();
        
        _updateController.add(ChatUpdate(
          conversationId: clientId,
          messages: _filterInvalidMessages(clientId),
          type: ChatUpdateType.newMessages,
        ));
      } else {
        _consecutiveFailures++;
        _handlePollingBackoff();
        developer.log('CHAT_ERROR: Polling failed for clientId $clientId - stopping polling', name: 'CHAT_ERROR');
        stopPolling();
      }
    } catch (e) {
      _consecutiveFailures++;
      _handlePollingBackoff();
      developer.log('CHAT_ERROR: Polling exception for clientId $clientId: $e', name: 'CHAT_ERROR');
      if (_consecutiveFailures >= _maxFailuresBeforeBackoff) {
        developer.log('CHAT_ERROR: Max failures reached - stopping polling', name: 'CHAT_ERROR');
        stopPolling();
      }
    }
  }

  void _resetPollingInterval() {
    if (_consecutiveFailures == 0) {
      _currentInterval = _isUserActive ? minPollingInterval : defaultPollingInterval;
    }
  }

  void _handlePollingBackoff() {
    if (_consecutiveFailures >= _maxFailuresBeforeBackoff) {
      _currentInterval = Duration(
        seconds: (maxPollingInterval.inSeconds * 
          ((_consecutiveFailures - _maxFailuresBeforeBackoff + 1).clamp(1, 3)))
          .clamp(maxPollingInterval.inSeconds, maxPollingInterval.inSeconds * 3),
      );
      ChatLogger.warning('[BACKOFF] Consecutive failures: $_consecutiveFailures, new interval: ${_currentInterval.inSeconds}s');
    }
  }

  Future<bool> sendMessage(int conversationId, String content) async {
    ChatLogger.section('SEND MESSAGE (SELLER)');
    ChatLogger.keyValue('conversationId', conversationId);
    ChatLogger.keyValue('content_length', content.length);
    ChatLogger.keyValue('content_preview', content.length > 50 ? '${content.substring(0, 50)}...' : content);
    
    final trimmedContent = content.trim();
    
    if (_token == null) {
      ChatLogger.fatal('[SERVICE] Token is NULL or EMPTY!');
      return false;
    }

    if (trimmedContent.isEmpty) {
      ChatLogger.warning('[SERVICE] ABORTED - content is empty');
      return false;
    }

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    ChatLogger.keyValue('tempId', tempId);

    try {
      final url = Uri.parse('$baseUrl/provider/conversation/send-message/$conversationId');
      ChatLogger.keyValue('url', url);
      
      final payload = {'content': trimmedContent};
      ChatLogger.keyValue('payload', payload);
      
      ChatLogger.apiStart('POST', '/provider/conversation/send-message/$conversationId');
      
      final response = await _client.post(
        url,
        headers: _getHeaders(),
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 10));

      ChatLogger.apiResponse('/provider/conversation/send-message/$conversationId', response.statusCode, response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body) as Map<String, dynamic>;
        ChatLogger.keyValue('response_keys', responseData.keys.toList());
        
        // Try to find message data in various possible locations
        Map<String, dynamic>? messageData;
        
        if (responseData['data'] is Map<String, dynamic>) {
          messageData = responseData['data'] as Map<String, dynamic>;
        } else if (responseData['message'] is Map<String, dynamic>) {
          messageData = responseData['message'] as Map<String, dynamic>;
        } else if (responseData.containsKey('content')) {
          messageData = responseData;
        }
        
        if (messageData != null) {
          final rawContent = messageData['content'];
          ChatLogger.keyValue('parsed_content', rawContent ?? 'NULL');
          
          if (rawContent != null && rawContent is String && rawContent.trim().isNotEmpty) {
            final sentMessage = ChatMessage.fromJson(messageData, _userId ?? '');
            ChatLogger.log('[SERVICE] Parsed sentMessage.id: ${sentMessage.id}');
            ChatLogger.log('[SERVICE] SUCCESS - Message sent correctly');
            return true;
          }
        }
        
        ChatLogger.log('[SERVICE] SUCCESS - Got status 201/200, returning true');
        return true;
      } else {
        ChatLogger.error('[SERVICE] ERROR - HTTP ${response.statusCode}', name: 'SEND');
        _updateMessageStatus(conversationId, tempId, MessageStatus.failed);
        return false;
      }
    } on TimeoutException {
      ChatLogger.error('[SERVICE] ERROR - Request timed out!', name: 'SEND');
      _updateMessageStatus(conversationId, tempId, MessageStatus.failed);
      return false;
    } on http.ClientException catch (e) {
      ChatLogger.error('[SERVICE] ERROR - Client exception: $e', name: 'SEND');
      _updateMessageStatus(conversationId, tempId, MessageStatus.failed);
      return false;
    } catch (e, stack) {
      ChatLogger.error('[SERVICE] ERROR - Exception: $e\n$stack', name: 'SEND');
      _updateMessageStatus(conversationId, tempId, MessageStatus.failed);
      return false;
    }
  }

  List<ChatMessage> _filterInvalidMessages(int conversationId) {
    final messages = _cache.getMessages(conversationId) ?? [];
    final validMessages = messages.where((m) => _isValidMessage(m)).toList();
    
    if (validMessages.length != messages.length) {
      developer.log('[CHAT FILTER] Filtered out ${messages.length - validMessages.length} invalid messages', name: 'CHAT_FILTER');
    }
    
    return validMessages;
  }

  bool _isValidMessage(ChatMessage message) {
    if (message.id == -1 && message is OptimisticMessageHolder) {
      return message.content.trim().isNotEmpty;
    }
    return message.content.trim().isNotEmpty && message.id > 0;
  }

  void _removeOptimisticMessage(int conversationId, String tempId) {
    final messages = _cache.getMessages(conversationId);
    if (messages == null) return;
    
    _cache.setMessages(conversationId, 
      messages.where((m) => !(m is OptimisticMessageHolder && m.tempId == tempId)).toList()
    );
    
    developer.log('[CHAT REMOVE] Removed optimistic message with tempId: $tempId', name: 'CHAT_SEND');
  }

  void _updateMessageStatus(int conversationId, String tempId, MessageStatus status) {
    final messages = _cache.getMessages(conversationId);
    if (messages == null) return;
    
    final index = messages.indexWhere((m) => m is OptimisticMessageHolder && m.tempId == tempId);
    if (index != -1) {
      final updatedList = List<ChatMessage>.from(messages);
      updatedList[index] = updatedList[index].copyWith(status: status);
      _cache.setMessages(conversationId, updatedList);
      
      _updateController.add(ChatUpdate(
        conversationId: conversationId,
        messages: _filterInvalidMessages(conversationId),
        type: ChatUpdateType.statusUpdate,
      ));
    }
  }

  Future<void> retryFailedMessage(int conversationId, String tempId, String content) async {
    _updateMessageStatus(conversationId, tempId, MessageStatus.sending);
    await sendMessage(conversationId, content);
  }

  List<ChatMessage>? getCachedMessages(int conversationId) => _cache.getMessages(conversationId);

  Future<Map<String, dynamic>?> _makeRequest(String endpoint) async {
    ChatLogger.apiStart('GET', '$baseUrl$endpoint');
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: _getHeaders(),
      ).timeout(const Duration(seconds: 15));

      ChatLogger.apiResponse(endpoint, response.statusCode, response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        ChatLogger.apiError(endpoint, 'http_${response.statusCode}', 'Failed with status ${response.statusCode}', null);
      }
    } catch (e, stack) {
      ChatLogger.apiError(endpoint, e.runtimeType.toString(), e, stack);
    }
    return null;
  }

  Map<String, String> _getHeaders() => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<void> markAsRead(int conversationId) async {
    if (_token == null) {
      ChatLogger.warning('[MARK_READ] Token null, initializing...');
      await initialize();
    }
    
    try {
      await _client.post(
        Uri.parse('$baseUrl/provider/conversation/$conversationId/mark-as-read'),
        headers: _getHeaders(),
      ).timeout(const Duration(seconds: 5));
    } catch (e, stack) {
      ChatLogger.apiError('/provider/conversation/$conversationId/mark-as-read', 'mark_read_error', e, stack);
    }
  }

  void dispose() {
    ChatLogger.section('DISPOSE SERVICE');
    stopPolling();
    _updateController.close();
    _client.close();
  }
}

enum ChatUpdateType { initialLoad, newMessages, optimisticUpdate, messageSent, statusUpdate }

class ChatUpdate {
  final int conversationId;
  final List<ChatMessage> messages;
  final ChatUpdateType type;

  ChatUpdate({
    required this.conversationId,
    required this.messages,
    required this.type,
  });
}

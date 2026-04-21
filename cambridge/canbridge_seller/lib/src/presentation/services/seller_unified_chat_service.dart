import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Conversation {
  final int id;
  final int participantAId;
  final int participantBId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.participantAId,
    required this.participantBId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] ?? 0,
      participantAId: _parseInt(json['participant_a_id']) ?? 0,
      participantBId: _parseInt(json['participant_b_id']) ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class ChatMessage {
  final int id;
  final String content;
  final int senderId;
  final int receiverId;
  final DateTime createdAt;
  final bool isRead;
  final int conversationId;
  MessageStatus status;

  ChatMessage({
    required this.id,
    required this.content,
    required this.senderId,
    required this.receiverId,
    required this.createdAt,
    required this.isRead,
    required this.conversationId,
    this.status = MessageStatus.delivered,
  });

  bool isMine(int myUserId) => senderId == myUserId;

  factory ChatMessage.fromJson(Map<String, dynamic> json, int conversationId, int currentUserId) {
    final senderData = json['sender'];
    final receiverData = json['receiver'];
    
    return ChatMessage(
      id: _parseInt(senderData?['id']) ?? 
           _parseInt(json['sender_id']) ?? 
           json['id'] ?? 0,
      content: json['content'] ?? '',
      senderId: _parseInt(senderData?['id']) ?? _parseInt(json['sender_id']) ?? 0,
      receiverId: _parseInt(receiverData?['id']) ?? _parseInt(json['receiver_id']) ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? json['created_at_full'] ?? '') ?? DateTime.now(),
      isRead: json['is_read'] == 1 || json['is_read'] == true,
      conversationId: conversationId,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  ChatMessage copyWith({MessageStatus? status}) {
    return ChatMessage(
      id: id,
      content: content,
      senderId: senderId,
      receiverId: receiverId,
      createdAt: createdAt,
      isRead: isRead,
      conversationId: conversationId,
      status: status ?? this.status,
    );
  }
}

enum MessageStatus { sending, sent, delivered, failed }

class OptimisticMessage {
  final String tempId;
  final String content;
  final DateTime createdAt;
  final int senderId;
  final int receiverId;

  OptimisticMessage({
    required this.tempId,
    required this.content,
    required this.createdAt,
    required this.senderId,
    required this.receiverId,
  });
}

class SellerChatContact {
  final int conversationId;
  final int otherUserId;
  final String otherUserName;
  final String otherUserProfileImage;
  final String lastMessage;
  final DateTime lastMessageTime;
  final bool hasUnreadMessages;
  final int lastMessageSenderId;

  SellerChatContact({
    required this.conversationId,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserProfileImage,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.hasUnreadMessages,
    required this.lastMessageSenderId,
  });

  factory SellerChatContact.fromJson(Map<String, dynamic> json, int currentUserId) {
    final messages = json['messages'] as List? ?? [];
    final lastMessage = messages.isNotEmpty ? messages.last : null;
    
    final customer = json['customer'];
    final provider = json['provider'];
    
    final isCurrentUserProvider = currentUserId == _parseInt(provider?['id']);
    
    final otherUser = isCurrentUserProvider ? customer : provider;
    
    final lastMessageSenderId = _parseInt(lastMessage?['sender']?['id']) ?? 0;
    final isRead = lastMessage?['is_read'] == 1 || lastMessageSenderId == currentUserId;

    return SellerChatContact(
      conversationId: json['id'] ?? 0,
      otherUserId: _parseInt(otherUser?['id']) ?? 0,
      otherUserName: otherUser?['full_name'] ?? 'Unknown',
      otherUserProfileImage: otherUser?['profile_picture'] ?? '',
      lastMessage: lastMessage?['content'] ?? '',
      lastMessageTime: DateTime.tryParse(lastMessage?['created_at'] ?? '') ?? DateTime.now(),
      hasUnreadMessages: !isRead,
      lastMessageSenderId: lastMessageSenderId,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class SellerUnifiedChatService {
  static const String baseUrl = 'https://canbridge.devarch-digital.com/api';
  static const Duration defaultPollingInterval = Duration(seconds: 5);
  static const Duration minPollingInterval = Duration(seconds: 2);
  static const Duration maxPollingInterval = Duration(seconds: 15);

  final http.Client _client;
  String? _token;
  int? _myUserId;
  
  Timer? _inboxPollingTimer;
  Timer? _chatPollingTimer;
  int? _currentConversationId;
  Duration _currentChatInterval = defaultPollingInterval;
  bool _isPollingActive = false;
  bool _isUserActive = false;
  int _consecutiveFailures = 0;
  static const int _maxFailuresBeforeBackoff = 3;

  final Map<int, List<ChatMessage>> _messageCache = {};
  final Map<int, DateTime> _lastFetchTime = {};
  final Set<int> _seenMessageIds = {};
  DateTime? _lastMessageTime;

  final StreamController<List<SellerChatContact>> _inboxController = StreamController<List<SellerChatContact>>.broadcast();
  final StreamController<ChatUpdate> _chatUpdateController = StreamController<ChatUpdate>.broadcast();
  
  Stream<List<SellerChatContact>> get inboxStream => _inboxController.stream;
  Stream<ChatUpdate> get chatUpdates => _chatUpdateController.stream;

  final Map<String, Completer<Conversation>> _pendingConversationRequests = {};

  SellerUnifiedChatService({http.Client? client}) : _client = client ?? http.Client();

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _myUserId = _parseInt(prefs.get('user_id')) ?? _parseInt(prefs.get('provider_id'));
  }

  int? get myUserId => _myUserId;

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  void startInboxPolling() {
    _inboxPollingTimer?.cancel();
    _inboxPollingTimer = Timer.periodic(defaultPollingInterval, (_) => _pollInbox());
    _pollInbox();
  }

  void stopInboxPolling() {
    _inboxPollingTimer?.cancel();
    _inboxPollingTimer = null;
  }

  Future<void> _pollInbox() async {
    try {
      final contacts = await getAllConversations();
      _inboxController.add(contacts);
    } catch (e) {
      // Silent fail for polling
    }
  }

  Future<List<SellerChatContact>> getAllConversations() async {
    if (_myUserId == null) await initialize();
    
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/conversations'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as List? ?? [];
        
        return data
            .map((c) => SellerChatContact.fromJson(c as Map<String, dynamic>, _myUserId!))
            .toList();
      }
    } catch (e) {
      // Silent fail
    }
    return [];
  }

  Future<Conversation?> getConversationDirect({
    required int myUserId,
    required int otherUserId,
  }) async {
    try {
      final sortedIds = [myUserId, otherUserId]..sort();
      final url = '$baseUrl/conversations/direct?userA=${sortedIds[0]}&userB=${sortedIds[1]}';
      
      final response = await _client.get(
        Uri.parse(url),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        if (json.containsKey('data') && json['data'] != null) {
          return Conversation.fromJson(json['data'] as Map<String, dynamic>);
        }
      }
    } catch (e) {
      // Silent fail
    }
    return null;
  }

  Future<Conversation> getOrCreateConversationDeterministic({
    required int myUserId,
    required int otherUserId,
  }) async {
    final requestKey = 'conversation_${myUserId}_$otherUserId';
    
    if (_pendingConversationRequests.containsKey(requestKey)) {
      return _pendingConversationRequests[requestKey]!.future;
    }
    
    final completer = Completer<Conversation>();
    _pendingConversationRequests[requestKey] = completer;
    
    try {
      final existing = await getConversationDirect(
        myUserId: myUserId,
        otherUserId: otherUserId,
      );
      
      if (existing != null) {
        completer.complete(existing);
        return existing;
      }
      
      final created = await _createConversation(
        myUserId: myUserId,
        otherUserId: otherUserId,
      );
      completer.complete(created);
      return created;
    } catch (e) {
      completer.completeError(e);
      rethrow;
    } finally {
      _pendingConversationRequests.remove(requestKey);
    }
  }

  Future<Conversation> _createConversation({
    required int myUserId,
    required int otherUserId,
  }) async {
    try {
      final sortedIds = [myUserId, otherUserId]..sort();
      
      final response = await _client.post(
        Uri.parse('$baseUrl/conversations/direct'),
        headers: _getHeaders(),
        body: jsonEncode({
          'user_a_id': sortedIds[0],
          'user_b_id': sortedIds[1],
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201 || response.statusCode == 202) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        
        if (json.containsKey('data')) {
          return Conversation.fromJson(json['data'] as Map<String, dynamic>);
        }
        if (json['id'] != null) {
          return Conversation.fromJson(json);
        }
      }
      
      final existing = await getConversationDirect(
        myUserId: myUserId,
        otherUserId: otherUserId,
      );
      
      if (existing != null) return existing;
      
      throw Exception('Failed to create conversation');
    } catch (e) {
      rethrow;
    }
  }

  void startChatPolling(int conversationId) {
    _currentConversationId = conversationId;
    _isPollingActive = true;
    _currentChatInterval = defaultPollingInterval;
    _scheduleChatPolling();
  }

  void stopChatPolling() {
    _isPollingActive = false;
    _chatPollingTimer?.cancel();
    _chatPollingTimer = null;
  }

  void _scheduleChatPolling() {
    _chatPollingTimer?.cancel();
    _chatPollingTimer = Timer(_currentChatInterval, () async {
      if (_isPollingActive && _currentConversationId != null) {
        await _pollChatMessages(_currentConversationId!);
        _scheduleChatPolling();
      }
    });
  }

  void setUserActive(bool active) {
    _isUserActive = active;
    if (_isPollingActive) {
      _currentChatInterval = active ? minPollingInterval : defaultPollingInterval;
    }
  }

  Future<List<ChatMessage>> fetchInitialMessages(int conversationId) async {
    if (_myUserId == null) await initialize();
    
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/conversations/$conversationId/messages'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as List? ?? [];
        
        final messages = data
            .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>, conversationId, _myUserId!))
            .toList();
        
        messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        
        _messageCache[conversationId] = messages;
        _lastFetchTime[conversationId] = DateTime.now();
        
        for (final msg in messages) {
          _seenMessageIds.add(msg.id);
          if (_lastMessageTime == null || msg.createdAt.isAfter(_lastMessageTime!)) {
            _lastMessageTime = msg.createdAt;
          }
        }
        
        _consecutiveFailures = 0;
        
        return messages;
      }
    } catch (e) {
      _consecutiveFailures++;
      _handleBackoff();
    }
    return [];
  }

  Future<void> _pollChatMessages(int conversationId) async {
    if (_myUserId == null) return;
    
    try {
      final afterTimestamp = _lastMessageTime?.millisecondsSinceEpoch;
      var url = '$baseUrl/conversations/$conversationId/messages';
      if (afterTimestamp != null) {
        url += '?after=$afterTimestamp';
      }
      
      final response = await _client.get(
        Uri.parse(url),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as List? ?? [];
        
        final newMessages = data
            .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>, conversationId, _myUserId!))
            .toList();
        
        final existing = _messageCache[conversationId] ?? [];
        final existingIds = existing.map((m) => m.id).toSet();
        final uniqueNew = newMessages.where((m) => !existingIds.contains(m.id)).toList();
        
        if (uniqueNew.isNotEmpty) {
          for (final msg in uniqueNew) {
            _seenMessageIds.add(msg.id);
            if (_lastMessageTime == null || msg.createdAt.isAfter(_lastMessageTime!)) {
              _lastMessageTime = msg.createdAt;
            }
          }
          
          _messageCache[conversationId] = [...existing, ...uniqueNew];
          
          _chatUpdateController.add(ChatUpdate(
            conversationId: conversationId,
            messages: _messageCache[conversationId] ?? [],
            type: ChatUpdateType.newMessages,
          ));
        }
        
        _consecutiveFailures = 0;
      }
    } catch (e) {
      _consecutiveFailures++;
      _handleBackoff();
    }
  }

  void _handleBackoff() {
    if (_consecutiveFailures >= _maxFailuresBeforeBackoff) {
      final backoffSeconds = (10 * (_consecutiveFailures - _maxFailuresBeforeBackoff + 1)).clamp(10, 30);
      _currentChatInterval = Duration(seconds: backoffSeconds);
    }
  }

  Future<bool> sendMessage(int conversationId, String content) async {
    if (_myUserId == null) await initialize();
    if (content.trim().isEmpty) return false;
    
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/conversations/$conversationId/messages'),
        headers: _getHeaders(),
        body: jsonEncode({'content': content.trim()}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        
        if (json.containsKey('data') || json['id'] != null) {
          final messageData = json.containsKey('data') ? json['data'] : json;
          final sentMessage = ChatMessage.fromJson(messageData as Map<String, dynamic>, conversationId, _myUserId!);
          
          final existing = _messageCache[conversationId] ?? [];
          _messageCache[conversationId] = [...existing, sentMessage];
          _seenMessageIds.add(sentMessage.id);
          
          _chatUpdateController.add(ChatUpdate(
            conversationId: conversationId,
            messages: _messageCache[conversationId] ?? [],
            type: ChatUpdateType.messageSent,
          ));
        }
        
        return true;
      }
    } catch (e) {
      // Silent fail
    }
    return false;
  }

  Future<void> markAsRead(int conversationId) async {
    try {
      await _client.post(
        Uri.parse('$baseUrl/conversations/$conversationId/mark-as-read'),
        headers: _getHeaders(),
      );
    } catch (e) {
      // Silent fail
    }
  }

  List<ChatMessage>? getCachedMessages(int conversationId) => _messageCache[conversationId];

  void dispose() {
    stopInboxPolling();
    stopChatPolling();
    _inboxController.close();
    _chatUpdateController.close();
    _client.close();
  }
}

enum ChatUpdateType { initialLoad, newMessages, messageSent, statusUpdate }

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

class Completer<T> {
  final Future<T> future;
  final void Function(T) complete;
  final void Function(Object) completeError;

  Completer._({
    required this.future,
    required this.complete,
    required this.completeError,
  });

  factory Completer() {
    late final Future<T> future;
    T? _result;
    Object? _error;
    bool _isComplete = false;
    final _completers = <void Function()>[];

    future = Future<T>(() async {
      while (!_isComplete) {
        await Future.delayed(const Duration(milliseconds: 10));
      }
      if (_error != null) throw _error!;
      return _result as T;
    });

    return Completer._(
      future: future,
      complete: (value) {
        _result = value;
        _isComplete = true;
        for (final c in _completers) c();
      },
      completeError: (error) {
        _error = error;
        _isComplete = true;
        for (final c in _completers) c();
      },
    );
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/data/models/conversation_model.dart';

abstract class DeterministicChatRepo {
  static const String _baseUrl = 'https://canbridge.devarch-digital.com/api';
  
  final Map<String, Completer<dynamic>> _pendingRequests = {};
  
  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);
  
  void _log(String prefix, String message) {
    print('[$_timestamp] [DETERMINISTIC CHAT $prefix] $message');
  }

  Future<int?> getMyUserId();
  
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('tokenClient');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  T? _runSync<T>(T Function() action) {
    return action();
  }

  Future<Conversation?> getConversationDirect({
    required int myUserId,
    required int otherUserId,
  }) async {
    _log('DIRECT_GET', 'Fetching conversation for pair ($myUserId, $otherUserId)');
    
    try {
      final headers = await _getHeaders();
      final sortedIds = [myUserId, otherUserId]..sort();
      final url = '${_baseUrl}/conversations/direct?userA=${sortedIds[0]}&userB=${sortedIds[1]}';
      
      _log('DIRECT_GET', 'URL: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      _log('DIRECT_GET', 'Status: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        
        if (json.containsKey('data') && json['data'] != null) {
          final data = json['data'] as Map<String, dynamic>;
          if (data['id'] != null) {
            final conversation = Conversation.fromJson(data);
            _log('DIRECT_GET', 'Found conversation ID: ${conversation.id}');
            return conversation;
          }
        }
        
        _log('DIRECT_GET', 'No existing conversation found');
        return null;
      }
      
      if (response.statusCode == 404) {
        _log('DIRECT_GET', 'Conversation not found (404)');
        return null;
      }
      
      _log('DIRECT_GET', 'Error: ${response.statusCode}');
      return null;
    } catch (e) {
      _log('DIRECT_GET', 'Exception: $e');
      return null;
    }
  }

  Future<Conversation> getOrCreateConversationDeterministic({
    required int myUserId,
    required int otherUserId,
  }) async {
    _log('GET_OR_CREATE', 'Starting for pair ($myUserId, $otherUserId)');
    
    final requestKey = 'conversation_${myUserId}_$otherUserId';
    
    if (_pendingRequests.containsKey(requestKey)) {
      _log('GET_OR_CREATE', 'Request already pending, waiting...');
      final result = await _pendingRequests[requestKey]!.future;
      return result as Conversation;
    }
    
    final completer = Completer<Conversation>();
    _pendingRequests[requestKey] = completer;
    
    try {
      final existing = await getConversationDirect(
        myUserId: myUserId,
        otherUserId: otherUserId,
      );
      
      if (existing != null) {
        _log('GET_OR_CREATE', 'Existing conversation found: ${existing.id}');
        completer.complete(existing);
        return existing;
      }
      
      _log('GET_OR_CREATE', 'No existing conversation, creating...');
      final created = await _createConversation(
        myUserId: myUserId,
        otherUserId: otherUserId,
      );
      completer.complete(created);
      return created;
    } catch (e) {
      _log('GET_OR_CREATE', 'Error: $e');
      completer.completeError(e);
      rethrow;
    } finally {
      _pendingRequests.remove(requestKey);
    }
  }

  Future<Conversation> _createConversation({
    required int myUserId,
    required int otherUserId,
  }) async {
    _log('CREATE', 'Creating conversation for pair ($myUserId, $otherUserId)');
    
    try {
      final headers = await _getHeaders();
      final sortedIds = [myUserId, otherUserId]..sort();
      
      final response = await http.post(
        Uri.parse('${_baseUrl}/conversations/direct'),
        headers: headers,
        body: jsonEncode({
          'user_a_id': sortedIds[0],
          'user_b_id': sortedIds[1],
        }),
      );
      
      _log('CREATE', 'Status: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201 || response.statusCode == 202) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        
        if (json.containsKey('data') && json['data'] != null) {
          final data = json['data'] as Map<String, dynamic>;
          final conversation = Conversation.fromJson(data);
          _log('CREATE', 'Created conversation ID: ${conversation.id}');
          return conversation;
        }
        
        if (json['id'] != null) {
          final conversation = Conversation.fromJson(json);
          _log('CREATE', 'Created conversation ID: ${conversation.id}');
          return conversation;
        }
      }
      
      final existing = await getConversationDirect(
        myUserId: myUserId,
        otherUserId: otherUserId,
      );
      
      if (existing != null) {
        _log('CREATE', 'Found existing after create attempt: ${existing.id}');
        return existing;
      }
      
      throw Exception('Failed to create conversation');
    } catch (e) {
      _log('CREATE', 'Exception: $e');
      rethrow;
    }
  }

  Future<List<ChatContact>> getAllConversations() async {
    _log('INBOX', 'Fetching all conversations');
    
    try {
      final myUserId = await getMyUserId();
      if (myUserId == null) {
        _log('INBOX', 'User not authenticated');
        return [];
      }
      
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${_baseUrl}/conversations'),
        headers: headers,
      );
      
      _log('INBOX', 'Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as List? ?? [];
        
        _log('INBOX', 'Found ${data.length} conversations');
        
        return data
            .map((c) => ChatContact.fromJson(c as Map<String, dynamic>, myUserId))
            .toList();
      }
      
      return [];
    } catch (e) {
      _log('INBOX', 'Exception: $e');
      return [];
    }
  }

  Future<List<ChatMessage>> getMessages({
    required int conversationId,
    int? afterTimestamp,
  }) async {
    _log('MESSAGES', 'Fetching messages for conversation $conversationId');
    
    try {
      final myUserId = await getMyUserId();
      if (myUserId == null) return [];
      
      final headers = await _getHeaders();
      var url = '${_baseUrl}/conversations/$conversationId/messages';
      
      if (afterTimestamp != null) {
        url += '?after=$afterTimestamp';
      }
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      _log('MESSAGES', 'Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as List? ?? [];
        
        _log('MESSAGES', 'Found ${data.length} messages');
        
        return data
            .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>, conversationId, myUserId))
            .toList();
      }
      
      return [];
    } catch (e) {
      _log('MESSAGES', 'Exception: $e');
      return [];
    }
  }

  Future<SendMessageResult> sendMessage({
    required int conversationId,
    required String content,
  }) async {
    _log('SEND', 'Sending message to conversation $conversationId');
    
    try {
      final myUserId = await getMyUserId();
      if (myUserId == null) {
        return SendMessageResult.failure('Not authenticated');
      }
      
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${_baseUrl}/conversations/$conversationId/messages'),
        headers: headers,
        body: jsonEncode({'content': content}),
      );
      
      _log('SEND', 'Status: ${response.statusCode}');
      
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      json['status_code'] = response.statusCode;
      
      return SendMessageResult.fromJson(json, conversationId, myUserId);
    } catch (e) {
      _log('SEND', 'Exception: $e');
      return SendMessageResult.failure(e.toString());
    }
  }

  Future<bool> markAsRead(int conversationId) async {
    _log('MARK_READ', 'Marking conversation $conversationId as read');
    
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${_baseUrl}/conversations/$conversationId/mark-as-read'),
        headers: headers,
      );
      
      _log('MARK_READ', 'Status: ${response.statusCode}');
      
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      _log('MARK_READ', 'Exception: $e');
      return false;
    }
  }
}

class Completer<T> {
  final _completer = _InternalCompleter<T>();
  
  Future<T> get future => _completer.future;
  
  void complete(T value) => _completer.complete(value);
  void completeError(Object error) => _completer.completeError(error);
}

class _InternalCompleter<T> {
  late final Future<T> future;
  
  _InternalCompleter() {
    future = Future<T>(() async {
      final result = await _waitForComplete();
      return result as T;
    });
  }
  
  T? _result;
  Object? _error;
  bool _isComplete = false;
  final List<void Function()> _callbacks = [];
  
  Future<T> _waitForComplete() async {
    while (!_isComplete) {
      await Future.delayed(const Duration(milliseconds: 10));
    }
    if (_error != null) {
      throw _error!;
    }
    return _result as T;
  }
  
  void complete(T value) {
    _result = value;
    _isComplete = true;
    for (final callback in _callbacks) {
      callback();
    }
  }
  
  void completeError(Object error) {
    _error = error;
    _isComplete = true;
    for (final callback in _callbacks) {
      callback();
    }
  }
}

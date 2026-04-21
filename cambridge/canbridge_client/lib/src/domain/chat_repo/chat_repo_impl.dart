import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/data/models/chat_model.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo.dart';

class ChatRepoImpl implements ChatRepo {
  static const String _baseUrl = 'https://canbridge.devarch-digital.com/api';
  static const bool CHAT_DEBUG = true;

  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);

  void _log(String prefix, String message, {bool isError = false, bool isWarning = false}) {
    final emoji = isError ? '❌' : (isWarning ? '⚠️' : '📱');
    print('[$_timestamp] [CHAT REPO $prefix] $emoji $message');
  }

  void _logSection(String title) {
    print('\n${'=' * 60}');
    print('[$_timestamp] [CHAT REPO] 🔍 $title');
    print('=' * 60);
  }

  void _logKeyValue(String key, dynamic value) {
    print('[$_timestamp] [CHAT REPO]   $key: $value');
  }

  @override
  Future<String?> getMyId() async {
    _logSection('PHASE 1: GET MY ID (AUTH)');
    _log('AUTH', '>>> getMyId() STARTING');
    
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Try multiple possible keys
      final userIdCustumer = prefs.get('user_idCustumer');
      final customerIdStr = prefs.get('customer_id');
      final customerIdInt = prefs.getInt('customer_id');
      
      _logKeyValue('user_idCustumer (raw)', userIdCustumer);
      _logKeyValue('customer_id (String raw)', customerIdStr);
      _logKeyValue('customer_id (int raw)', customerIdInt);
      
      String? userId;
      String? source;
      
      if (userIdCustumer != null) {
        userId = userIdCustumer.toString();
        source = 'user_idCustumer';
      } else if (customerIdStr != null) {
        userId = customerIdStr.toString();
        source = 'customer_id (String)';
      } else if (customerIdInt != null) {
        userId = customerIdInt.toString();
        source = 'customer_id (int)';
      }
      
      _logKeyValue('SELECTED userId', userId ?? 'NULL');
      _logKeyValue('SELECTED source', source ?? 'NONE');
      _logKeyValue('userId runtimeType', userId?.runtimeType.toString() ?? 'N/A');
      
      if (userId == null) {
        _log('AUTH', '❌ FAILURE: No user ID found in any storage key', isError: true);
        _log('AUTH', '<<< getMyId() returning: NULL');
        return null;
      }
      
      final result = userId.toString();
      _log('AUTH', '✅ SUCCESS: <<< getMyId() returning: $result');
      return result;
    } catch (e, stack) {
      _log('AUTH', '❌ EXCEPTION in getMyId(): $e', isError: true);
      _log('AUTH', 'Stack trace: $stack', isError: true);
      return null;
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('tokenClient');
    _logKeyValue('tokenClient present', token != null);
    if (token != null) {
      _logKeyValue('token length', token.length);
    }
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<int?> getOrCreateConversation({
    required int providerId,
  }) async {
    _logSection('PHASE 2: GET OR CREATE CONVERSATION');
    
    // Log entry point
    final myId = await getMyId();
    _logKeyValue('CURRENT_USER_ID', myId ?? 'NULL');
    _logKeyValue('OTHER_USER_ID (providerId)', providerId);
    _logKeyValue('ROLE', 'client');
    
    if (myId == null) {
      _log('CONVERSATION', '❌ FATAL: Cannot proceed without user ID', isError: true);
      return null;
    }
    
    try {
      final headers = await _getHeaders();
      
      // =====================================================================
      // PHASE 2A: FETCH EXISTING CHAT (CRITICAL)
      // =====================================================================
      _logSection('PHASE 2A: FETCH EXISTING CHAT');
      _log('FETCH_DIRECT', '>>> GET /customer/conversation/user/$providerId');
      _logKeyValue('REQUEST_URL', '$_baseUrl/customer/conversation/user/$providerId');
      _logKeyValue('REQUEST_METHOD', 'GET');
      
      final fetchResponse = await http.get(
        Uri.parse('$_baseUrl/customer/conversation/user/$providerId'),
        headers: headers,
      );
      
      _log('FETCH_DIRECT', '<<< RESPONSE RECEIVED');
      _logKeyValue('STATUS_CODE', fetchResponse.statusCode);
      _logKeyValue('RESPONSE_BODY_LENGTH', fetchResponse.body.length);
      _logKeyValue('RESPONSE_BODY_PREVIEW', fetchResponse.body.length > 500 
          ? '${fetchResponse.body.substring(0, 500)}...' 
          : fetchResponse.body);
      
      // Parse the response
      int? existingConversationId;
      
      if (fetchResponse.statusCode == 200 || fetchResponse.statusCode == 201) {
        try {
          final json = jsonDecode(fetchResponse.body) as Map<String, dynamic>;
          _logKeyValue('JSON_KEYS', json.keys.toList());
          
          if (json.containsKey('data') && json['data'] is Map) {
            final data = json['data'] as Map<String, dynamic>;
            existingConversationId = data['id'] as int?;
            _log('FETCH_DIRECT', '✅ Found conversation in data.id: ${existingConversationId ?? "NULL"}');
            _logKeyValue('data.id', existingConversationId);
            _logKeyValue('data.content', data['id'] != null ? 'HAS_ID' : 'NO_ID');
          }
          
          if (existingConversationId == null) {
            existingConversationId = json['id'] as int?;
            _log('FETCH_DIRECT', '✅ Found conversation in root.id: ${existingConversationId ?? "NULL"}');
          }
          
          if (existingConversationId == null) {
            _log('FETCH_DIRECT', '⚠️ WARNING: No conversation ID in response', isWarning: true);
            _logKeyValue('data is', json['data']);
            _logKeyValue('id is', json['id']);
          }
        } catch (e, stack) {
          _log('PARSE', '❌ Failed to parse fetch response: $e', isError: true);
          _log('PARSE', 'Stack: $stack', isError: true);
        }
      } else {
        _log('FETCH_DIRECT', '⚠️ WARNING: Non-success status code: ${fetchResponse.statusCode}', isWarning: true);
      }
      
      // =====================================================================
      // PHASE 2B: RETURN EXISTING OR CREATE NEW
      // =====================================================================
      _logSection('PHASE 2B: DECISION');
      
      if (existingConversationId != null && existingConversationId > 0) {
        _log('DECISION', '✅ EXISTING CHAT FOUND');
        _logKeyValue('RETURNING_CONVERSATION_ID', existingConversationId);
        _log('DECISION', '<<< getOrCreateConversation() returning: $existingConversationId');
        return existingConversationId;
      }
      
      // =====================================================================
      // PHASE 2C: CREATE NEW CHAT (ONLY IF NOT FOUND)
      // =====================================================================
      _logSection('PHASE 2C: CREATE NEW CHAT');
      _log('CREATE', '⚠️ No existing conversation found, attempting to CREATE');
      _logKeyValue('CURRENT_USER_ID', myId);
      _logKeyValue('OTHER_USER_ID (providerId)', providerId);
      _logKeyValue('USER_PAIR', '($myId, $providerId)');
      
      final createResponse = await http.post(
        Uri.parse('$_baseUrl/customer/conversation/user/$providerId'),
        headers: headers,
        body: jsonEncode({}),
      );
      
      _log('CREATE', '<<< CREATE RESPONSE RECEIVED');
      _logKeyValue('CREATE_STATUS_CODE', createResponse.statusCode);
      _logKeyValue('CREATE_RESPONSE_BODY', createResponse.body);

      if (createResponse.statusCode == 200 || createResponse.statusCode == 201) {
        try {
          final json = jsonDecode(createResponse.body) as Map<String, dynamic>;
          
          int? newConversationId;
          
          if (json.containsKey('data') && json['data'] is Map) {
            newConversationId = json['data']['id'] as int?;
          }
          newConversationId ??= json['id'] as int?;
          newConversationId ??= json['conversation_id'] as int?;
          
          _log('CREATE', '✅ NEW CHAT CREATED');
          _logKeyValue('NEW_CONVERSATION_ID', newConversationId ?? 'NULL');
          _log('DECISION', '<<< getOrCreateConversation() returning: $newConversationId');
          return newConversationId;
        } catch (e, stack) {
          _log('PARSE', '❌ Failed to parse create response: $e', isError: true);
          _log('PARSE', 'Stack: $stack', isError: true);
        }
      } else {
        _log('CREATE', '❌ CREATE FAILED with status: ${createResponse.statusCode}', isError: true);
      }
      
      _log('CONVERSATION', '❌ FAILURE: Could not get or create conversation');
      return null;
    } catch (e, stack) {
      _log('NETWORK', '❌ EXCEPTION in getOrCreateConversation(): $e', isError: true);
      _log('NETWORK', 'Stack: $stack', isError: true);
      return null;
    }
  }

  @override
  Future<ChatConversationResponse?> getMessages({
    required int providerId,
    int? conversationId,
    int? afterTimestamp,
  }) async {
    _logSection('PHASE 3: FETCH MESSAGES');
    _log('MESSAGES', '>>> getMessages() STARTING');
    
    final myId = await getMyId();
    _logKeyValue('CURRENT_USER_ID', myId ?? 'NULL');
    _logKeyValue('PROVIDER_ID', providerId);
    _logKeyValue('CONVERSATION_ID (passed)', conversationId ?? 'NULL');
    _logKeyValue('AFTER_TIMESTAMP', afterTimestamp ?? 'NULL');
    
    if (myId == null) {
      _log('MESSAGES', '❌ FATAL: Cannot fetch messages without user ID', isError: true);
      return null;
    }

    try {
      final headers = await _getHeaders();
      String url = '$_baseUrl/customer/conversation/user/$providerId';
      
      if (afterTimestamp != null) {
        url += '?after=$afterTimestamp';
      }
      
      _logKeyValue('REQUEST_URL', url);
      _logKeyValue('REQUEST_METHOD', 'GET');
      
      final stopwatch = Stopwatch()..start();
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      stopwatch.stop();
      
      _log('MESSAGES', '<<< RESPONSE RECEIVED');
      _logKeyValue('STATUS_CODE', response.statusCode);
      _logKeyValue('RESPONSE_TIME_MS', stopwatch.elapsedMilliseconds);
      _logKeyValue('RESPONSE_BODY_LENGTH', response.body.length);

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          _logKeyValue('JSON_KEYS', json.keys.toList());
          
          // Parse response
          final result = ChatConversationResponse.fromJson(json, myId);
          
          _log('MESSAGES', '✅ PARSED SUCCESSFULLY');
          _logKeyValue('PARSED_CONVERSATION_ID', result.id ?? 'NULL');
          _logKeyValue('PARSED_MESSAGES_COUNT', result.messages?.length ?? 0);
          _logKeyValue('CUSTOMER_NAME', result.customer?.fullName ?? 'NULL');
          _logKeyValue('PROVIDER_NAME', result.provider?.fullName ?? 'NULL');
          
          if (result.messages != null && result.messages!.isNotEmpty) {
            _log('MESSAGES', '📋 MESSAGE LIST:');
            for (int i = 0; i < result.messages!.length; i++) {
              final msg = result.messages![i];
              _logKeyValue('  [$i] id=${msg.id}', 'content="${msg.content.substring(0, msg.content.length > 30 ? 30 : msg.content.length)}..." mine=${msg.mine}');
            }
          } else {
            _log('MESSAGES', '⚠️ WARNING: No messages in response', isWarning: true);
          }
          
          _log('MESSAGES', '<<< getMessages() returning ChatConversationResponse');
          return result;
        } catch (e, stack) {
          _log('PARSE', '❌ Failed to parse messages response: $e', isError: true);
          _log('PARSE', 'Stack: $stack', isError: true);
          return null;
        }
      } else {
        _log('MESSAGES', '❌ ERROR: Status code ${response.statusCode} not 200/201', isError: true);
        try {
          final errorBody = jsonDecode(response.body);
          _logKeyValue('ERROR_BODY', errorBody);
        } catch (_) {}
        return null;
      }
    } catch (e, stack) {
      _log('NETWORK', '❌ EXCEPTION in getMessages(): $e', isError: true);
      _log('NETWORK', 'Stack: $stack', isError: true);
      return null;
    }
  }

  @override
  Future<SendMessageResponse?> sendMessage({
    required int providerId,
    required String content,
    String? clientMessageId,
  }) async {
    _logSection('PHASE 4: SEND MESSAGE (MOST CRITICAL)');
    _log('SEND', '>>> sendMessage() STARTING');
    
    final myId = await getMyId();
    _logKeyValue('CURRENT_USER_ID', myId ?? 'NULL');
    _logKeyValue('PROVIDER_ID', providerId);
    _logKeyValue('CLIENT_MESSAGE_ID', clientMessageId ?? 'NULL (generated)');
    _logKeyValue('CONTENT_LENGTH', content.length);
    _logKeyValue('CONTENT_PREVIEW', content.length > 50 ? '${content.substring(0, 50)}...' : content);
    _logKeyValue('ROLE', 'client');
    
    if (myId == null) {
      _log('SEND', '❌ FATAL: Cannot send without user ID', isError: true);
      return SendMessageResponse(success: false, error: 'Not authenticated');
    }

    try {
      final headers = await _getHeaders();
      final url = '$_baseUrl/customer/conversation/send-message/$providerId';
      
      _logKeyValue('REQUEST_URL', url);
      _logKeyValue('REQUEST_METHOD', 'POST');
      final body = {
        'content': content,
        if (clientMessageId != null) 'client_message_id': clientMessageId,
      };
      _logKeyValue('REQUEST_BODY', '$body');

      final stopwatch = Stopwatch()..start();
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
      stopwatch.stop();
      
      _log('SEND', '<<< RESPONSE RECEIVED');
      _logKeyValue('STATUS_CODE', response.statusCode);
      _logKeyValue('RESPONSE_TIME_MS', stopwatch.elapsedMilliseconds);
      _logKeyValue('RESPONSE_BODY', response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final json = jsonDecode(response.body);
          _logKeyValue('JSON_TYPE', json.runtimeType.toString());
          _logKeyValue('JSON_KEYS', json is Map ? json.keys.toList() : 'N/A');
          
          // Check for conversation ID in response
          int? returnedConversationId;
          if (json is Map) {
            if (json.containsKey('conversation_id')) {
              returnedConversationId = json['conversation_id'] as int?;
            } else if (json.containsKey('data') && json['data'] is Map) {
              returnedConversationId = (json['data'] as Map)['conversation_id'] as int?;
              returnedConversationId ??= (json['data'] as Map)['id'] as int?;
            }
            
            _logKeyValue('RETURNED_CONVERSATION_ID', returnedConversationId ?? 'NULL');
            
            if (returnedConversationId != null) {
              _log('SEND', '⚠️ NOTE: Backend returned conversation_id: $returnedConversationId');
            }
          }
          
          _log('SEND', '✅ Message send considered SUCCESS (status 200/201)');
          _log('SEND', '<<< sendMessage() returning: success=true');
          
          return SendMessageResponse(success: true, message: null, error: null);
        } catch (e, stack) {
          _log('PARSE', '❌ Failed to parse send response: $e', isError: true);
          _log('PARSE', 'Stack: $stack', isError: true);
          _log('SEND', '✅ Returning success=true anyway (status was 200/201)');
          return SendMessageResponse(success: true, error: null);
        }
      } else {
        _log('SEND', '❌ ERROR: Status code ${response.statusCode}', isError: true);
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final error = json['error'] ?? json['message'];
          _logKeyValue('ERROR_MESSAGE', error);
          return SendMessageResponse(
            success: false,
            error: error ?? 'Unknown error',
          );
        } catch (_) {
          return SendMessageResponse(success: false, error: 'Unknown error');
        }
      }
    } catch (e, stack) {
      _log('NETWORK', '❌ EXCEPTION in sendMessage(): $e', isError: true);
      _log('NETWORK', 'Stack: $stack', isError: true);
      return SendMessageResponse(success: false, error: 'Network error');
    }
  }

  @override
  Future<bool> markAsRead(int conversationId) async {
    _logSection('PHASE 5: MARK AS READ');
    _log('MARK_READ', '>>> markAsRead($conversationId)');
    
    try {
      final headers = await _getHeaders();
      final url = '$_baseUrl/customer/conversation/$conversationId/mark-as-read';
      
      _logKeyValue('REQUEST_URL', url);

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
      );

      _logKeyValue('STATUS_CODE', response.statusCode);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        _log('MARK_READ', '✅ SUCCESS');
        return true;
      } else {
        _log('MARK_READ', '❌ FAILED');
        return false;
      }
    } catch (e) {
      _log('MARK_READ', '❌ EXCEPTION: $e', isError: true);
      return false;
    }
  }

  @override
  Future<List<ChatContact>?> getChatContacts() async {
    _logSection('PHASE 6: GET CHAT CONTACTS (INBOX)');
    _log('CONTACTS', '>>> getChatContacts() STARTING');
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final customerIdStr = prefs.getString('customer_id');
      final customerId = int.tryParse(customerIdStr ?? '0') ?? 0;
      
      _logKeyValue('CURRENT_CUSTOMER_ID', customerId);
      _logKeyValue('STORAGE_KEY', 'customer_id');

      final headers = await _getHeaders();
      final url = '$_baseUrl/customer/conversation';
      
      _logKeyValue('REQUEST_URL', url);

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      _logKeyValue('STATUS_CODE', response.statusCode);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as List?;
        
        _logKeyValue('RESPONSE_DATA_LENGTH', data?.length ?? 0);
        
        if (data == null) {
          _log('CONTACTS', '⚠️ WARNING: data is NULL', isWarning: true);
          return [];
        }
        
        _log('CONTACTS', '✅ SUCCESS: Returning ${data.length} contacts');
        
        for (int i = 0; i < data.length; i++) {
          final contact = data[i] as Map<String, dynamic>;
          final chatId = contact['id'];
          final customerName = contact['customer']?['full_name'] ?? 'N/A';
          final providerName = contact['provider']?['full_name'] ?? 'N/A';
          _logKeyValue('  [$i] chatId=$chatId', 'customer=$customerName, provider=$providerName');
        }
        
        return data
            .map((c) => ChatContact.fromJson(c as Map<String, dynamic>, customerId))
            .toList();
      } else {
        _log('CONTACTS', '❌ ERROR: Status code ${response.statusCode}', isError: true);
        return null;
      }
    } catch (e, stack) {
      _log('NETWORK', '❌ EXCEPTION in getChatContacts(): $e', isError: true);
      _log('NETWORK', 'Stack: $stack', isError: true);
      return null;
    }
  }
}

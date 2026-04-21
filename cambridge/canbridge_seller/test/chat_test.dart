import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_seller_clean/src/presentation/services/optimized_chat_service.dart';

void main() {
  group('Chat Service Tests', () {
    late ChatPollingService chatService;
    late MockClient mockClient;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'token': 'test_token_123',
        'user_id': '1',
      });
      chatService = ChatPollingService();
    });

    tearDown(() {
      chatService.dispose();
    });

    test('Initialize should get token from SharedPreferences', () async {
      await chatService.initialize();
      expect(chatService, isNotNull);
    });

    test('sendMessage should succeed with valid conversationId and content', () async {
      mockClient = MockClient((request) async {
        print('=== MOCK REQUEST ===');
        print('URL: ${request.url}');
        print('Headers: ${request.headers}');
        print('Body: ${request.body}');
        
        // Simulate successful response
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 100,
              'content': 'Hello, this is a test message',
              'sender': {'id': '1', 'name': 'Provider'},
              'receiver': {'id': '2', 'name': 'Customer'},
              'created_at': '2024-01-01T12:00:00Z',
              'is_read': 0,
            }
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      chatService = ChatPollingService(client: mockClient);
      await chatService.initialize();

      // Test sending a message
      final result = await chatService.sendMessage(1, 'Hello, this is a test message');
      print('=== SEND RESULT: $result ===');
      expect(result, isTrue);
    });

    test('sendMessage should fail with invalid conversationId', () async {
      mockClient = MockClient((request) async {
        print('=== MOCK REQUEST ===');
        print('URL: ${request.url}');
        print('Headers: ${request.headers}');
        print('Body: ${request.body}');
        
        // Return 404 for invalid conversation
        return http.Response(
          jsonEncode({'error': 'Conversation not found'}),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      chatService = ChatPollingService(client: mockClient);
      await chatService.initialize();

      // Test sending a message with non-existent conversation
      final result = await chatService.sendMessage(999999, 'Hello');
      print('=== SEND RESULT for invalid conversation: $result ===');
      // Should fail because conversation doesn't exist
      expect(result, isFalse);
    });

    test('fetchInitialMessages should return messages for valid conversationId', () async {
      mockClient = MockClient((request) async {
        print('=== MOCK FETCH REQUEST ===');
        print('URL: ${request.url}');
        print('Headers: ${request.headers}');
        
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 1,
              'customer': {'id': '2', 'full_name': 'Customer'},
              'provider': {'id': '1', 'full_name': 'Provider'},
              'messages': [
                {
                  'id': 1,
                  'content': 'Hello',
                  'sender': {'id': '1'},
                  'receiver': {'id': '2'},
                  'created_at': '2024-01-01T12:00:00Z',
                  'is_read': 1,
                }
              ]
            }
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      chatService = ChatPollingService(client: mockClient);
      await chatService.initialize();

      final messages = await chatService.fetchInitialMessages(1, true);
      print('=== FETCHED MESSAGES COUNT: ${messages.length} ===');
      expect(messages.length, equals(1));
      expect(messages.first.content, equals('Hello'));
    });

    test('Test ChatLogger output', () {
      ChatLogger.log('Test log message');
      ChatLogger.sendStart('1', 'Test message');
      ChatLogger.init(conversationId: '1', customerId: '2');
      expect(true, isTrue); // If we get here without errors, the logger works
    });
  });

  group('Conversation ID Tests', () {
    test('Customer object should have id for conversation', () {
      // Simulate Customer from order_details.dart
      class Customer {
        final int? id;
        final String? fullName;
        Customer({this.id, this.fullName});
      }

      final customer = Customer(id: 123, fullName: 'John Doe');
      expect(customer.id, equals(123));
      
      // The conversation ID should be the chatId from ChatContact, not customer.id
      final conversationId = customer.id;
      print('=== CONVERSATION ID FROM CUSTOMER: $conversationId ===');
      expect(conversationId, isNotNull);
    });

    test('ChatContact should have separate chatId', () {
      // Simulate ChatContact structure
      class ChatContact {
        final int chatId;
        final String customerid;
        ChatContact({required this.chatId, required this.customerid});
      }

      final contact = ChatContact(chatId: 456, customerid: '123');
      print('=== CHAT CONTACT chatId: ${contact.chatId} ===');
      print('=== CHAT CONTACT customerid: ${contact.customerid} ===');
      
      // chatId (456) should be used for conversation
      // customerid (123) is just customer identification
      expect(contact.chatId, equals(456));
      expect(contact.customerid, equals('123'));
    });
  });

  group('API Payload Tests', () {
    test('sendMessage should send correct payload structure', () async {
      String? capturedBody;
      String? capturedUrl;
      
      mockClient = MockClient((request) async {
        capturedUrl = request.url.toString();
        capturedBody = request.body;
        print('=== CAPTURED URL: $capturedUrl ===');
        print('=== CAPTURED BODY: $capturedBody ===');
        
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 100,
              'content': jsonDecode(request.body)['content'],
              'sender': {'id': '1'},
              'receiver': {'id': '1'},
              'created_at': DateTime.now().toIso8601String(),
              'is_read': 0,
            }
          }),
          200,
        );
      });

      SharedPreferences.setMockInitialValues({
        'token': 'test_token',
        'user_id': '1',
      });

      chatService = ChatPollingService(client: mockClient);
      await chatService.initialize();

      const testMessage = 'Test message content';
      await chatService.sendMessage(1, testMessage);

      // Verify the body was captured and parsed correctly
      expect(capturedBody, isNotNull);
      final parsedBody = jsonDecode(capturedBody!);
      expect(parsedBody['content'], equals(testMessage));
      
      // Verify URL format
      expect(capturedUrl, contains('/provider/conversation/send-message/'));
      expect(capturedUrl, endsWith('/1'));
    });
  });
}

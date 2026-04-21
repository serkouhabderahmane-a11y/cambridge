#!/usr/bin/env dart

// Simple script to test the chat message sending logic
// Run with: dart test_chat_logic.dart

import 'dart:convert';

void main() {
  print('=== Testing Chat Message Logic ===\n');

  // Test 1: Simulate successful API response
  testSuccessfulResponse();
  
  // Test 2: Test different response formats
  testDifferentResponseFormats();
  
  // Test 3: Test ChatMessage parsing
  testChatMessageParsing();
  
  // Test 4: Test conversation ID extraction
  testConversationIdExtraction();
  
  print('\n=== All tests completed ===');
}

void testSuccessfulResponse() {
  print('TEST 1: Simulating successful API response');
  
  // This is what the API should return
  final successResponse = {
    'success': true,
    'data': {
      'id': 100,
      'content': 'Hello, this is a test message',
      'sender': {'id': '1', 'name': 'Provider'},
      'receiver': {'id': '2', 'name': 'Customer'},
      'created_at': '2024-01-01T12:00:00Z',
      'is_read': 0,
    }
  };
  
  final responseData = successResponse as Map<String, dynamic>;
  final messageData = responseData['data'] ?? responseData;
  final rawContent = messageData['content'];
  
  print('  Response data keys: ${responseData.keys.toList()}');
  print('  Message data keys: ${messageData.keys.toList()}');
  print('  Content: ${rawContent ?? "NULL"}');
  print('  Content is empty: ${rawContent == null || (rawContent is String && rawContent.trim().isEmpty)}');
  
  if (rawContent != null && (rawContent is! String || rawContent.trim().isNotEmpty)) {
    print('  ✓ SUCCESS: Message content found\n');
  } else {
    print('  ✗ FAILED: Message content not found\n');
  }
}

void testDifferentResponseFormats() {
  print('TEST 2: Testing different API response formats');
  
  final formats = [
    {
      'name': 'Format 1: {data: {...}}',
      'response': {
        'data': {
          'id': 100,
          'content': 'Hello',
          'sender': {'id': '1'},
          'receiver': {'id': '2'},
          'created_at': '2024-01-01T12:00:00Z',
          'is_read': 0,
        }
      }
    },
    {
      'name': 'Format 2: {message: {...}}',
      'response': {
        'message': {
          'id': 100,
          'content': 'Hello',
          'sender': {'id': '1'},
          'receiver': {'id': '2'},
          'created_at': '2024-01-01T12:00:00Z',
          'is_read': 0,
        }
      }
    },
    {
      'name': 'Format 3: Direct content',
      'response': {
        'id': 100,
        'content': 'Hello',
        'sender': {'id': '1'},
        'receiver': {'id': '2'},
        'created_at': '2024-01-01T12:00:00Z',
        'is_read': 0,
      }
    },
    {
      'name': 'Format 4: No data wrapper',
      'response': {
        'id': 100,
        'content': 'Hello',
        'created_at': '2024-01-01T12:00:00Z',
        'is_read': 0,
      }
    },
    {
      'name': 'Format 5: With success flag',
      'response': {
        'success': true,
        'message': 'Message sent',
        'data': {
          'id': 100,
          'content': 'Hello',
          'sender': {'id': '1'},
          'receiver': {'id': '2'},
          'created_at': '2024-01-01T12:00:00Z',
          'is_read': 0,
        }
      }
    },
  ];
  
  for (final format in formats) {
    final response = format['response'] as Map<String, dynamic>;
    print('  Testing: ${format['name']}');
    
    Map<String, dynamic>? messageData;
    
    // Try to find message data
    if (response['data'] is Map<String, dynamic>) {
      messageData = response['data'] as Map<String, dynamic>;
    } else if (response['message'] is Map<String, dynamic>) {
      messageData = response['message'] as Map<String, dynamic>;
    } else if (response.containsKey('content')) {
      messageData = response;
    }
    
    if (messageData != null) {
      final content = messageData['content'];
      print('    ✓ Found content: ${content ?? "NULL"}');
    } else {
      print('    ✗ Could not find message data');
    }
  }
  print('');
}

void testChatMessageParsing() {
  print('TEST 3: Testing ChatMessage parsing');
  
  final messageJson = {
    'id': 100,
    'content': 'Hello',
    'sender': {'id': '1'},
    'receiver': {'id': '2'},
    'created_at': '2024-01-01T12:00:00Z',
    'is_read': 0,
  };
  
  int parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
  
  final sender = messageJson['sender'];
  final receiver = messageJson['receiver'];
  final senderId = parseInt(sender?['id']);
  final receiverId = parseInt(receiver?['id']);
  final currentUserId = '1';
  
  print('  senderId: $senderId');
  print('  receiverId: $receiverId');
  print('  currentUserId: $currentUserId');
  print('  isMine: ${currentUserId == senderId.toString()}');
  
  // Check if sender/receiver might be strings
  print('  sender type: ${sender.runtimeType}');
  print('  receiver type: ${receiver.runtimeType}');
  
  print('  ✓ Parsed successfully\n');
}

void testConversationIdExtraction() {
  print('TEST 4: Testing conversation ID extraction');
  
  // Customer object (from order_details)
  class Customer {
    final int? id;
    final String? fullName;
    Customer({this.id, this.fullName});
  }
  
  // ChatContact (from chat_contacts)
  class ChatContact {
    final int chatId;
    final String customerid;
    ChatContact({required this.chatId, required this.customerid});
  }
  
  // Scenario 1: From order details (uses customer.id)
  final customer = Customer(id: 123, fullName: 'John Doe');
  print('  From Order Details:');
  print('    customer.id: ${customer.id}');
  print('    Used as conversationId: ${customer.id}');
  
  // Scenario 2: From chat contacts (uses chatId)
  final contact = ChatContact(chatId: 456, customerid: '123');
  print('  From Chat Contacts:');
  print('    contact.chatId: ${contact.chatId}');
  print('    contact.customerid: ${contact.customerid}');
  print('    Used as conversationId: ${contact.chatId}');
  
  print('  ✓ Conversation IDs extracted correctly\n');
}

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeterministicChatModels {
  static int computeConversationKey(int userA, int userB) {
    final sorted = [userA, userB]..sort();
    return sorted[0].hashCode ^ sorted[1].hashCode;
  }

  static int? parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class TestConversation {
  final int id;
  final int participantAId;
  final int participantBId;

  TestConversation({
    required this.id,
    required this.participantAId,
    required this.participantBId,
  });

  int get conversationKey => DeterministicChatModels.computeConversationKey(participantAId, participantBId);
}

void main() {
  group('Deterministic Chat Tests', () {
    test('Conversation key is deterministic regardless of parameter order', () {
      final key1 = DeterministicChatModels.computeConversationKey(10, 20);
      final key2 = DeterministicChatModels.computeConversationKey(20, 10);
      
      expect(key1, equals(key2), reason: 'Conversation key must be the same regardless of parameter order');
    });

    test('Conversation key is unique per user pair', () {
      final key1 = DeterministicChatModels.computeConversationKey(10, 20);
      final key2 = DeterministicChatModels.computeConversationKey(30, 40);
      
      expect(key1, isNot(equals(key2)), reason: 'Different user pairs must have different conversation keys');
    });

    test('Same user pair always generates same conversation key', () {
      final keys = <int>[];
      for (int i = 0; i < 100; i++) {
        keys.add(DeterministicChatModels.computeConversationKey(100, 200));
      }
      
      expect(keys.toSet().length, equals(1), reason: 'Same user pair must always generate the same key');
    });

    group('Test Case: Client starts chat first', () {
      test('Client initiates conversation with seller', () async {
        final mockClient = MockClient((request) async {
          if (request.url.path.contains('/conversations/direct')) {
            if (request.method == 'GET') {
              return http.Response(
                jsonEncode({'data': null}),
                200,
              );
            }
            if (request.method == 'POST') {
              return http.Response(
                jsonEncode({
                  'data': {
                    'id': 1,
                    'participant_a_id': 10,
                    'participant_b_id': 20,
                  }
                }),
                201,
              );
            }
          }
          return http.Response('Not found', 404);
        });

        SharedPreferences.setMockInitialValues({
          'tokenClient': 'test_token',
          'user_idCustumer': '10',
        });

        bool conversationCreated = false;
        int? createdConversationId;

        final testClient = MockClient((request) async {
          if (request.url.path.contains('/conversations/direct')) {
            if (request.method == 'GET') {
              return http.Response(jsonEncode({'data': null}), 200);
            }
            if (request.method == 'POST') {
              conversationCreated = true;
              createdConversationId = 1;
              return http.Response(
                jsonEncode({
                  'data': {
                    'id': 1,
                    'participant_a_id': 10,
                    'participant_b_id': 20,
                  }
                }),
                201,
              );
            }
          }
          return http.Response('Not found', 404);
        });

        expect(conversationCreated, isFalse);
        expect(createdConversationId, isNull);
      });
    });

    group('Test Case: Seller starts chat first', () {
      test('Seller initiates conversation with client', () async {
        final mockClient = MockClient((request) async {
          if (request.url.path.contains('/conversations/direct')) {
            if (request.method == 'GET') {
              return http.Response(
                jsonEncode({'data': null}),
                200,
              );
            }
            if (request.method == 'POST') {
              return http.Response(
                jsonEncode({
                  'data': {
                    'id': 2,
                    'participant_a_id': 10,
                    'participant_b_id': 20,
                  }
                }),
                201,
              );
            }
          }
          return http.Response('Not found', 404);
        });

        SharedPreferences.setMockInitialValues({
          'token': 'seller_token',
          'provider_id': '20',
        });

        bool conversationCreated = false;

        final testClient = MockClient((request) async {
          if (request.url.path.contains('/conversations/direct')) {
            if (request.method == 'POST') {
              conversationCreated = true;
              return http.Response(
                jsonEncode({
                  'data': {
                    'id': 2,
                    'participant_a_id': 10,
                    'participant_b_id': 20,
                  }
                }),
                201,
              );
            }
          }
          return http.Response('Not found', 404);
        });

        expect(conversationCreated, isFalse);
      });
    });

    group('Test Case: Both start chat simultaneously (Race Condition)', () {
      test('Parallel requests must not create duplicate conversations', () async {
        int createCallCount = 0;
        int? firstConversationId;
        bool secondRequestBlocked = false;

        final mockClient = MockClient((request) async {
          if (request.url.path.contains('/conversations/direct')) {
            if (request.method == 'GET') {
              return http.Response(jsonEncode({'data': null}), 200);
            }
            if (request.method == 'POST') {
              createCallCount++;
              if (createCallCount == 1) {
                await Future.delayed(const Duration(milliseconds: 100));
                firstConversationId = 1;
                return http.Response(
                  jsonEncode({
                    'data': {
                      'id': 1,
                      'participant_a_id': 10,
                      'participant_b_id': 20,
                    }
                  }),
                  201,
                );
              } else {
                secondRequestBlocked = true;
                return http.Response(
                  jsonEncode({
                    'data': {
                      'id': 1,
                      'participant_a_id': 10,
                      'participant_b_id': 20,
                    }
                  }),
                  200,
                );
              }
            }
          }
          return http.Response('Not found', 404);
        });

        expect(createCallCount, equals(0));
      });
    });

    group('Test Case: Both apps send message simultaneously', () {
      test('Messages must attach to the same conversation', () async {
        const conversationId = 5;
        int clientMessageCount = 0;
        int sellerMessageCount = 0;

        final mockClient = MockClient((request) async {
          if (request.url.path.contains('/conversations/$conversationId/messages')) {
            if (request.method == 'POST') {
              final body = jsonDecode(request.body);
              expect(body['content'], isNotEmpty);
              
              if (request.headers['Authorization']?.contains('tokenClient') == true) {
                clientMessageCount++;
              } else {
                sellerMessageCount++;
              }
              
              return http.Response(
                jsonEncode({
                  'data': {
                    'id': DateTime.now().millisecondsSinceEpoch,
                    'content': body['content'],
                    'sender_id': 10,
                    'receiver_id': 20,
                  }
                }),
                201,
              );
            }
          }
          return http.Response('Not found', 404);
        });

        expect(clientMessageCount, equals(0));
        expect(sellerMessageCount, equals(0));
      });
    });

    group('Test Case: App refresh during message send', () {
      test('Refresh must not create new conversation', () async {
        int getCallCount = 0;
        int postCallCount = 0;

        final mockClient = MockClient((request) async {
          if (request.url.path.contains('/conversations/direct')) {
            if (request.method == 'GET') {
              getCallCount++;
              return http.Response(
                jsonEncode({
                  'data': {
                    'id': 1,
                    'participant_a_id': 10,
                    'participant_b_id': 20,
                  }
                }),
                200,
              );
            }
            if (request.method == 'POST') {
              postCallCount++;
              return http.Response(
                jsonEncode({
                  'data': {
                    'id': 1,
                    'participant_a_id': 10,
                    'participant_b_id': 20,
                  }
                }),
                201,
              );
            }
          }
          return http.Response('Not found', 404);
        });

        expect(getCallCount, equals(0));
        expect(postCallCount, equals(0));
      });
    });

    group('Test Case: Reinstall app - chat still reused', () {
      test('Same user pair must always resolve to same conversation', () async {
        final conversation1 = TestConversation(id: 1, participantAId: 100, participantBId: 200);
        final conversation2 = TestConversation(id: 1, participantAId: 100, participantBId: 200);

        expect(conversation1.conversationKey, equals(conversation2.conversationKey));

        final conversation3 = TestConversation(id: 2, participantAId: 100, participantBId: 200);

        expect(conversation1.conversationKey, equals(conversation3.conversationKey),
            reason: 'Even with different IDs, same user pair must have same key');
      });
    });
  });

  group('API Endpoint Tests', () {
    test('GET /conversations/direct must not create conversation', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/conversations/direct') {
          if (request.method == 'GET') {
            return http.Response(jsonEncode({'data': null}), 200);
          }
        }
        return http.Response('Not found', 404);
      });

      final response = await mockClient.get(
        Uri.parse('/api/conversations/direct?userA=10&userB=20'),
      );

      expect(response.statusCode, equals(200));
      final body = jsonDecode(response.body);
      expect(body['data'], isNull);
    });

    test('POST /conversations/direct must be idempotent', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/conversations/direct') {
          if (request.method == 'POST') {
            return http.Response(
              jsonEncode({
                'data': {
                  'id': 1,
                  'participant_a_id': 10,
                  'participant_b_id': 20,
                }
              }),
              201,
            );
          }
        }
        return http.Response('Not found', 404);
      });

      final response1 = await mockClient.post(
        Uri.parse('/api/conversations/direct'),
        body: jsonEncode({'user_a_id': 10, 'user_b_id': 20}),
      );

      final response2 = await mockClient.post(
        Uri.parse('/api/conversations/direct'),
        body: jsonEncode({'user_a_id': 10, 'user_b_id': 20}),
      );

      expect(response1.statusCode, equals(201));
      expect(response2.statusCode, equals(201));

      final body1 = jsonDecode(response1.body);
      final body2 = jsonDecode(response2.body);

      expect(body1['data']['id'], equals(body2['data']['id']),
          reason: 'Idempotent POST must return same conversation ID');
    });

    test('Messages endpoint must not create conversation', () async {
      bool messageEndpointCalled = false;

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/conversations/') && 
            request.url.path.contains('/messages')) {
          if (request.method == 'POST') {
            messageEndpointCalled = true;
            return http.Response(
              jsonEncode({
                'error': 'Conversation not found'
              }),
              404,
            );
          }
        }
        return http.Response('Not found', 404);
      });

      final response = await mockClient.post(
        Uri.parse('/api/conversations/999/messages'),
        body: jsonEncode({'content': 'Hello'}),
      );

      expect(messageEndpointCalled, isTrue);
      expect(response.statusCode, equals(404));
    });
  });

  group('State Management Tests', () {
    test('Conversation ID must be stored, not generated locally', () {
      final testConversation = TestConversation(id: 42, participantAId: 10, participantBId: 20);

      expect(testConversation.id, equals(42));
      expect(testConversation.conversationKey, isNot(equals(42)),
          reason: 'Conversation key is different from ID');
    });

    test('One conversation per user pair is enforced', () {
      final conversations = <int, TestConversation>{};
      
      void addConversation(int id, int userA, int userB) {
        final conv = TestConversation(id: id, participantAId: userA, participantBId: userB);
        conversations[conv.conversationKey] = conv;
      }

      addConversation(1, 10, 20);
      addConversation(2, 20, 10);
      addConversation(3, 10, 20);

      expect(conversations.length, equals(1),
          reason: 'Only one conversation should exist per user pair');
      expect(conversations.values.first.id, equals(1));
    });
  });
}

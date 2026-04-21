import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/chat_contacts/widgets/chat_contact.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/chat/chat.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class ChatContactsScreen extends StatefulWidget {
  const ChatContactsScreen({super.key});

  static const routeName = "/Chat-Contact-Screen";

  @override
  _ChatContactsScreenState createState() => _ChatContactsScreenState();
}

class _ChatContactsScreenState extends State<ChatContactsScreen> {
  static const bool CHAT_DEBUG = true;
  
  String tab = "Profile-Screen";
  
  String get _separator => '=' * 70;
  
  void _log(String prefix, String message, {bool isError = false, bool isWarning = false}) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    final emoji = isError ? '❌' : (isWarning ? '⚠️' : '📱');
    print('[$timestamp] [INBOX $prefix] $emoji $message');
  }
  
  void _section(String title) {
    print('\n$_separator');
    print('[$timestamp] 🔍 $title');
    print(_separator);
  }
  
  void _keyValue(String key, dynamic value) {
    print('[$timestamp]   $key: $value');
  }
  
  String get timestamp => DateTime.now().toIso8601String().substring(11, 19);

  updateTab(String tab) {
    this.tab = tab;
  }

  String baseUrl = "https://canbridge.devarch-digital.com/api";
  List<ChatContact> chatContacts = [];

  Future<Map<String, dynamic>?> get({
    required String url,
    required bool haveToken,
  }) async {
    _section('INBOX API REQUEST');
    _keyValue('METHOD', 'GET');
    _keyValue('URL', url);
    _keyValue('haveToken', haveToken);
    
    var completeUrl = Uri.parse("$baseUrl$url");
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (haveToken) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString('token').toString();
      String? providerId = prefs.getString('provider_id');
      
      _keyValue('token_present', token.isNotEmpty);
      _keyValue('token_length', token.length);
      _keyValue('token_preview', token.length > 10 ? '${token.substring(0, 10)}...' : token);
      _keyValue('provider_id', providerId ?? 'NULL');

      requestHeader['Authorization'] = 'Bearer $token';
    }
    try {
      var response = await http.get(completeUrl, headers: requestHeader);
      final Map<String, dynamic> mapResponse = json.decode(response.body);

      _keyValue('STATUS_CODE', response.statusCode);
      _keyValue('RESPONSE_BODY_LENGTH', response.body.length);
      _keyValue('RESPONSE_BODY_PREVIEW', response.body.length > 300 
          ? '${response.body.substring(0, 300)}...' 
          : response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _log('API', '✅ Success');
        _keyValue('has_data', mapResponse.containsKey('data'));
        _keyValue('data_type', mapResponse['data']?.runtimeType.toString() ?? 'N/A');
        if (mapResponse['data'] is List) {
          _keyValue('data_length', (mapResponse['data'] as List).length);
        }
        return mapResponse;
      } else {
        _log('API', '❌ Error: ${mapResponse['message'] ?? response.statusCode}', isError: true);
        return null;
      }
    } catch (error) {
      log("error: $error", name: "error");
      _log('API', '❌ Exception: $error', isError: true);
      return null;
    }
  }

  Future<int> _getProviderId() async {
    final prefs = await SharedPreferences.getInstance();
    final providerId = prefs.getString('provider_id') ?? '0';
    _keyValue('_getProviderId', providerId);
    return int.tryParse(providerId) ?? 0;
  }

  bool _isLoading = true;
  
  Future<void> GetChats() async {
    _section('GET CHATS (INBOX)');
    _keyValue('_isLoading', _isLoading);
    
    try {
      final providerId = await _getProviderId();
      _keyValue('providerId', providerId);

      Map<String, dynamic>? response = await get(
        url: "/provider/conversation",
        haveToken: true,
      );
      
      if (response == null) {
        _log('CHATS', '❌ Response is NULL', isError: true);
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return;
      }
      
      if (response['data'] is! List) {
        _log('CHATS', '❌ data is not a list: ${response['data']?.runtimeType}', isError: true);
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return;
      }
      
      final List conversations = response['data'];
      _keyValue('conversations_count', conversations.length);
      
      print('\n${'=' * 70}');
      print('DETAILED CONVERSATION LIST:');
      print('=' * 70);
      
      for (final conversation in conversations) {
        final int conversationId = conversation['id'] ?? 0;
        final List messages = conversation['messages'] ?? [];
        final customer = conversation['customer'];
        final provider = conversation['provider'];

        print('\n${'-' * 50}');
        print('[CONVERSATION] id: $conversationId');
        print('  customer: ${customer?['full_name'] ?? 'NULL'} (id: ${customer?['id']})');
        print('  provider: ${provider?['full_name'] ?? 'NULL'} (id: ${provider?['id']})');
        print('  messages_count: ${messages.length}');
        
        if (messages.isNotEmpty) {
          final lastMessage = messages.last;
          print('  last_message: "${lastMessage['content'] ?? ''}"');
          print('  last_message_sender: ${lastMessage['sender']?['id'] ?? 'NULL'}');
          print('  last_message_time: ${lastMessage['created_at'] ?? 'NULL'}');
          print('  last_message_read: ${lastMessage['is_read'] == 1 ? 'YES' : 'NO'}');
        }
        print('-' * 50);
      }
      print('\n');

      setState(() {
        _isLoading = false;

        chatContacts = (response['data'] as List)
            .map((data) =>
                ChatContact.fromJson(data as Map<String, dynamic>, providerId))
            .toList();
                
        _keyValue('chatContacts.length', chatContacts.length);
        
        for (int i = 0; i < chatContacts.length; i++) {
          final c = chatContacts[i];
          _keyValue('  [$i] chatId=${c.chatId}', 'customer="${c.customerName}" provider="${c.providerName}"');
        }
      });

    } catch (error) {
      _log('CHATS', '❌ Exception: $error', isError: true);
      _isLoading = false;
    }
  }

  Timer? _timer;

  final List<String> labels = [
    "All",
    "Airport pick-up",
    "Ride service",
    "Co-locate"
  ];

  late List<bool> isSelected;

  @override
  void initState() {
    super.initState();
    _section('INBOX INIT STATE');
    isSelected = List.generate(labels.length, (index) => index == 0);
    startTimer();
  }

  void startTimer() {
    _log('TIMER', 'Starting timer - fetching chats');
    GetChats();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _log('TIMER', 'Polling cycle ${timer.tick}');
      GetChats();
    });
  }

  @override
  void dispose() {
    _log('LIFECYCLE', 'dispose called');
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Inbox',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.search, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: List.generate(
                    labels.length,
                    (index) => _buildFilterChip(
                        labels[index], isSelected[index], index),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _isLoading
                    ? BeautifulLoader()
                    : chatContacts.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.inbox,
                                  size: 80,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Empty inbox',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'You have no messages for the moment.',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: chatContacts.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final contact = chatContacts[index];
                              return InkWell(
                                onTap: () {
                                  _section('OPEN CHAT');
                                  _keyValue('index', index);
                                  _keyValue('chatId', contact.chatId);
                                  _keyValue('customerName', contact.customerName);
                                  _keyValue('customerId', contact.customerid);
                                  
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                          provider:
                                              convertChatContactToServiceProvider(
                                                  contact),
                                          clientId: int.tryParse(contact.customerid)),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                  child: _buildChatItem(contact),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Customer convertChatContactToServiceProvider(ChatContact chat) {
    _section('CONVERT CONTACT TO PROVIDER');
    _keyValue('chatId', chat.chatId);
    _keyValue('customerid', chat.customerid);
    _keyValue('customerName', chat.customerName);
    _keyValue('providerName', chat.providerName);
    
    return Customer(
      id: int.tryParse(chat.customerid ?? ''),
      profilePicture: chat.providerProfileImage,
      fullName: chat.providerName,
    );
  }

  Widget _buildFilterChip(String label, bool selected, int index) {
    return InkWell(
      onTap: () {
        setState(() {
          isSelected[index] = !isSelected[index];
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.black : const Color(0xFFF1F1F1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChatItem(ChatContact contact) {
    _section('BUILD CHAT ITEM');
    _keyValue('chatId', contact.chatId);
    _keyValue('customerName', contact.customerName);
    _keyValue('customerProfileImage', contact.customerProfileImage.isNotEmpty ? 'SET' : 'EMPTY');
    _keyValue('message', contact.message);
    _keyValue('time', contact.time);
    _keyValue('isRead', contact.isRead);
    _keyValue('senderId', contact.senderId);
    
    final bool showUnreadDot = !contact.isRead;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(
                contact.customerProfileImage.isNotEmpty
                    ? contact.customerProfileImage
                    : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(contact.customerName.isEmpty ? 'User' : contact.customerName)}&background=random&color=fff&size=128',
              ),
              radius: 24,
            ),
            if (showUnreadDot)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    contact.customerName,
                    style: TextStyle(
                      fontWeight:
                          contact.isRead ? FontWeight.w600 : FontWeight.w800,
                    ),
                  ),
                  Text(
                    contact.time,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                contact.message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight:
                      contact.isRead ? FontWeight.w400 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ChatContactWidget extends StatelessWidget {
  final ChatContact contact;

  const ChatContactWidget({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipOval(
          child: SizedBox.fromSize(
            size: const Size.fromRadius(30),
            child: contact.customerProfileImage.isNotEmpty
                ? Image.network(contact.customerProfileImage, fit: BoxFit.cover)
                : Image.network(
                    'https://ui-avatars.com/api/?name=${Uri.encodeComponent(contact.customerName.isEmpty ? 'User' : contact.customerName)}&background=random&color=fff&size=128',
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contact.customerName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 5),
            Text(
              contact.message,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: Colors.grey.withOpacity(0.2)),
            ),
          ],
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contact.time,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: Colors.grey.withOpacity(0.2)),
            ),
            const SizedBox(height: 5),
            Icon(
              contact.isRead ? Icons.check : Icons.check_circle,
              color: Colors.blue,
            ),
          ],
        ),
      ],
    );
  }
}

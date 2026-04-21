import 'dart:async';
import 'package:get/get.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo.dart';
import 'package:canbridge_clean/src/data/models/chat_model.dart';

class ChatContactsController extends GetxController {
  static const bool CHAT_DEBUG = true;
  final ChatRepo _chatRepo;

  ChatContactsController({required ChatRepo chatRepo}) : _chatRepo = chatRepo;

  final RxList<ChatContact> contacts = <ChatContact>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  Timer? _pollingTimer;
  int _consecutiveEmptyPolls = 0;

  static const Duration _normalPollingInterval = Duration(seconds: 5);
  static const Duration _idlePollingInterval = Duration(seconds: 15);

  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);

  void _log(String prefix, String message, {bool isError = false, bool isWarning = false}) {
    final emoji = isError ? '❌' : (isWarning ? '⚠️' : '📱');
    print('[$_timestamp] [INBOX CTRL $prefix] $emoji $message');
  }

  void _logSection(String title) {
    print('\n${'=' * 70}');
    print('[$_timestamp] [INBOX CTRL] 🔍 $title');
    print('=' * 70);
  }

  void _logKeyValue(String key, dynamic value) {
    print('[$_timestamp] [INBOX CTRL]   $key: $value');
  }

  @override
  void onClose() {
    _log('LIFECYCLE', 'onClose called');
    _stopPolling();
    super.onClose();
  }

  void setScreenVisible(bool visible) {
    _logSection('INBOX LIFECYCLE');
    _logKeyValue('screenVisible', visible);
    
    if (visible) {
      _log('LIFECYCLE', '>>> Fetching contacts');
      fetchContacts();
      _startPolling();
    } else {
      _stopPolling();
    }
  }

  void _startPolling() {
    _logSection('INBOX POLLING START');
    _stopPolling();
    _pollingTimer = Timer.periodic(_normalPollingInterval, (_) => _pollContacts());
    _logKeyValue('pollingInterval', '${_normalPollingInterval.inSeconds}s');
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _pollContacts() async {
    _logSection('INBOX POLLING CYCLE');
    
    try {
      _log('POLL', '>>> Calling _chatRepo.getChatContacts()');
      final newContacts = await _chatRepo.getChatContacts();

      _logKeyValue('newContacts', newContacts == null ? 'NULL' : 'List of ${newContacts.length}');
      
      if (newContacts == null) {
        _log('POLL', '⚠️ WARNING: getChatContacts returned NULL', isWarning: true);
        _consecutiveEmptyPolls++;
        _adjustPollingForIdle();
        return;
      }

      _logKeyValue('contacts.length', newContacts.length);
      
      if (newContacts.isEmpty) {
        _log('POLL', '⚠️ WARNING: Empty contacts list', isWarning: true);
        _consecutiveEmptyPolls++;
        _adjustPollingForIdle();
        return;
      }

      _consecutiveEmptyPolls = 0;
      
      if (_hasContactsChanged(newContacts)) {
        _log('POLL', 'Contacts changed, updating state');
        _logKeyValue('oldContacts.length', contacts.length);
        _logKeyValue('newContacts.length', newContacts.length);
        
        // Log contact details
        for (int i = 0; i < newContacts.length; i++) {
          final c = newContacts[i];
          _logKeyValue('  [$i] chatId=${c.chatId}', 'customer="${c.customerName}" lastMsg="${c.lastMessage.substring(0, c.lastMessage.length > 20 ? 20 : c.lastMessage.length)}..."');
        }
        
        contacts.value = newContacts;
      } else {
        _log('POLL', 'Contacts unchanged');
      }
    } catch (e) {
      _log('POLL', '❌ Exception: $e', isError: true);
      _consecutiveEmptyPolls++;
      _adjustPollingForIdle();
    }
  }

  bool _hasContactsChanged(List<ChatContact> newContacts) {
    if (contacts.length != newContacts.length) {
      _log('DIFF', 'Length changed: ${contacts.length} -> ${newContacts.length}');
      return true;
    }
    
    for (int i = 0; i < contacts.length; i++) {
      final existing = contacts[i];
      final incoming = newContacts[i];
      
      if (existing.chatId != incoming.chatId) {
        _log('DIFF', 'chatId changed: ${existing.chatId} -> ${incoming.chatId}');
        return true;
      }
      if (existing.lastMessage != incoming.lastMessage) {
        _log('DIFF', 'lastMessage changed');
        return true;
      }
      if (existing.isRead != incoming.isRead) {
        _log('DIFF', 'isRead changed: ${existing.isRead} -> ${incoming.isRead}');
        return true;
      }
    }
    
    return false;
  }

  void _adjustPollingForIdle() {
    if (_consecutiveEmptyPolls >= 5 && _pollingTimer?.isActive == true) {
      _log('POLLING', 'Switching to idle mode (${_consecutiveEmptyPolls} empty polls)');
      _pollingTimer?.cancel();
      _pollingTimer = Timer.periodic(_idlePollingInterval, (_) => _pollContacts());
    }
  }

  Future<void> fetchContacts() async {
    _logSection('FETCH CONTACTS (MANUAL)');
    _logKeyValue('isLoading', isLoading.value);
    
    if (isLoading.value) {
      _log('FETCH', 'Already loading, skipping');
      return;
    }

    isLoading.value = true;
    error.value = '';

    try {
      _log('FETCH', '>>> Calling _chatRepo.getChatContacts()');
      final result = await _chatRepo.getChatContacts();

      _logKeyValue('result', result == null ? 'NULL' : 'List of ${result.length}');
      
      if (result != null && result.isNotEmpty) {
        contacts.value = result;
        _log('FETCH', '✅ Loaded ${result.length} contacts');
        
        for (int i = 0; i < result.length; i++) {
          final c = result[i];
          _logKeyValue('  [$i] chatId=${c.chatId}', 'providerId=${c.providerId} customer="${c.customerName}"');
        }
      } else {
        _log('FETCH', '⚠️ No contacts returned');
        error.value = '';
      }
    } catch (e) {
      _log('FETCH', '❌ Exception: $e', isError: true);
      error.value = 'Failed to load chats';
    } finally {
      isLoading.value = false;
      _logKeyValue('isLoading', isLoading.value);
    }
  }

  void refreshContacts() {
    _logSection('REFRESH CONTACTS');
    _consecutiveEmptyPolls = 0;
    if (_pollingTimer?.isActive != true) {
      _startPolling();
    }
    fetchContacts();
  }

  int get unreadCount => contacts.where((c) => !c.isRead).length;

  void debugPrintState() {
    _logSection('INBOX DEBUG STATE');
    _logKeyValue('contacts.length', contacts.length);
    _logKeyValue('isLoading', isLoading.value);
    _logKeyValue('error', error.value);
    _logKeyValue('unreadCount', unreadCount);
    _logKeyValue('isPolling', _pollingTimer?.isActive ?? false);
    
    for (int i = 0; i < contacts.length; i++) {
      final c = contacts[i];
      print('[$_timestamp] [INBOX DEBUG]   [$i]');
      print('[$_timestamp] [INBOX DEBUG]     chatId: ${c.chatId}');
      print('[$_timestamp] [INBOX DEBUG]     providerId: ${c.providerId}');
      print('[$_timestamp] [INBOX DEBUG]     customerName: ${c.customerName}');
      print('[$_timestamp] [INBOX DEBUG]     lastMessage: ${c.lastMessage}');
      print('[$_timestamp] [INBOX DEBUG]     lastMessageTime: ${c.lastMessageTime}');
      print('[$_timestamp] [INBOX DEBUG]     isRead: ${c.isRead}');
      print('[$_timestamp] [INBOX DEBUG]     senderId: ${c.senderId}');
    }
  }
}

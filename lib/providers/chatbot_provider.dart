import 'package:flutter/foundation.dart';
import '../core/constants/role_constants.dart';
import '../models/chat_message_model.dart';
import '../models/user_model.dart';
import '../services/chatbot_service.dart';
import 'product_provider.dart';
import 'report_provider.dart';
import 'restock_provider.dart';

class ChatbotProvider extends ChangeNotifier {
  final ChatbotService _chatbotService;
  final ProductProvider _productProvider;
  final RestockProvider _restockProvider;
  final ReportProvider _reportProvider;

  final List<ChatMessageModel> _messages = [];
  String? _userId;
  UserRole? _role;
  String _userName = '';
  bool _isTyping = false;

  ChatbotProvider({
    required ChatbotService chatbotService,
    required ProductProvider productProvider,
    required RestockProvider restockProvider,
    required ReportProvider reportProvider,
  })  : _chatbotService = chatbotService,
        _productProvider = productProvider,
        _restockProvider = restockProvider,
        _reportProvider = reportProvider;

  List<ChatMessageModel> get messages => List<ChatMessageModel>.unmodifiable(_messages);
  bool get isTyping => _isTyping;

  List<String> get quickPrompts {
    final role = _role;
    return role == null ? const <String>[] : _chatbotService.quickPrompts(role);
  }

  void startSession(UserModel user) {
    if (_userId == user.id) return;
    _userId = user.id;
    _role = user.role;
    _userName = user.name;
    _isTyping = false;
    _messages
      ..clear()
      ..add(
        ChatMessageModel(
          text: _chatbotService.greeting(user.role, user.name),
          fromBot: true,
        ),
      );
    notifyListeners();
  }

  void reset() {
    _messages.clear();
    _userId = null;
    _role = null;
    _userName = '';
    _isTyping = false;
    notifyListeners();
  }

    Future<void> _prepareData() async {
    final tasks = <Future<void>>[];
    if (_productProvider.products.isEmpty) {
      tasks.add(_productProvider.loadProducts());
    }
    if (_role != UserRole.kasir && _restockProvider.requests.isEmpty) {
      tasks.add(_restockProvider.load());
    }
    if (_role == UserRole.manager) {
      tasks.add(_reportProvider.load());
    }
    await Future.wait(tasks);
  }

  ChatDataSnapshot _snapshot() => ChatDataSnapshot(
        products: _productProvider.products,
        restockRequests: _restockProvider.requests,
        reports: _reportProvider.reports,
        topProducts: _reportProvider.topProducts,
        weeklyRevenue: _reportProvider.weeklyRevenue,
        averageDailyRevenue: _reportProvider.averageDailyRevenue,
        pendingValidationCount: _reportProvider.pendingValidationCount,
      );

  Future<void> send(String text) async {
    final value = text.trim();
    final role = _role;
    final sessionId = _userId;
    if (value.isEmpty || role == null || _isTyping) return;

    _messages.add(ChatMessageModel(text: value, fromBot: false));
    _isTyping = true;
    notifyListeners();

    String answer;
    try {
      await _prepareData();
      answer = await _chatbotService.reply(
        message: value,
        role: role,
        userName: _userName,
        data: _snapshot(),
      );
    } catch (_) {
      answer = 'Maaf, terjadi kendala saat memproses pertanyaan Anda. Silakan coba lagi.';
    }

    if (_userId != sessionId) return;
    _messages.add(ChatMessageModel(text: answer, fromBot: true));
    _isTyping = false;
    notifyListeners();
  }
}
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AgentMobileApp());
}

class AgentMobileApp extends StatelessWidget {
  const AgentMobileApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'وكيل أبو ماجد الذكي',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF09090B),
        scaffoldBackgroundColor: const Color(0xFF09090B),
        cardColor: const Color(0xFF18181B),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6), // أزرق جيميناي الهادئ والذكي
          secondary: Color(0xFF10B981), // أخضر ChatGPT العصري
          background: const Color(0xFF09090B), // خلفية داكنة نظيفة جداً كالمواقع الرسمية
          surface: Color(0xFF18181B),
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
          bodyMedium: GoogleFonts.cairo(color: Colors.grey[200], fontSize: 13),
          titleLarge: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      home: const ConfigurationScreen(),
    );
  }
}

// =====================================================================
// شاشة إعدادات الاتصال والربط (Ultra-Clean)
// =====================================================================
class ConfigurationScreen extends StatefulWidget {
  const ConfigurationScreen({Key? key}) : super(key: key);

  @override
  State<ConfigurationScreen> createState() => _ConfigurationScreenState();
}

class _ConfigurationScreenState extends State<ConfigurationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbUrlController = TextEditingController();
  final _uidController = TextEditingController();
  final _geminiKeyController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedSettings();
  }

  Future<void> _loadSavedSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _dbUrlController.text = prefs.getString('db_url') ?? 'https://abu-majed-default-rtdb.firebaseio.com/';
      _uidController.text = prefs.getString('uid') ?? 'abu_majed';
      _geminiKeyController.text = prefs.getString('gemini_key') ?? '';
    });
  }

  Future<void> _saveAndConnect() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('db_url', _dbUrlController.text.trim());
      await prefs.setString('uid', _uidController.text.trim());
      await prefs.setString('gemini_key', _geminiKeyController.text.trim());

      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(
            options: FirebaseOptions(
              apiKey: "AIzaSyDummyKeyForInitialization",
              appId: "1:dummy:android:id",
              messagingSenderId: "dummy",
              projectId: "abu-majed-project",
              databaseURL: _dbUrlController.text.trim(),
            ),
          );
        }
      } catch (e) {
        debugPrint("Firebase already initialized or error: $e");
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MainControlScreen(
              databaseUrl: _dbUrlController.text.trim(),
              uid: _uidController.text.trim(),
              geminiKey: _geminiKeyController.text.trim(),
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل الاتصال: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // شعار مينيمالي عصري جداً ونظيف
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF27272A),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.blur_on_rounded, size: 48, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Text(
                      'الوكيل الذكي',
                      style: GoogleFonts.cairo(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      'نظام تحكم مبسط ونظيف على غرار واجهات الذكاء الرائدة',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 36),
                  
                  Text(
                    'رابط قاعدة بيانات Firebase (RTDB)',
                    style: GoogleFonts.cairo(color: Colors.grey[300], fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _dbUrlController,
                    style: GoogleFonts.inter(fontSize: 14),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF18181B),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF27272A)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF27272A)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF3F3F46)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال الرابط' : null,
                  ),
                  const SizedBox(height: 18),
                  
                  Text(
                    'معرف المستخدم (UID)',
                    style: GoogleFonts.cairo(color: Colors.grey[300], fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _uidController,
                    style: GoogleFonts.inter(fontSize: 14),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF18181B),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF27272A)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF27272A)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF3F3F46)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    validator: (v) => v!.isEmpty ? 'يرجى إدخال معرف المستخدم' : null,
                  ),
                  const SizedBox(height: 18),
                  
                  Text(
                    'مفتاح Gemini API Key',
                    style: GoogleFonts.cairo(color: Colors.grey[300], fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _geminiKeyController,
                    obscureText: true,
                    style: GoogleFonts.inter(fontSize: 14),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF18181B),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF27272A)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF27272A)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF3F3F46)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 36),
                  
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveAndConnect,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                          )
                        : Text(
                            'بدء التشغيل',
                            style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// الشاشة الرئيسية للتحكم والأتمتة (Minimalist & Clean)
// =====================================================================
class MainControlScreen extends StatefulWidget {
  final String databaseUrl;
  final String uid;
  final String geminiKey;

  const MainControlScreen({
    Key? key,
    required this.databaseUrl,
    required this.uid,
    required this.geminiKey,
  }) : super(key: key);

  @override
  State<MainControlScreen> createState() => _MainControlScreenState();
}

class _MainControlScreenState extends State<MainControlScreen> {
  int _currentTabIndex = 0;
  late FirebaseDatabase _database;
  late DatabaseReference _commandsRef;
  late DatabaseReference _responsesRef;
  late DatabaseReference _approvalsRef;
  GenerativeModel? _geminiModel;

  final List<Map<String, dynamic>> _chatMessages = [];
  final List<Map<String, dynamic>> _commandHistory = [];
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  bool _isAILoading = false;

  @override
  void initState() {
    super.initState();
    _database = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: widget.databaseUrl,
    );
    _commandsRef = _database.ref('users/${widget.uid}/commands');
    _responsesRef = _database.ref('users/${widget.uid}/responses');
    _approvalsRef = _database.ref('users/${widget.uid}/approvals');

    if (widget.geminiKey.isNotEmpty) {
      _geminiModel = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: widget.geminiKey,
      );
    }

    _setupFirebaseListeners();
    _addSystemWelcomeMessage();
  }

  void _addSystemWelcomeMessage() {
    setState(() {
      _chatMessages.add({
        'isUser': false,
        'text': 'أهلاً بك يا أبو ماجد. كيف يمكنني مساعدتك اليوم؟ يمكنك كتابة طلبك بالعامية كأنك تتحدث مع زميل عمل وسيقوم الوكيل بتنفيذه على جهازك.',
        'time': _getFormattedTime(),
      });
    });
  }

  void _setupFirebaseListeners() {
    _approvalsRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value;
      if (data == null || !mounted) return;

      if (data is Map) {
        data.forEach((cmdId, approvalData) {
          if (approvalData is Map && approvalData['status'] == 'WAITING') {
            _showApprovalBottomSheet(cmdId.toString(), approvalData['message'].toString());
          }
        });
      }
    });

    _commandsRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value;
      if (data == null || !mounted) return;

      final List<Map<String, dynamic>> tempHistory = [];
      if (data is Map) {
        data.forEach((key, val) {
          if (val is Map) {
            tempHistory.add({
              'id': key,
              'type': val['type'] ?? 'unknown',
              'status': val['status'] ?? 'pending',
              'timestamp': val['timestamp'] ?? 0,
              'params': val['params'] ?? {},
            });
          }
        });
      }
      tempHistory.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));
      setState(() {
        _commandHistory.clear();
        _commandHistory.addAll(tempHistory);
      });
    });
  }

  void _pushCommand({required String type, Map<String, dynamic>? params, bool requiresApproval = false, String? approvalMessage}) {
    final newCmdRef = _commandsRef.push();
    final cmdId = newCmdRef.key;

    final cmdData = {
      'type': type,
      'status': 'pending',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'params': params ?? {},
      'requires_approval': requiresApproval,
      if (approvalMessage != null) 'approval_message': approvalMessage,
    };

    newCmdRef.set(cmdData);

    setState(() {
      _chatMessages.add({
        'isUser': false,
        'text': 'جاري التواصل مع الوكيل المحلي لإرسال أمر [${_translateCmdType(type)}]...',
        'time': _getFormattedTime(),
      });
    });

    if (cmdId != null) {
      _responsesRef.child(cmdId).onValue.listen((DatabaseEvent event) {
        final respVal = event.snapshot.value;
        if (respVal == null || !mounted) return;

        if (respVal is Map) {
          final result = respVal['result'];
          _handleAgentResponse(type, result);
        }
      });
    }
  }

  void _handleAgentResponse(String type, dynamic result) {
    if (result == null) return;
    String replyText = "اكتمل تنفيذ العملية بنجاح.";
    String? screenshotBase64;

    if (result is Map) {
      if (result['status'] == 'error' || result['status'] == 'failed') {
        replyText = "فشل تشغيل الأمر: ${result['message'] ?? result['stderr'] ?? 'خطأ غير معروف'}";
      } else {
        if (type == 'screenshot' && result['image_data'] != null) {
          screenshotBase64 = result['image_data'];
          replyText = "تم التقاط صورة الشاشة بنجاح من الكمبيوتر! (مرفقة بالأسفل)";
        } else if (type == 'system_check') {
          replyText = "نتائج فحص النظام:\n• المعالج: ${result['cpu'] ?? 'غير معروف'}\n• الوقت الحالي للجهاز: ${result['time']}\n• عينة المنافذ المفتوحة:\n${result['ports_listening_sample'] ?? 'لا يوجد'}";
        } else if (type == 'terminal') {
          replyText = "تم تنفيذ أمر التيرمينال بنجاح. المخرجات:\n${result['stdout'] ?? 'لا توجد مخرجات'}";
        } else if (type == 'web_automate') {
          replyText = "اكتملت أتمتة متصفح الويب بنجاح.";
          if (result['screenshot'] != null) {
            screenshotBase64 = result['screenshot'];
          }
        } else if (type == 'execute_python') {
          replyText = "تم تشغيل الكود الديناميكي بنجاح. المخرجات:\n${result['stdout'] ?? 'لا توجد مخرجات'}";
        }
      }
    }

    setState(() {
      _chatMessages.add({
        'isUser': false,
        'text': replyText,
        'time': _getFormattedTime(),
        'image': screenshotBase64,
      });
    });
    _scrollToBottom();
  }

  Future<void> _handleUserChat(String userText) async {
    if (userText.trim().isEmpty) return;

    setState(() {
      _chatMessages.add({
        'isUser': true,
        'text': userText,
        'time': _getFormattedTime(),
      });
      _isAILoading = true;
    });
    _chatController.clear();
    _scrollToBottom();

    if (_geminiModel == null) {
      await Future.delayed(const Duration(seconds: 1));
      _simulateLocalRuleBasedParse(userText);
      setState(() => _isAILoading = false);
      return;
    }

    try {
      const String systemInstruction = """
أنت عقل نظام التحكم والأتمتة الذكي لأبو ماجد.
مهمتك هي ترجمة الجملة العامية العربية إلى أمر JSON منظم يفهمه وكيل الكمبيوتر.
أنواع الأوامر المدعومة:
1. "screenshot": التقاط شاشة الكمبيوتر.
2. "system_check": فحص منافذ ومعالج الكمبيوتر.
3. "terminal": تشغيل أمر CMD. فورمات الـ JSON: {"type": "terminal", "params": {"command": "أمر التيرمينال هنا"}}
4. "web_automate": فتح كروم والبحث. فورمات الـ JSON: {"type": "web_automate", "params": {"url": "رابط الموقع", "query": "بحث اختياري"}}
5. "gui_illustrator": أتمتة الستريتور. فورمات الـ JSON: {"type": "gui_illustrator", "params": {"action": "open_app" أو "shortcut", "text": "اختصار الأزرار"}}
6. "execute_python": تشغيل كود بايثون مخصص. فورمات الـ JSON: {"type": "execute_python", "params": {"code": "كود البايثون هنا"}}

ملاحظة هامة: يجب أن تعيد فقط كود JSON صالح وبدون أي نصوص إضافية أو علامات ماركداون (مثل ```json).
""";

      final content = [
        Content.text(systemInstruction),
        Content.text(userText),
      ];

      final response = await _geminiModel!.generateContent(content);
      final responseText = response.text?.trim() ?? "";

      try {
        final parsedJson = jsonDecode(responseText);
        final String type = parsedJson['type'];
        final Map<String, dynamic>? params = parsedJson['params'] != null ? Map<String, dynamic>.from(parsedJson['params']) : null;

        bool needsApproval = false;
        String approvalMsg = "هل توافق على تشغيل العملية؟";
        if (type == 'terminal' || type == 'execute_python') {
          needsApproval = true;
          approvalMsg = "طلب الوكيل تشغيل كود/أمر نظام: $userText";
        }

        _pushCommand(
          type: type,
          params: params,
          requiresApproval: needsApproval,
          approvalMessage: approvalMsg,
        );
      } catch (e) {
        setState(() {
          _chatMessages.add({
            'isUser': false,
            'text': 'لم أستطع ترجمة الأمر بدقة إلى كود تحكم. الرد المقترح: $responseText',
            'time': _getFormattedTime(),
          });
        });
      }
    } catch (e) {
      setState(() {
        _chatMessages.add({
          'isUser': false,
          'text': 'عذراً، واجهت مشكلة أثناء الاتصال بالذكاء الاصطناعي: $e',
          'time': _getFormattedTime(),
        });
      });
    } finally {
      setState(() => _isAILoading = false);
      _scrollToBottom();
    }
  }

  void _simulateLocalRuleBasedParse(String text) {
    String cleanText = text.toLowerCase();
    if (cleanText.contains('شاشه') || cleanText.contains('صوره') || cleanText.contains('screenshot')) {
      _pushCommand(type: 'screenshot');
    } else if (cleanText.contains('فحص') || cleanText.contains('شيك') || cleanText.contains('check')) {
      _pushCommand(type: 'system_check');
    } else if (cleanText.contains('الستريتور') || cleanText.contains('illustrator')) {
      _pushCommand(
        type: 'gui_illustrator',
        params: {'action': 'open_app'},
      );
    } else if (cleanText.contains('افتح موقع') || cleanText.contains('تصفح')) {
      _pushCommand(
        type: 'web_automate',
        params: {'url': 'https://www.google.com', 'query': 'أبو ماجد للسلامة'},
      );
    } else {
      setState(() {
        _chatMessages.add({
          'isUser': false,
          'text': 'لم أجد كلمة دلالية معروفة (مثل: شاشة، فحص، الستريتور، افتح موقع). يرجى إدخال مفتاح Gemini API Key في الإعدادات للتأويل الذكي الكامل.',
          'time': _getFormattedTime(),
        });
      });
    }
  }

  void _showApprovalBottomSheet(String cmdId, String message) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFF18181B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shield_outlined, color: Colors.amber, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'تأكيد تشغيل أمني مطلوب',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: Colors.grey[300],
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _approvalsRef.child(cmdId).update({'status': 'APPROVED'});
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        minimumSize: const Size(double.infinity, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('موافق، نفّذ الآن', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _approvalsRef.child(cmdId).update({'status': 'DENIED'});
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF27272A)),
                        foregroundColor: Colors.red,
                        minimumSize: const Size(double.infinity, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('رفض الأمر', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildChatView(),
      _buildDashboardView(),
      _buildHistoryView(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _getAppBarTitle(),
              style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF09090B),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: const Color(0xFF27272A), height: 0.5),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.grey, size: 20),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const ConfigurationScreen()),
              );
            },
          ),
        ],
      ),
      body: pages[_currentTabIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF27272A), width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTabIndex,
          onTap: (index) => setState(() => _currentTabIndex = index),
          backgroundColor: const Color(0xFF09090B),
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 11),
          unselectedLabelStyle: GoogleFonts.cairo(fontWeight: FontWeight.normal, fontSize: 11),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.forum_outlined, size: 20),
              label: 'مساعد الذكاء',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_rounded, size: 20),
              label: 'لوحة الأزرار',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_toggle_off, size: 20),
              label: 'سجل العمليات',
            ),
          ],
        ),
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_currentTabIndex) {
      case 0:
        return 'المساعد الذكي';
      case 1:
        return 'لوحة التحكم الفورية';
      case 2:
        return 'سجل أداء الوكيل';
      default:
        return 'التحكم بالوكيل';
    }
  }

  // =====================================================================
  // واجهة لوحة الأزرار السريعة (Dashboard - Minimalist & Modern)
  // =====================================================================
  Widget _buildDashboardView() {
    final List<Map<String, dynamic>> buttons = [
      {
        'title': 'تصوير الشاشة',
        'subtitle': 'التقاط وحفظ شاشة سطح المكتب',
        'icon': Icons.screenshot_monitor_rounded,
        'action': () => _pushCommand(type: 'screenshot'),
      },
      {
        'title': 'فحص النظام',
        'subtitle': 'الخدمات والمنافذ النشطة',
        'icon': Icons.fact_check_outlined,
        'action': () => _pushCommand(type: 'system_check'),
      },
      {
        'title': 'تشغيل بيئة العمل',
        'subtitle': 'تشغيل Android Studio',
        'icon': Icons.code_rounded,
        'action': () => _pushCommand(
              type: 'terminal',
              params: {'command': 'start androidstudio'},
              requiresApproval: true,
              approvalMessage: 'هل توافق على تشغيل بيئة برمجة أندرويد ستوديو؟',
            ),
      },
      {
        'title': 'أتمتة المتصفح',
        'subtitle': 'فتح كروم وإجراء بحث تلقائي',
        'icon': Icons.public,
        'action': () => _pushCommand(
              type: 'web_automate',
              params: {'url': 'https://www.google.com', 'query': 'Abu Majed for Safety'},
            ),
      },
      {
        'title': 'تشغيل Illustrator',
        'subtitle': 'فتح برنامج التصميم فوراً',
        'icon': Icons.palette_outlined,
        'action': () => _pushCommand(
              type: 'gui_illustrator',
              params: {'action': 'open_app'},
            ),
      },
      {
        'title': 'مستند جديد بالستريتور',
        'subtitle': 'إنشاء مستند جديد (Ctrl+N)',
        'icon': Icons.create_new_folder_outlined,
        'action': () => _pushCommand(
              type: 'gui_illustrator',
              params: {'action': 'shortcut', 'text': 'ctrl+n'},
            ),
      },
    ];

    return Scrollbar(
      child: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.15,
        ),
        itemCount: buttons.length,
        itemBuilder: (context, index) {
          final btn = buttons[index];
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF18181B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF27272A), width: 0.8),
            ),
            child: InkWell(
              onTap: btn['action'] as VoidCallback,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.circle, size: 8, color: Color(0xFF3B82F6)),
                    const SizedBox(height: 8),
                    Icon(btn['icon'] as IconData, color: Colors.white, size: 24),
                    const Spacer(),
                    Text(
                      btn['title'] as String,
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12.5, color: Colors.white),
                    ),
                    Text(
                      btn['subtitle'] as String,
                      style: GoogleFonts.cairo(color: Colors.grey[500], fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // =====================================================================
  // واجهة المحادثة الذكية (Clean Chat Stream - Claude / GPT Style)
  // =====================================================================
  Widget _buildChatView() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _chatScrollController,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            itemCount: _chatMessages.length + (_isAILoading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _chatMessages.length) {
                return _buildAILoadingBubble();
              }
              final msg = _chatMessages[index];
              return _buildChatBubble(msg);
            },
          ),
        ),
        _buildChatInputBar(),
      ],
    );
  }

  Widget _buildAILoadingBubble() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF27272A),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.auto_awesome, size: 14, color: Colors.white70),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المساعد',
                  style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey[400]),
                ),
                const SizedBox(height: 4),
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 1.5, valueColor: AlwaysStoppedAnimation(Colors.grey)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(Map<String, dynamic> msg) {
    final bool isUser = msg['isUser'] as bool;
    final String? imgBase64 = msg['image'];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الرمز التعريفي (الرمز الشخصي للمستخدم أو ذكاء اصطناعي)
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isUser ? const Color(0xFF3B82F6).withOpacity(0.1) : const Color(0xFF27272A),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              isUser ? Icons.person_outline : Icons.auto_awesome,
              size: 14,
              color: isUser ? const Color(0xFF3B82F6) : Colors.white70,
            ),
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
                      isUser ? 'أبو ماجد' : 'المساعد',
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: isUser ? const Color(0xFF3B82F6) : Colors.grey[400],
                      ),
                    ),
                    Text(
                      msg['time'] as String,
                      style: GoogleFonts.inter(fontSize: 9, color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  msg['text'] as String,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                if (imgBase64 != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      base64Decode(imgBase64),
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF09090B),
        border: Border(top: BorderSide(color: Color(0xFF27272A), width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF18181B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF27272A), width: 0.8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _chatController,
                onSubmitted: _handleUserChat,
                style: GoogleFonts.cairo(fontSize: 13.5, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'اكتب طلباً بالعامية (مثال: طق الشاشة الحين)',
                  hintStyle: GoogleFonts.cairo(color: Colors.grey[500], fontSize: 11),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_upward_rounded, color: Colors.black, size: 20),
              onPressed: () => _handleUserChat(_chatController.text),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================================
  // واجهة سجل الأوامر والعمليات التاريخية (History - Minimalist)
  // =====================================================================
  Widget _buildHistoryView() {
    if (_commandHistory.isEmpty) {
      return Center(
        child: Text('لا توجد عمليات مسجلة حالياً.', style: GoogleFonts.cairo(color: Colors.grey[500])),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _commandHistory.length,
      itemBuilder: (context, index) {
        final cmd = _commandHistory[index];
        final DateTime dt = DateTime.fromMillisecondsSinceEpoch(cmd['timestamp']);
        final String formattedDate = "${dt.hour}:${dt.minute} - ${dt.day}/${dt.month}";

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF18181B),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF27272A), width: 0.8),
          ),
          child: ListTile(
            leading: Icon(
              _getIconForCmdType(cmd['type']),
              color: Colors.grey[400],
              size: 20,
            ),
            title: Text(
              'أمر: ${_translateCmdType(cmd['type'])}',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12.5, color: Colors.white),
            ),
            subtitle: Text(
              'وقت الطلب: $formattedDate',
              style: GoogleFonts.cairo(fontSize: 9.5, color: Colors.grey[500]),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _getStatusColor(cmd['status']).withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _getStatusColor(cmd['status']).withOpacity(0.3), width: 0.8),
              ),
              child: Text(
                _translateStatus(cmd['status']),
                style: GoogleFonts.cairo(color: _getStatusColor(cmd['status']), fontSize: 8.5, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getFormattedTime() {
    final now = DateTime.now();
    return "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
  }

  String _translateCmdType(String type) {
    switch (type) {
      case 'screenshot':
        return 'تصوير الشاشة';
      case 'system_check':
        return 'فحص النظام';
      case 'terminal':
        return 'سطر الأوامر';
      case 'web_automate':
        return 'أتمتة الويب';
      case 'gui_illustrator':
        return 'أتمتة Illustrator';
      case 'execute_python':
        return 'كود بايثون ديناميكي';
      default:
        return type;
    }
  }

  IconData _getIconForCmdType(String type) {
    switch (type) {
      case 'screenshot':
        return Icons.screenshot_monitor;
      case 'system_check':
        return Icons.fact_check_outlined;
      case 'terminal':
        return Icons.code_rounded;
      case 'web_automate':
        return Icons.web;
      case 'gui_illustrator':
        return Icons.brush_outlined;
      case 'execute_python':
        return Icons.integration_instructions_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.greenAccent;
      case 'processing':
        return Colors.blueAccent;
      case 'rejected':
        return Colors.redAccent;
      case 'pending':
      default:
        return Colors.orangeAccent;
    }
  }

  String _translateStatus(String status) {
    switch (status) {
      case 'completed':
        return 'مكتمل';
      case 'processing':
        return 'جاري العمل';
      case 'rejected':
        return 'مرفوض';
      case 'pending':
      default:
        return 'معلق';
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _chatController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }
}

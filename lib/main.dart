import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'services/ai_service.dart';
import 'services/phone_actions.dart';

void main() {
  runApp(const VaniApp());
}

class VaniApp extends StatelessWidget {
  const VaniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vani AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0817),
        primaryColor: const Color(0xFF7C3AED),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8B5CF6),
          secondary: Color(0xFFA855F7),
          surface: Color(0xFF161129),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  String _assistantName = "Vani";
  String _selectedPersonality = "Normal";
  String _orbStyle = "Classic";
  bool _showHerEverywhere = false;
  bool _reduceMotion = false;

  final List> _chatHistory = [
    {
      "role": "ai",
      "text": "Namaste! Main Vani hoon. Bolo kya help karun — call, WhatsApp, YouTube open, ya koi sawaal?"
    }
  ];

  void _openLiveVoice() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveVoiceScreen(
          assistantName: _assistantName,
          orbStyle: _orbStyle,
          personality: _selectedPersonality,
          onVoiceResult: (userText, aiReply) {
            setState(() {
              _chatHistory.add({"role": "user", "text": userText});
              _chatHistory.add({"role": "ai", "text": aiReply});
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        assistantName: _assistantName,
        onTapTalk: _openLiveVoice,
        onSendPrompt: (text) {
          setState(() {
            _chatHistory.add({"role": "user", "text": text});
            _selectedIndex = 1;
          });
        },
        onQuickMode: (tabIndex) => setState(() => _selectedIndex = tabIndex),
      ),
      ChatScreen(
        assistantName: _assistantName,
        personality: _selectedPersonality,
        messages: _chatHistory,
        onNewMessage: (role, text) {
          setState(() => _chatHistory.add({"role": role, "text": text}));
        },
      ),
      HistoryScreen(messages: _chatHistory),
      SettingsScreen(
        assistantName: _assistantName,
        selectedPersonality: _selectedPersonality,
        orbStyle: _orbStyle,
        showHerEverywhere: _showHerEverywhere,
        reduceMotion: _reduceMotion,
        onUpdateSettings: (name, personality, orb, showEverywhere, motion) {
          setState(() {
            _assistantName = name;
            _selectedPersonality = personality;
            _orbStyle = orb;
            _showHerEverywhere = showEverywhere;
            _reduceMotion = motion;
          });
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_selectedIndex]),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFF17122B),
          borderRadius: BorderRadius.circular(36),
          border: Border.all(color: const Color(0xFF3B2866), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.home_rounded, "Home", 0),
            _navItem(Icons.chat_bubble_outline_rounded, "Chat", 1),
            GestureDetector(
              onTap: _openLiveVoice,
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFFD8B4FE), Color(0xFF7C3AED), Color(0xFF3B0764)],
                  ),
                  border: Border.all(color: const Color(0xFFFBBF24), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.6),
                      blurRadius: 16,
                    )
                  ],
                ),
                child: Icon(
                  _showHerEverywhere ? Icons.face_retouching_natural : Icons.mic_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
            _navItem(Icons.history_rounded, "History", 2),
            _navItem(Icons.settings_outlined, "Settings", 3),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final active = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: active ? const Color(0xFFF59E0B) : Colors.white60, size: 22),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? const Color(0xFFF59E0B) : Colors.white60,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String assistantName;
  final VoidCallback onTapTalk;
  final Function(String) onSendPrompt;
  final Function(int) onQuickMode;

  const HomeScreen({
    super.key,
    required this.assistantName,
    required this.onTapTalk,
    required this.onSendPrompt,
    required this.onQuickMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF9333EA), width: 3),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2E1065), Color(0xFF0B0817)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.45),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.auto_awesome, color: Color(0xFFE9D5FF), size: 54),
                    const SizedBox(height: 8),
                    Text(
                      widget.assistantName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 0,
                child: GestureDetector(
                  onTap: widget.onTapTalk,
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF150E2B),
                      border: Border.all(color: const Color(0xFFC084FC), width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFA855F7).withValues(alpha: 0.6),
                          blurRadius: 20,
                        )
                      ],
                    ),
                    child: const Icon(Icons.mic_rounded, color: Color(0xFFE9D5FF), size: 36),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            "Tap to Talk",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF17122B),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFF3B2866)),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFFA855F7), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Ask me anything...",
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: Color(0xFF8B5CF6)),
                  onPressed: () {
                    if (_controller.text.trim().isNotEmpty) {
                      widget.onSendPrompt(_controller.text.trim());
                      _controller.clear();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _quickCard(Icons.chat_bubble_outline, "Chat", "Get instant answers", () => widget.onQuickMode(1)),
              const SizedBox(width: 10),
              _quickCard(Icons.image_outlined, "Create Image", "Photos into sketches", () => widget.onSendPrompt("Ek cyber art sketch banao")),
              const SizedBox(width: 10),
              _quickCard(Icons.description_outlined, "Write", "Notes, code, content", () => widget.onSendPrompt("Mujhe ek note likh kar do")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickCard(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF161129),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2E2152)),
          ),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF271B47),
                child: Icon(icon, color: const Color(0xFFC084FC), size: 20),
              ),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LiveVoiceScreen extends StatefulWidget {
  final String assistantName;
  final String orbStyle;
  final String personality;
  final Function(String, String) onVoiceResult;

  const LiveVoiceScreen({
    super.key,
    required this.assistantName,
    required this.orbStyle,
    required this.personality,
    required this.onVoiceResult,
  });

  @override
  State<LiveVoiceScreen> createState() => _LiveVoiceScreenState();
}

class _LiveVoiceScreenState extends State<LiveVoiceScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _isListening = false;
  String _statusText = "";
  String _spokenWords = "";

  @override
  void initState() {
    super.initState();
    _statusText = "${widget.assistantName} is listening...";
    _startListening();
  }

  Future<void> _startListening() async {
    final available = await _speech.initialize();
    if (!available) {
      setState(() => _statusText = "Mic permission required");
      return;
    }
    setState(() => _isListening = true);
    _speech.listen(
      onResult: (result) async {
        setState(() => _spokenWords = result.recognizedWords);
        if (result.finalResult && _spokenWords.isNotEmpty) {
          setState(() {
            _isListening = false;
            _statusText = "${widget.assistantName} is thinking...";
          });
          final reply = await AIService.askVani(
            prompt: _spokenWords,
            assistantName: widget.assistantName,
            personality: widget.personality,
          );
          widget.onVoiceResult(_spokenWords, reply);
          setState(() => _statusText = reply);
          await _tts.setLanguage("hi-IN");
          await _tts.speak(reply);
        }
      },
    );
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orbColors = widget.orbStyle == "Black hole"
        ? [const Color(0xFF000000), const Color(0xFFEA580C), const Color(0xFF7C2D12)]
        : widget.orbStyle == "Hologram"
            ? [const Color(0xFFA5F3FC), const Color(0xFF06B6D4), const Color(0xFF164E63)]
            : [const Color(0xFF67E8F9), const Color(0xFF7C3AED), const Color(0xFF1E1B4B)];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text("${widget.assistantName} • ${widget.personality} Mode"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _isListening ? null : _startListening,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: orbColors),
                    boxShadow: [
                      BoxShadow(
                        color: orbColors[1].withValues(alpha: 0.65),
                        blurRadius: 45,
                        spreadRadius: 8,
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Text(
                _statusText,
                textAlign: TextAlign.center,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 12),
              if (_spokenWords.isNotEmpty)
                Text(
                  "\"$_spokenWords\"",
                  style: const TextStyle(color: Colors.white60, fontSize: 14),
                ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _startListening,
                icon: const Icon(Icons.mic),
                label: const Text("Speak Again"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String assistantName;
  final String personality;
  final List> messages;
  final Function(String, String) onNewMessage;

  const ChatScreen({
    super.key,
    required this.assistantName,
    required this.personality,
    required this.messages,
    required this.onNewMessage,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  bool _loading = false;

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    widget.onNewMessage("user", text);
    _msgController.clear();

    final actionResult = await PhoneActions.handleCommand(text);
    if (actionResult != null) {
      widget.onNewMessage("ai", actionResult);
      return;
    }

    setState(() => _loading = true);
    final reply = await AIService.askVani(
      prompt: text,
      assistantName: widget.assistantName,
      personality: widget.personality,
    );
    setState(() => _loading = false);
    widget.onNewMessage("ai", reply);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          title: Text(widget.assistantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          subtitle: Text("Personality: ${widget.personality}", style: const TextStyle(color: Color(0xFFC084FC), fontSize: 12)),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: widget.messages.length,
            itemBuilder: (_, i) {
              final isUser = widget.messages[i]["role"] == "user";
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(14),
                  constraints: const BoxConstraints(maxWidth: 290),
                  decoration: BoxDecoration(
                    color: isUser ? const Color(0xFF3B2866) : const Color(0xFF17122B),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(widget.messages[i]["text"] ?? ""),
                ),
              );
            },
          ),
        ),
        if (_loading) const LinearProgressIndicator(color: Color(0xFF8B5CF6)),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgController,
                  decoration: InputDecoration(
                    hintText: "Message ${widget.assistantName}...",
                    filled: true,
                    fillColor: const Color(0xFF17122B),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: const Color(0xFF7C3AED),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: () => _send(_msgController.text),
                ),
              )
            ],
          ),
        )
      ],
    );
  }
}

class HistoryScreen extends StatelessWidget {
  final List> messages;
  const HistoryScreen({super.key, required this.messages});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text("Chats & Memory", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF17122B),
          child: ListTile(
            leading: const Icon(Icons.history, color: Color(0xFFA855F7)),
            title: const Text("Current Active Session"),
            subtitle: Text("${messages.length} messages saved"),
          ),
        )
      ],
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final String assistantName;
  final String selectedPersonality;
  final String orbStyle;
  final bool showHerEverywhere;
  final bool reduceMotion;
  final Function(String, String, String, bool, bool) onUpdateSettings;

  const SettingsScreen({
    super.key,
    required this.assistantName,
    required this.selectedPersonality,
    required this.orbStyle,
    required this.showHerEverywhere,
    required this.reduceMotion,
    required this.onUpdateSettings,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storage = const FlutterSecureStorage();
  final personalities = [
    "Normal",
    "Friendly",
    "Professional",
    "Funny",
    "Companion",
    "GF Mode",
    "Teacher",
    "Developer",
    "Hungry",
    "Nautanki"
  ];
  final orbStyles = ["Classic", "Hologram", "Black hole", "Eclipse", "Saturn"];

  void _showApiKeyDialog() async {
    final geminiCtrl = TextEditingController(text: await _storage.read(key: "gemini_key") ?? "");
    final groqCtrl = TextEditingController(text: await _storage.read(key: "groq_key") ?? "");

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF17122B),
        title: const Text("Connections (API Keys)"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: geminiCtrl,
              decoration: const InputDecoration(labelText: "Gemini API Key"),
            ),
            TextField(
              controller: groqCtrl,
              decoration: const InputDecoration(labelText: "Groq API Key"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await _storage.write(key: "gemini_key", value: geminiCtrl.text.trim());
              await _storage.write(key: "groq_key", value: groqCtrl.text.trim());
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Save Keys"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [Color(0xFF2E1065), Color(0xFF17122B)]),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("${widget.assistantName.toUpperCase()} AI", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text("Your Personal AI Assistant • v1.0 • Made in India"),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text("AI SETTINGS", style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 8),
        ListTile(
          tileColor: const Color(0xFF17122B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: const Icon(Icons.vpn_key, color: Color(0xFFA855F7)),
          title: const Text("Connections"),
          subtitle: const Text("Gemini and Groq keys"),
          trailing: ElevatedButton(onPressed: _showApiKeyDialog, child: const Text("Add a key")),
        ),
        const SizedBox(height: 10),
        ListTile(
          tileColor: const Color(0xFF17122B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: const Icon(Icons.psychology, color: Color(0xFFA855F7)),
          title: const Text("Personality"),
          subtitle: Text(widget.selectedPersonality),
          trailing: DropdownButton<String>(
            value: widget.selectedPersonality,
            dropdownColor: const Color(0xFF17122B),
            items: personalities.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
            onChanged: (val) {
              if (val != null) {
                widget.onUpdateSettings(widget.assistantName, val, widget.orbStyle, widget.showHerEverywhere, widget.reduceMotion);
              }
            },
          ),
        ),
        const SizedBox(height: 18),
        const Text("LOOK & FEEL", style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 8),
        ListTile(
          tileColor: const Color(0xFF17122B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: const Icon(Icons.blur_circular, color: Color(0xFFA855F7)),
          title: const Text("Orb style"),
          trailing: DropdownButton<String>(
            value: widget.orbStyle,
            dropdownColor: const Color(0xFF17122B),
            items: orbStyles.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
            onChanged: (val) {
              if (val != null) {
                widget.onUpdateSettings(widget.assistantName, widget.selectedPersonality, val, widget.showHerEverywhere, widget.reduceMotion);
              }
            },
          ),
        ),
        SwitchListTile(
          title: const Text("Show her everywhere"),
          subtitle: const Text("Replaces the Talk button with character avatar"),
          value: widget.showHerEverywhere,
          activeTrackColor: const Color(0xFFA855F7),
          onChanged: (v) => widget.onUpdateSettings(widget.assistantName, widget.selectedPersonality, widget.orbStyle, v, widget.reduceMotion),
        ),
        SwitchListTile(
          title: const Text("Reduce motion"),
          subtitle: const Text("Calmer screens with fewer animations"),
          value: widget.reduceMotion,
          activeTrackColor: const Color(0xFFA855F7),
          onChanged: (v) => widget.onUpdateSettings(widget.assistantName, widget.selectedPersonality, widget.orbStyle, widget.showHerEverywhere, v),
        ),
      ],
    );
  }
}

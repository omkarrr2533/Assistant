import 'package:flutter/material.dart';
import 'services/weather_service.dart';
import 'services/gold_service.dart';
import 'services/gemini_service.dart';

void main() {
  runApp(const LunaApp());
}

class LunaApp extends StatelessWidget {
  const LunaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luna AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF69B4),
          secondary: Color(0xFF9B59B6),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String _lunaMessage = '';
  String _currentEmoji = '😊';
  bool _isLoading = false;
  bool _isListening = false;
  final TextEditingController _textController = TextEditingController();
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _showGreeting();
  }

  void _showGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      _lunaMessage = 'Good Morning! ☀️ Ready for today?';
    } else if (hour < 17) {
      _lunaMessage = 'Good Afternoon! 🌤️ How\'s your day going?';
    } else if (hour < 21) {
      _lunaMessage = 'Good Evening! 🌆 Hope you had a great day!';
    } else {
      _lunaMessage = 'Good Night! 🌙 Don\'t stay up too late!';
    }
  }

  // Fetch REAL weather
  Future<void> _getWeather() async {
    setState(() {
      _isLoading = true;
      _lunaMessage = 'Checking weather... 🌤️';
      _currentEmoji = '🤔';
    });

    final result = await WeatherService.getCurrent();

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _lunaMessage =
        'It\'s ${result['temp']}°C and ${result['condition']} '
            'in ${result['city']} ${result['emoji']}';
        _currentEmoji = '🎉';
      } else {
        _lunaMessage = 'Couldn\'t get weather 😅 Check internet!';
        _currentEmoji = '😢';
      }
    });

    _resetEmoji();
  }

  // Fetch REAL gold price
  Future<void> _getGoldPrice() async {
    setState(() {
      _isLoading = true;
      _lunaMessage = 'Checking gold price... 💰';
      _currentEmoji = '🤔';
    });

    final result = await GoldService.getGoldPrice();

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _lunaMessage = 'Gold price today is ${result['price']}! 💰';
        _currentEmoji = '🎉';
      } else {
        _lunaMessage = 'Couldn\'t get gold price 😅';
        _currentEmoji = '😢';
      }
    });

    _resetEmoji();
  }

  // Ask Gemini AI
  Future<void> _askLuna(String question) async {
    setState(() {
      _isLoading = true;
      _lunaMessage = 'Let me think... 🤔';
      _currentEmoji = '🤔';
    });

    final response = await GeminiService.ask(question);

    setState(() {
      _isLoading = false;
      _lunaMessage = response;
      _currentEmoji = '💬';
    });

    _resetEmoji();
  }

  // Get time
  void _getTime() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final amPm = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    setState(() {
      _lunaMessage =
      'It\'s $hour:$minute $amPm ⏰\n'
          'Today is ${days[now.weekday - 1]}, '
          '${now.day}/${now.month}/${now.year} 📅';
      _currentEmoji = '💬';
    });

    _resetEmoji();
  }

  void _resetEmoji() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() => _currentEmoji = '😊');
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 10),
            _buildLunaCharacter(),
            const SizedBox(height: 16),
            _buildMessageBubble(),
            const SizedBox(height: 16),
            _buildQuickActions(),
            const SizedBox(height: 12),
            _buildMoreActions(),
            const Spacer(),
            _buildTextInput(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Luna AI',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF69B4),
                ),
              ),
              Text(
                'Your Smart Assistant 💕',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, color: Colors.green, size: 8),
                SizedBox(width: 4),
                Text('Online', style: TextStyle(color: Colors.green, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLunaCharacter() {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animController.value * 6),
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2D2D44),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF69B4).withOpacity(0.3),
                  blurRadius: 25 + (_animController.value * 15),
                  spreadRadius: 5,
                ),
              ],
              border: Border.all(
                color: const Color(0xFFFF69B4).withOpacity(0.5),
                width: 3,
              ),
            ),
            child: Center(
              child: _isLoading
                  ? const CircularProgressIndicator(
                color: Color(0xFFFF69B4),
              )
                  : Text(
                _currentEmoji,
                style: const TextStyle(fontSize: 70),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFFF69B4).withOpacity(0.2),
        ),
      ),
      child: Text(
        _lunaMessage,
        style: const TextStyle(
          fontSize: 15,
          color: Colors.white,
          height: 1.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _quickButton('🌤️', 'Weather', _getWeather),
          _quickButton('💰', 'Gold', _getGoldPrice),
          _quickButton('⏰', 'Time', _getTime),
          _quickButton('💪', 'Motivate', () {
            _askLuna('Give me a short motivational quote for a student');
          }),
        ],
      ),
    );
  }

  Widget _buildMoreActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _quickButton('📚', 'Study\nTip', () {
            _askLuna('Give me a short study tip for college student');
          }),
          _quickButton('😂', 'Joke', () {
            _askLuna('Tell me a short funny joke');
          }),
          _quickButton('🧠', 'Fact', () {
            _askLuna('Tell me an interesting short fact');
          }),
          _quickButton('💕', 'Luna', () {
            _askLuna('Say something sweet and caring to me');
          }),
        ],
      ),
    );
  }

  Widget _quickButton(String emoji, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: Container(
        width: 75,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2D2D44),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Ask Luna anything...',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF2D2D44),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onSubmitted: (text) {
                if (text.trim().isNotEmpty) {
                  _askLuna(text.trim());
                  _textController.clear();
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              if (_textController.text.trim().isNotEmpty) {
                _askLuna(_textController.text.trim());
                _textController.clear();
              }
            },
            child: Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFF69B4),
              ),
              child: const Icon(
                Icons.send,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
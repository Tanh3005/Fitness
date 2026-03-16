import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- Biến Bấm giờ (Stopwatch) ---
  int _seconds = 0;
  Timer? _stopwatchTimer;
  bool _isStopwatchRunning = false;
  List<String> _history = [];

  // --- Biến Hẹn giờ (Timer) ---
  Duration _countdownDuration = const Duration();
  Timer? _countdownTimer;
  bool _isCountdownRunning = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadHistory(); // Tải lịch sử khi mở màn hình
  }

  // ==========================================
  // XỬ LÝ LỊCH SỬ (Tối đa 10 mục)
  // ==========================================
  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _history = prefs.getStringList('workout_history') ?? [];
    });
  }

  Future<void> _saveToHistory(String time) async {
    final prefs = await SharedPreferences.getInstance();
    String now = DateFormat('HH:mm - dd/MM').format(DateTime.now());
    String record = "$time ($now)";

    _history.insert(0, record); // Thêm vào đầu danh sách
    if (_history.length > 10) _history.removeLast(); // Xóa mục thứ 11

    await prefs.setStringList('workout_history', _history);
    setState(() {});
  }

  // ==========================================
  // LOGIC BẤM GIỜ (STOPWATCH)
  // ==========================================
  void _startStopwatch() {
    if (_stopwatchTimer != null) return;
    setState(() => _isStopwatchRunning = true);
    _stopwatchTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds++);
    });
  }

  void _pauseStopwatch() {
    _stopwatchTimer?.cancel();
    _stopwatchTimer = null;
    setState(() => _isStopwatchRunning = false);
  }

  void _resetStopwatch() {
    if (_seconds > 0) _saveToHistory(_formatTime(_seconds)); // Lưu lịch sử trước khi xóa
    _pauseStopwatch();
    setState(() => _seconds = 0);
  }

  // ==========================================
  // LOGIC HẸN GIỜ (TIMER)
  // ==========================================
  void _startCountdown() {
    if (_countdownDuration.inSeconds == 0 || _countdownTimer != null) return;
    setState(() => _isCountdownRunning = true);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_countdownDuration.inSeconds > 0) {
          _countdownDuration -= const Duration(seconds: 1);
        } else {
          _stopCountdown();
          _showFinishDialog();
        }
      });
    });
  }

  void _stopCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    setState(() => _isCountdownRunning = false);
  }

  void _showFinishDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Hết giờ!"),
        content: const Text("Thời gian tập luyện đã kết thúc."),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hoàn thành"))],
      ),
    );
  }

  // Hàm định dạng thời gian
  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _stopwatchTimer?.cancel();
    _countdownTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bấm giờ tập luyện', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.timer), text: "BẤM GIỜ"),
            Tab(icon: Icon(Icons.hourglass_top), text: "HẸN GIỜ"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStopwatchTab(),
          _buildTimerTab(),
        ],
      ),
    );
  }

  // --- GIAO DIỆN TAB BẤM GIỜ ---
  Widget _buildStopwatchTab() {
    return Column(
      children: [
        const SizedBox(height: 60),
        Text(
          _formatTime(_seconds),
          style: const TextStyle(
            fontSize: 90,
            fontWeight: FontWeight.w200,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _isStopwatchRunning ? _pauseStopwatch : _startStopwatch,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                backgroundColor: _isStopwatchRunning ? Colors.orange : Colors.teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Text(_isStopwatchRunning ? 'Tạm dừng' : 'Bắt đầu', style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 20),
            OutlinedButton(
              onPressed: _seconds > 0 ? _resetStopwatch : null,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Kết thúc', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        const SizedBox(height: 50),
        const Divider(),
        const Text("LỊCH SỬ TẬP LUYỆN (GẦN NHẤT)", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        Expanded(
          child: _history.isEmpty
              ? const Center(child: Text("Chưa có lịch sử"))
              : ListView.builder(
            itemCount: _history.length,
            itemBuilder: (context, index) => ListTile(
              leading: const Icon(Icons.history, color: Colors.teal),
              title: Text(_history[index], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Lần tập thứ ${_history.length - index}"),
            ),
          ),
        )
      ],
    );
  }

  // --- GIAO DIỆN TAB HẸN GIỜ ---
  Widget _buildTimerTab() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 20),
        Text(
          "${_countdownDuration.inMinutes} phút : ${_countdownDuration.inSeconds % 60} giây",
          style: const TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: Colors.teal),
        ),
        const SizedBox(height: 40),
        if (!_isCountdownRunning)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Slider(
              value: _countdownDuration.inSeconds.toDouble(),
              min: 0,
              max: 1800, // Tối đa 30 phút
              activeColor: Colors.teal,
              onChanged: (val) => setState(() => _countdownDuration = Duration(seconds: val.toInt())),
            ),
          ),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: _countdownDuration.inSeconds > 0
              ? (_isCountdownRunning ? _stopCountdown : _startCountdown)
              : null,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            backgroundColor: _isCountdownRunning ? Colors.red : Colors.indigo,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          child: Text(_isCountdownRunning ? 'Dừng hẹn giờ' : 'Bắt đầu đếm ngược'),
        ),
        const SizedBox(height: 20),
        if (!_isCountdownRunning)
          TextButton(
            onPressed: () => setState(() => _countdownDuration = const Duration()),
            child: const Text("Xóa cài đặt"),
          )
      ],
    );
  }
}
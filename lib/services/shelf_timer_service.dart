import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShelfTimerService extends ChangeNotifier {
  static const Duration maxDuration = Duration(days: 8);
  late SharedPreferences _prefs;
  Timer? _timer;
  final Map<int, bool> _isRunning = {};
  final Map<int, DateTime> _startTimes = {};
  final Map<int, Duration> _elapsedAtPause = {};

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadData();
    _startTimer();
  }

  void _loadData() {
    for (int shelf = 1; shelf <= 3; shelf++) {
      final startTimeMs = _prefs.getInt('shelf_${shelf}_startTime');
      final elapsedMs = _prefs.getInt('shelf_${shelf}_elapsedAtPause') ?? 0;
      final running = _prefs.getBool('shelf_${shelf}_isRunning') ?? false;

      if (startTimeMs != null) {
        _startTimes[shelf] = DateTime.fromMillisecondsSinceEpoch(startTimeMs);
      }
      _elapsedAtPause[shelf] = Duration(milliseconds: elapsedMs);
      _isRunning[shelf] = running;
    }
  }

  void _saveData(int shelf) {
    final startTime = _startTimes[shelf];
    if (startTime != null) {
      _prefs.setInt('shelf_${shelf}_startTime', startTime.millisecondsSinceEpoch);
    }
    _prefs.setInt('shelf_${shelf}_elapsedAtPause', _elapsedAtPause[shelf]!.inMilliseconds);
    _prefs.setBool('shelf_${shelf}_isRunning', _isRunning[shelf]!);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      bool needsNotify = false;
      for (int shelf = 1; shelf <= 3; shelf++) {
        if (_isRunning[shelf] == true) {
          final currentElapsed = _calculateElapsed(shelf);
          if (currentElapsed >= maxDuration) {
            _isRunning[shelf] = false;
            _elapsedAtPause[shelf] = maxDuration;
            _saveData(shelf);
            needsNotify = true;
          } else {
            needsNotify = true; // for live update
          }
        }
      }
      if (needsNotify) {
        notifyListeners();
      }
    });
  }

  Duration _calculateElapsed(int shelf) {
    if (_isRunning[shelf] == true && _startTimes[shelf] != null) {
      return DateTime.now().difference(_startTimes[shelf]!) + (_elapsedAtPause[shelf] ?? Duration.zero);
    } else {
      return _elapsedAtPause[shelf] ?? Duration.zero;
    }
  }

  Duration getElapsed(int shelf) {
    return _calculateElapsed(shelf);
  }

  bool isRunning(int shelf) {
    return _isRunning[shelf] ?? false;
  }

  void startNewCycle(int shelf) {
    _startTimes[shelf] = DateTime.now();
    _elapsedAtPause[shelf] = Duration.zero;
    _isRunning[shelf] = true;
    _saveData(shelf);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
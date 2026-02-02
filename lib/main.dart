import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'OneClock',
      debugShowCheckedModeBanner: false,
      home: ClockPage(),
    );
  }
}

class ClockPage extends StatefulWidget {
  const ClockPage({super.key});
  @override
  State<ClockPage> createState() => _ClockPage();
}

class _ClockPage extends State<ClockPage> {
  String formattedTime = '';
  bool isFullscreen = false;
  bool showSeconds = false;
  late final Timer timer;

  static const _showSecondsKey = 'show_seconds';

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    setUp();
  }

  @override
  void dispose() {
    if (isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    timer.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> setUp() async {
    final prefs = await SharedPreferences.getInstance();

    showSeconds = prefs.getBool(_showSecondsKey) ?? true;

    updateTime();

    timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      setState(updateTime);
    });

    setState(() {});
  }

  void updateTime() {
    final pattern = 'HH:mm${showSeconds ? ':ss' : ''}';
    formattedTime = DateFormat(pattern).format(DateTime.now());
  }

  void toggleFullscreen() {
    setState(() {
      isFullscreen = !isFullscreen;
    });
    SystemChrome.setEnabledSystemUIMode(isFullscreen ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

  void toggleSeconds() async {
    setState(() {
      showSeconds = !showSeconds;
      updateTime();
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showSecondsKey, showSeconds);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.black),
      backgroundColor: Colors.black,
      body: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: Padding(
            padding: const EdgeInsets.all(100.0),
            child: Text(formattedTime, style: const TextStyle(fontSize: 1000, color: Colors.white)),
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'fullscreen',
            onPressed: toggleFullscreen,
            child: Icon(isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'seconds',
            onPressed: toggleSeconds,
            child: Icon(showSeconds ? Icons.timer : Icons.timer_off),
          ),
        ],
      ),
    );
  }
}

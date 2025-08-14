import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reward Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'SF Pro Display',
      ),
      home: RewardTrackerApp(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class RewardTrackerApp extends StatefulWidget {
  @override
  _RewardTrackerAppState createState() => _RewardTrackerAppState();
}

class _RewardTrackerAppState extends State<RewardTrackerApp>
    with TickerProviderStateMixin {
  static const String STORAGE_BOXES = "rt_boxes";
  static const String STORAGE_USED = "rt_usedSeconds";

  List<bool> boxes = List.filled(50, false);
  String currentScreen = "home";
  int usedSeconds = 0;
  int? animatingBox;
  String subtractHours = "";
  String subtractMinutes = "";
  late AnimationController _animationController;
  late Animation<double> _bounceAnimation;
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _loadData();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // Load boxes
    String? boxesData = prefs.getString(STORAGE_BOXES);
    if (boxesData != null) {
      try {
        List<dynamic> parsed = jsonDecode(boxesData);
        setState(() {
          boxes = parsed.map((e) => e == true).toList();
        });
      } catch (e) {
        print('Error loading boxes: $e');
      }
    }
    
    // Load used seconds
    int? savedUsedSeconds = prefs.getInt(STORAGE_USED);
    if (savedUsedSeconds != null) {
      setState(() {
        usedSeconds = savedUsedSeconds;
      });
    }
  }

  void _saveBoxes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(STORAGE_BOXES, jsonEncode(boxes));
  }

  void _saveUsedSeconds() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(STORAGE_USED, usedSeconds);
  }

  void _handleScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      setState(() {
        boxes.addAll(List.filled(25, false));
      });
    }
  }

  void _toggleBox(int index) {
    setState(() {
      boxes[index] = !boxes[index];
      animatingBox = index;
    });
    
    _animationController.forward().then((_) {
      _animationController.reverse();
      setState(() {
        animatingBox = null;
      });
    });
    
    HapticFeedback.lightImpact();
    _saveBoxes();
  }

  void _subtractTime() {
    int hoursToSubtract = int.tryParse(subtractHours) ?? 0;
    int minutesToSubtract = int.tryParse(subtractMinutes) ?? 0;
    int secondsToSubtract = hoursToSubtract * 3600 + minutesToSubtract * 60;
    
    if (secondsToSubtract > 0) {
      setState(() {
        usedSeconds += secondsToSubtract;
        subtractHours = "";
        subtractMinutes = "";
      });
      _saveUsedSeconds();
    }
  }

  void _resetProgress() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Progress'),
        content: Text('Reset all progress? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.remove(STORAGE_BOXES);
              await prefs.remove(STORAGE_USED);
              setState(() {
                boxes = List.filled(50, false);
                usedSeconds = 0;
              });
              Navigator.pop(context);
            },
            child: Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _clearAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Data'),
        content: Text('Clear all stored data? This will reset everything.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.remove(STORAGE_BOXES);
              await prefs.remove(STORAGE_USED);
              setState(() {
                boxes = List.filled(50, false);
                usedSeconds = 0;
              });
              Navigator.pop(context);
            },
            child: Text('Clear'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  int get _completedBoxes => boxes.where((box) => box).length;
  int get _totalEarnedHours => _completedBoxes ~/ 10;
  int get _totalEarnedSeconds => _totalEarnedHours * 3600;
  int get _remainingSeconds => (_totalEarnedSeconds - usedSeconds).clamp(0, double.infinity).toInt();

  Widget _buildHomeScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEBF8FF), Color(0xFFF3E8FF)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header with Logo
            Container(
              height: MediaQuery.of(context).size.height * 0.2,
              child: Center(
                child: Image.asset(
                  'assets/whale_logo.png',
                  fit: BoxFit.contain,
                  height: double.infinity,
                ),
              ),
            ),
            
            // Content Area
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Progress Bar
                    Container(
                      margin: EdgeInsets.only(bottom: 24),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Current Hour Progress',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                '${_completedBoxes % 10}/10',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: (_completedBoxes % 10) / 10,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF60A5FA), Color(0xFFA855F7)],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Grid
                    Expanded(
                      child: GridView.builder(
                        controller: _scrollController,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: boxes.length,
                        itemBuilder: (context, index) {
                          bool isCompleted = boxes[index];
                          bool isNewHourMilestone = (index + 1) % 10 == 0;
                          bool isAnimating = animatingBox == index;
                          
                          return GestureDetector(
                            onTap: () => _toggleBox(index),
                            child: AnimatedBuilder(
                              animation: _bounceAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: isAnimating ? _bounceAnimation.value : 1.0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isCompleted
                                          ? (isNewHourMilestone ? Color(0xFFF59E0B) : Color(0xFF10B981))
                                          : Colors.grey[300],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isCompleted
                                            ? (isNewHourMilestone ? Color(0xFFD97706) : Color(0xFF059669))
                                            : Colors.grey[400]!,
                                        width: 2,
                                      ),
                                      boxShadow: isCompleted
                                          ? [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.2),
                                                blurRadius: 8,
                                                offset: Offset(0, 4),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Stack(
                                      children: [
                                        // Box number
                                        Positioned(
                                          top: 4,
                                          left: 4,
                                          child: Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ),
                                        
                                        // Milestone indicator
                                        if (isNewHourMilestone)
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: Text(
                                              isCompleted ? '⭐' : '🎯',
                                              style: TextStyle(fontSize: 10),
                                            ),
                                          ),
                                        
                                        // Checkmark or star
                                        if (isCompleted)
                                          Center(
                                            child: Text(
                                              isNewHourMilestone ? '⭐' : '✓',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    
                    // Bottom Navigation
                    Container(
                      margin: EdgeInsets.only(top: 16, bottom: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => setState(() => currentScreen = "timer"),
                            icon: Icon(Icons.timer, size: 20),
                            label: Text(
                              'Time (${_remainingSeconds ~/ 3600}h ${(_remainingSeconds % 3600) ~/ 60}m)',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF8B5CF6),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _clearAllData,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFFEF4444),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text('Clear Data'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3E8FF), Color(0xFFFCE7F3)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              // Header
              Text(
                '⏰ Time Bank',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Total Earned: $_totalEarnedHours hours',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Time Used: ${usedSeconds ~/ 3600}h ${(usedSeconds % 3600) ~/ 60}m',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 32),
              
              // Time Display
              Container(
                padding: EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Available Time',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      _formatTime(_remainingSeconds),
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Courier',
                        color: _remainingSeconds > 0 ? Color(0xFF10B981) : Color(0xFFEF4444),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      _remainingSeconds > 0 ? '✨ Ready to use!' : '⚠️ No time available',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 32),
              
              // Quick Buttons
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Quick Use',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.5,
                      children: [15, 30, 60, 120].map((minutes) {
                        bool isDisabled = _remainingSeconds < minutes * 60;
                        Color buttonColor;
                        switch (minutes) {
                          case 15:
                            buttonColor = Color(0xFF3B82F6);
                            break;
                          case 30:
                            buttonColor = Color(0xFF6366F1);
                            break;
                          case 60:
                            buttonColor = Color(0xFF8B5CF6);
                            break;
                          default:
                            buttonColor = Color(0xFFEC4899);
                        }
                        
                        return ElevatedButton(
                          onPressed: isDisabled ? null : () {
                            setState(() {
                              usedSeconds += minutes * 60;
                            });
                            _saveUsedSeconds();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDisabled ? Colors.grey[300] : buttonColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Use ${minutes}min',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24),
              
              // Custom Time Input
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Custom Time Use',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hours',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8),
                              TextField(
                                onChanged: (value) => subtractHours = value,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText: '0',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: Color(0xFF8B5CF6), width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Minutes',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8),
                              TextField(
                                onChanged: (value) => subtractMinutes = value,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText: '0',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: Color(0xFF8B5CF6), width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: (subtractHours.isEmpty && subtractMinutes.isEmpty) ? null : _subtractTime,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFF97316),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Use This Time',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24),
              
              // Navigation
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => setState(() => currentScreen = "home"),
                    icon: Icon(Icons.home, size: 20),
                    label: Text('Home'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _resetProgress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('Reset All'),
                  ),
                ],
              ),
              
              SizedBox(height: 24),
              
              // Stats
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      '📊 Statistics',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Boxes completed: $_completedBoxes',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      'Progress to next hour: ${_completedBoxes % 10}/10 boxes',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '🎯 Complete 10 boxes = +1 hour (∞ stackable!)',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF16A34A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: currentScreen == "home" ? _buildHomeScreen() : _buildTimerScreen(),
    );
  }
}
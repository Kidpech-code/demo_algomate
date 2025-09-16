import 'package:demo_algomate/presentation/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:algomate/algomate.dart';
import 'dart:math';
import 'dart:async';
import 'pages/custom_objects_demo.dart';
import 'pages/performance_monitor.dart';

void main() {
  runApp(const AlgoMateDemo());
}

class AlgoMateDemo extends StatelessWidget {
  const AlgoMateDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlgoMate Demo - เทคโนโลยีล้ำยุค',
      theme: ThemeData.from(
        colorScheme: ColorScheme.fromSeed(seedColor: AppTheme.primaryColor, primary: AppTheme.primaryColor, secondary: AppTheme.accentColor),
        textTheme: ThemeData.light().textTheme,
      ),
      home: const DemoHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> with TickerProviderStateMixin {
  late AlgoSelectorFacade _selector;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Performance metrics
  String _lastAlgorithm = '';
  int _lastExecutionTime = 0;
  int _throughput = 0;
  bool _isRunning = false;

  // Demo data
  List<int> _sortData = [];
  String _demoStatus = 'พร้อมสำหรับการสาธิต';

  @override
  void initState() {
    super.initState();
    _selector = AlgoSelectorFacade.development();

    // Initialize animations
    _fadeController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.elasticOut));

    // Start animations
    _fadeController.forward();
    _slideController.forward();

    // Generate initial demo data
    _generateDemoData(1000);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _generateDemoData(int size) {
    final random = Random();
    _sortData = List.generate(size, (index) => random.nextInt(size * 2));
    setState(() {});
  }

  Future<void> _demonstrateAlgoMate(int dataSize) async {
    setState(() {
      _isRunning = true;
      _demoStatus = 'กำลังประมวลผล ${dataSize.toStringAsFixed(0)} รายการ...';
    });

    _generateDemoData(dataSize);

    try {
      final stopwatch = Stopwatch()..start();

      final result = _selector.sort(
        input: _sortData,
        hint: SelectorHint(n: _sortData.length),
      );

      stopwatch.stop();

      result.fold(
        (success) {
          setState(() {
            _lastAlgorithm = success.selectedStrategy.name;
            _lastExecutionTime = stopwatch.elapsedMicroseconds;
            _throughput = (_sortData.length / _lastExecutionTime * 1000000).round();
            _demoStatus = 'สำเร็จ! ใช้ $_lastAlgorithm';
            _isRunning = false;
          });
        },
        (failure) {
          setState(() {
            _demoStatus = 'เกิดข้อผิดพลาด: ${failure.message}';
            _isRunning = false;
          });
        },
      );
    } catch (e) {
      setState(() {
        _demoStatus = 'เกิดข้อผิดพลาด: $e';
        _isRunning = false;
      });
    }
  }

  Widget _buildInfoChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withOpacity(0.8), color.withOpacity(0.4)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.6), width: 1),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child, EdgeInsetsGeometry? padding, EdgeInsetsGeometry? margin}) {
    return Container(
      margin: margin ?? const EdgeInsets.all(8),
      padding: padding ?? const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration,
      child: child,
    );
  }

  Widget _buildPerformanceMetric({required String label, required String value, required IconData icon, required Color color}) {
    return _buildGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildAlgorithmDemo({
    required String title,
    required String description,
    required VoidCallback onTap,
    required IconData icon,
    required List<Color> gradientColors,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: gradientColors.first.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.9))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    _buildGlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [AppTheme.primaryColor, AppTheme.accentColor],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 4))],
                                ),
                                child: const Icon(Icons.psychology, color: Colors.white, size: 32),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('AlgoMate Demo', style: Theme.of(context).textTheme.displayMedium),
                                    Text(
                                      'เทคโนโลยีอัลกอริทึมอัจฉริยะ',
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.accentColor),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'ระบบเลือกอัลกอริทึมอัตโนมัติที่ฉลาดที่สุด พร้อมการวิเคราะห์ประสิทธิภาพแบบเรียลไทม์',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildInfoChip('🚀 8M+ elements/sec', AppTheme.successColor),
                              _buildInfoChip('🧠 Smart Selection', AppTheme.primaryColor),
                              _buildInfoChip('⚡ Real-time', AppTheme.accentColor),
                              _buildInfoChip('📊 Analytics', AppTheme.warningColor),
                              _buildInfoChip('🎯 Precision', AppTheme.errorColor),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Performance Metrics
                    Text('เมตริกประสิทธิภาพ', style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildPerformanceMetric(
                            label: 'อัลกอริทึม',
                            value: _lastAlgorithm.isEmpty ? '-' : _lastAlgorithm.replaceAll('_', ' '),
                            icon: Icons.auto_awesome,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        Expanded(
                          child: _buildPerformanceMetric(
                            label: 'เวลา (ไมโครวินาที)',
                            value: _lastExecutionTime == 0 ? '-' : '${_lastExecutionTime.toString()} μs',
                            icon: Icons.speed,
                            color: AppTheme.accentColor,
                          ),
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        Expanded(
                          child: _buildPerformanceMetric(
                            label: 'ข้อมูล (รายการ)',
                            value: _sortData.isEmpty ? '-' : '${(_sortData.length / 1000).toStringAsFixed(1)}K',
                            icon: Icons.dataset,
                            color: AppTheme.warningColor,
                          ),
                        ),
                        Expanded(
                          child: _buildPerformanceMetric(
                            label: 'ความเร็ว (ล้าน/วินาที)',
                            value: _throughput == 0 ? '-' : '${(_throughput / 1000000).toStringAsFixed(2)}M',
                            icon: Icons.trending_up,
                            color: AppTheme.successColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Status with animated indicator
                    _buildGlassCard(
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _isRunning
                                  ? AppTheme.accentColor
                                  : _demoStatus.contains('สำเร็จ')
                                  ? AppTheme.successColor
                                  : _demoStatus.contains('ข้อผิดพลาด')
                                  ? AppTheme.errorColor
                                  : AppTheme.accentColor,
                              shape: BoxShape.circle,
                              boxShadow: _isRunning
                                  ? [BoxShadow(color: AppTheme.accentColor.withOpacity(0.6), blurRadius: 8, spreadRadius: 2)]
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (_isRunning)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentColor)),
                            )
                          else
                            Icon(
                              _demoStatus.contains('สำเร็จ')
                                  ? Icons.check_circle
                                  : _demoStatus.contains('ข้อผิดพลาด')
                                  ? Icons.error
                                  : Icons.info,
                              color: _demoStatus.contains('สำเร็จ')
                                  ? AppTheme.successColor
                                  : _demoStatus.contains('ข้อผิดพลาด')
                                  ? AppTheme.errorColor
                                  : AppTheme.accentColor,
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('สถานะระบบ', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.7))),
                                Text(_demoStatus, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Demo Controls
                    Text('สาธิตอัลกอริทึม', style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 16),

                    _buildAlgorithmDemo(
                      title: 'ข้อมูลเล็ก (100 รายการ)',
                      description: 'ทดสอบการเลือก Insertion Sort อัตโนมัติ',
                      onTap: () => _demonstrateAlgoMate(100),
                      icon: Icons.scatter_plot,
                      gradientColors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                    ),

                    _buildAlgorithmDemo(
                      title: 'ข้อมูลกลาง (5,000 รายการ)',
                      description: 'ทดสอบการเลือก Merge Sort อัตโนมัติ',
                      onTap: () => _demonstrateAlgoMate(5000),
                      icon: Icons.analytics,
                      gradientColors: [AppTheme.accentColor, AppTheme.primaryColor],
                    ),

                    _buildAlgorithmDemo(
                      title: 'ข้อมูลใหญ่ (100,000 รายการ)',
                      description: 'ทดสอบ Parallel Algorithm และ Multi-core',
                      onTap: () => _demonstrateAlgoMate(100000),
                      icon: Icons.memory,
                      gradientColors: [AppTheme.successColor, AppTheme.accentColor],
                    ),

                    _buildAlgorithmDemo(
                      title: 'Big Data (1,000,000 รายการ)',
                      description: 'ทดสอบประสิทธิภาพสูงสุด Enterprise-grade',
                      onTap: () => _demonstrateAlgoMate(1000000),
                      icon: Icons.rocket_launch,
                      gradientColors: [AppTheme.warningColor, AppTheme.errorColor],
                    ),

                    _buildAlgorithmDemo(
                      title: 'Custom Objects Demo',
                      description: 'สาธิต Person, Product และ Generic Algorithms',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CustomObjectsDemo())),
                      icon: Icons.architecture,
                      gradientColors: [AppTheme.secondaryColor, AppTheme.accentColor],
                    ),

                    _buildAlgorithmDemo(
                      title: 'Performance Monitor ⭐',
                      description: 'ตรวจสอบประสิทธิภาพแบบเรียลไทม์ พร้อมเลือกหน่วยเวลาได้',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PerformanceMonitoringPage())),
                      icon: Icons.analytics,
                      gradientColors: [AppTheme.errorColor, AppTheme.warningColor],
                    ),

                    const SizedBox(height: 24),

                    // Features
                    _buildGlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('คุณสมบัติเด่น', style: Theme.of(context).textTheme.displaySmall),
                          const SizedBox(height: 16),
                          _buildFeatureItem('🧠 AI Algorithm Selection', 'เลือกอัลกอริทึมที่เหมาะสมอัตโนมัติ'),
                          _buildFeatureItem('⚡ Multi-core Processing', 'ใช้ประโยชน์จาก CPU หลายคอร์'),
                          _buildFeatureItem('📊 Real-time Analytics', 'วิเคราะห์ประสิทธิภาพแบบเรียลไทม์'),
                          _buildFeatureItem('🔧 Custom Objects Support', 'รองรับวัตถุที่กำหนดเองทุกประเภท'),
                          _buildFeatureItem('🌐 Web Compatible', 'ทำงานได้ทั้งมือถือ เดสก์ท็อป และเว็บ'),
                          _buildFeatureItem('🛡️ Production Ready', 'พร้อมใช้งานระดับ Enterprise'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.split(' ')[0], style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.substring(title.indexOf(' ') + 1),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(description, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:algomate/algomate.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:demo_algomate/presentation/theme/app_theme.dart';

enum TimeUnit {
  seconds('s', 'วินาที', 1000000),
  milliseconds('ms', 'มิลลิวินาที', 1000),
  microseconds('μs', 'ไมโครวินาที', 1),
  nanoseconds('ns', 'นาโนวินาที', 0.001);

  const TimeUnit(this.symbol, this.displayName, this.divisor);

  final String symbol;
  final String displayName;
  final double divisor;

  String formatTime(int microseconds) {
    final value = microseconds / divisor;
    if (this == TimeUnit.seconds) {
      return value.toStringAsFixed(6);
    } else if (this == TimeUnit.milliseconds) {
      return value.toStringAsFixed(3);
    } else if (this == TimeUnit.nanoseconds) {
      return (value * 1000).toStringAsFixed(0);
    } else {
      return value.toStringAsFixed(0);
    }
  }
}

enum AlgorithmChoice {
  auto('อัตโนมัติ', 'AlgoMate เลือกเอง', 'auto_selection', Icons.psychology),
  insertionSort('Insertion Sort', 'O(n²) - เหมาะสำหรับข้อมูลเล็ก', 'insertion_sort', Icons.arrow_forward),
  mergeSort('Merge Sort', 'O(n log n) - เสถียรและได้ผลดี', 'merge_sort', Icons.merge),
  quickSort('Quick Sort', 'O(n log n) - เร็วสำหรับข้อมูลสุ่ม', 'quick_sort', Icons.speed),
  heapSort('Heap Sort', 'O(n log n) - ประสิทธิภาพสม่ำเสมอ', 'heap_sort', Icons.trending_up),
  binaryInsertionSort('Binary Insertion', 'O(n²) - ปรับปรุง Insertion', 'binary_insertion_sort', Icons.search);

  const AlgorithmChoice(this.displayName, this.description, this.algorithmKey, this.icon);

  final String displayName;
  final String description;
  final String algorithmKey;
  final IconData icon;
}

class PerformanceMonitoringPage extends StatefulWidget {
  const PerformanceMonitoringPage({super.key});

  @override
  State<PerformanceMonitoringPage> createState() => _PerformanceMonitoringPageState();
}

class _PerformanceMonitoringPageState extends State<PerformanceMonitoringPage> with TickerProviderStateMixin {
  late AlgoSelectorFacade _selector;
  late AnimationController _chartAnimationController;
  late AnimationController _pulseController;
  late Animation<double> _chartAnimation;
  late Animation<double> _pulseAnimation;

  List<PerformanceResult> _performanceHistory = [];
  bool _isMonitoring = false;
  Timer? _monitoringTimer;
  TimeUnit _selectedTimeUnit = TimeUnit.microseconds;
  AlgorithmChoice _selectedAlgorithm = AlgorithmChoice.auto;

  // Real-time metrics
  double _currentThroughput = 0;
  String _currentAlgorithm = '';
  int _totalTests = 0;
  double _averageExecutionTime = 0;
  int _currentDataSize = 0;

  @override
  void initState() {
    super.initState();
    _selector = AlgoSelectorFacade.development();

    _chartAnimationController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);

    _pulseController = AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);

    _chartAnimation = CurvedAnimation(parent: _chartAnimationController, curve: Curves.elasticOut);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _chartAnimationController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _chartAnimationController.dispose();
    _pulseController.dispose();
    _monitoringTimer?.cancel();
    super.dispose();
  }

  void _startRealTimeMonitoring() {
    setState(() {
      _isMonitoring = true;
      _performanceHistory.clear();
    });

    _monitoringTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      await _runPerformanceTest();
    });
  }

  void _stopMonitoring() {
    setState(() {
      _isMonitoring = false;
    });
    _monitoringTimer?.cancel();
  }

  Future<void> _runPerformanceTest() async {
    final random = math.Random();
    final dataSize = 1000 + random.nextInt(9000); // 1K-10K elements
    final testData = List.generate(dataSize, (index) => random.nextInt(dataSize * 2));

    final stopwatch = Stopwatch()..start();

    // Create hint based on selected algorithm
    final hint = _createHintForSelectedAlgorithm(dataSize);

    final result = _selector.sort(input: testData, hint: hint);

    stopwatch.stop();

    result.fold(
      (success) {
        final throughput = (dataSize / stopwatch.elapsedMicroseconds * 1000000);

        setState(() {
          _currentThroughput = throughput;
          _currentAlgorithm = success.selectedStrategy.name;
          _totalTests++;
          _currentDataSize = dataSize;

          final perfResult = PerformanceResult(
            dataSize: dataSize,
            algorithm: success.selectedStrategy.name,
            executionTime: stopwatch.elapsedMicroseconds,
            throughput: throughput,
            timestamp: DateTime.now(),
          );

          _performanceHistory.add(perfResult);
          if (_performanceHistory.length > 20) {
            _performanceHistory.removeAt(0);
          }

          _averageExecutionTime = _performanceHistory.map((e) => e.executionTime).reduce((a, b) => a + b) / _performanceHistory.length;
        });
      },
      (failure) {
        print('Performance test failed: ${failure.message}');
      },
    );
  }

  SelectorHint _createHintForSelectedAlgorithm(int dataSize) {
    switch (_selectedAlgorithm) {
      case AlgorithmChoice.auto:
        return SelectorHint(n: dataSize);
      case AlgorithmChoice.insertionSort:
        return SelectorHint(n: dataSize < 100 ? dataSize : 50); // Force small size for insertion
      case AlgorithmChoice.mergeSort:
        return SelectorHint(n: dataSize > 1000 ? dataSize : 1000); // Force larger size for merge
      case AlgorithmChoice.quickSort:
        return SelectorHint(n: dataSize);
      case AlgorithmChoice.heapSort:
        return SelectorHint(n: dataSize);
      case AlgorithmChoice.binaryInsertionSort:
        return SelectorHint(n: dataSize < 200 ? dataSize : 100); // Optimal for binary insertion
    }
  }

  Widget _buildAlgorithmSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.science, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text('เลือกอัลกอริทึม', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AlgorithmChoice.values.map((algorithm) {
                final isSelected = _selectedAlgorithm == algorithm;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedAlgorithm = algorithm;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppTheme.primaryGradient : null,
                        color: isSelected ? null : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? AppTheme.primaryColor : AppTheme.glassBorder, width: 1),
                        boxShadow: isSelected
                            ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(algorithm.icon, color: isSelected ? Colors.white : AppTheme.accentColor, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                algorithm.displayName,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: isSelected ? Colors.white : AppTheme.accentColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            algorithm.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isSelected ? Colors.white.withOpacity(0.9) : Colors.white.withOpacity(0.7),
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeUnitSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule, color: AppTheme.accentColor, size: 20),
              const SizedBox(width: 8),
              Text('หน่วยเวลา', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TimeUnit.values.map((unit) {
              final isSelected = _selectedTimeUnit == unit;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTimeUnit = unit;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isSelected ? AppTheme.primaryColor : AppTheme.glassBorder, width: 1),
                    boxShadow: isSelected
                        ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        unit.symbol,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: isSelected ? Colors.white : AppTheme.accentColor, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        unit.displayName,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: isSelected ? Colors.white.withOpacity(0.9) : Colors.white.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Animation<double> animation,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.glassDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              return Transform.scale(scale: _isMonitoring ? 1.0 + (_pulseAnimation.value - 1.0) * 0.08 : 1.0, child: child);
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 24),
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.8)),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: color, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 2),
          Flexible(
            child: Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.6), fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceChart() {
    if (_performanceHistory.isEmpty) {
      return Container(
        height: 200,
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.glassDecoration,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.analytics_outlined, size: 48, color: Colors.white.withOpacity(0.5)),
              const SizedBox(height: 16),
              Text(
                'เริ่มการตรวจสอบเพื่อดูกราฟประสิทธิภาพ',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white.withOpacity(0.7)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final maxThroughput = _performanceHistory.map((e) => e.throughput).reduce(math.max);

    return AnimatedBuilder(
      animation: _chartAnimation,
      builder: (context, child) {
        return Container(
          height: 200,
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ประสิทธิภาพเรียลไทม์', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: CustomPaint(
                  size: const Size(double.infinity, double.infinity),
                  painter: PerformanceChartPainter(data: _performanceHistory, maxThroughput: maxThroughput, animationValue: _chartAnimation.value),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlgorithmDistribution() {
    if (_performanceHistory.isEmpty) return const SizedBox.shrink();

    final algorithmCounts = <String, int>{};
    for (final result in _performanceHistory) {
      algorithmCounts[result.algorithm] = (algorithmCounts[result.algorithm] ?? 0) + 1;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('การกระจายอัลกอริทึม', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...algorithmCounts.entries.map((entry) {
            final percentage = (entry.value / _performanceHistory.length * 100);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(entry.key.replaceAll('_', ' '), style: Theme.of(context).textTheme.bodyMedium),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.accentColor, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(_getAlgorithmColor(entry.key)),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildDataSizeStatistics() {
    if (_performanceHistory.isEmpty) return const SizedBox.shrink();

    final dataSizes = _performanceHistory.map((e) => e.dataSize).toList();
    final minDataSize = dataSizes.reduce(math.min);
    final maxDataSize = dataSizes.reduce(math.max);
    final avgDataSize = dataSizes.reduce((a, b) => a + b) / dataSizes.length;

    // Group by data size ranges
    final sizeRanges = <String, int>{};
    for (final size in dataSizes) {
      if (size < 2000) {
        sizeRanges['< 2K'] = (sizeRanges['< 2K'] ?? 0) + 1;
      } else if (size < 5000) {
        sizeRanges['2K-5K'] = (sizeRanges['2K-5K'] ?? 0) + 1;
      } else if (size < 8000) {
        sizeRanges['5K-8K'] = (sizeRanges['5K-8K'] ?? 0) + 1;
      } else {
        sizeRanges['≥ 8K'] = (sizeRanges['≥ 8K'] ?? 0) + 1;
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart, color: AppTheme.warningColor, size: 24),
              const SizedBox(width: 8),
              Text('สถิติขนาดข้อมูล', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),

          // Summary stats
          Row(
            children: [
              Expanded(child: _buildStatItem('ขั้นต่ำ', '${(minDataSize / 1000).toStringAsFixed(1)}K', AppTheme.successColor)),
              Expanded(child: _buildStatItem('เฉลี่ย', '${(avgDataSize / 1000).toStringAsFixed(1)}K', AppTheme.accentColor)),
              Expanded(child: _buildStatItem('สูงสุด', '${(maxDataSize / 1000).toStringAsFixed(1)}K', AppTheme.errorColor)),
            ],
          ),

          const SizedBox(height: 16),

          // Size distribution
          Text('การกระจายขนาดข้อมูล', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),

          ...sizeRanges.entries.map((entry) {
            final percentage = (entry.value / _performanceHistory.length * 100);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${entry.key} elements', style: Theme.of(context).textTheme.bodyMedium),
                      Text(
                        '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.warningColor, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(_getSizeRangeColor(entry.key)),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.8))),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Color _getSizeRangeColor(String range) {
    switch (range) {
      case '< 2K':
        return AppTheme.successColor;
      case '2K-5K':
        return AppTheme.accentColor;
      case '5K-8K':
        return AppTheme.warningColor;
      case '≥ 8K':
        return AppTheme.errorColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  Color _getAlgorithmColor(String algorithm) {
    switch (algorithm) {
      case 'insertion_sort':
        return AppTheme.primaryColor;
      case 'merge_sort':
        return AppTheme.accentColor;
      case 'binary_insertion_sort':
        return AppTheme.successColor;
      default:
        return AppTheme.warningColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Expanded(child: Text('Performance Monitor', style: Theme.of(context).textTheme.displayMedium)),
                    ElevatedButton.icon(
                      onPressed: _isMonitoring ? _stopMonitoring : _startRealTimeMonitoring,
                      icon: Icon(_isMonitoring ? Icons.stop : Icons.play_arrow),
                      label: Text(_isMonitoring ? 'หยุด' : 'เริ่ม'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isMonitoring ? AppTheme.errorColor : AppTheme.successColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Time Unit Selector
                _buildTimeUnitSelector(),

                const SizedBox(height: 16),

                // Algorithm Selector
                _buildAlgorithmSelector(),

                const SizedBox(height: 24),

                // Real-time metrics
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.0,
                  children: [
                    _buildMetricCard(
                      title: 'ความเร็วปัจจุบัน',
                      value: _currentThroughput > 0 ? '${(_currentThroughput / 1000000).toStringAsFixed(1)}M' : '-',
                      subtitle: 'elements/sec',
                      icon: Icons.speed,
                      color: AppTheme.accentColor,
                      animation: _pulseAnimation,
                    ),
                    _buildMetricCard(
                      title: 'ขนาดข้อมูล',
                      value: _currentDataSize > 0 ? '${(_currentDataSize / 1000).toStringAsFixed(1)}K' : '-',
                      subtitle: 'elements',
                      icon: Icons.storage,
                      color: AppTheme.warningColor,
                      animation: _pulseAnimation,
                    ),
                    _buildMetricCard(
                      title: 'อัลกอริทึมที่ใช้',
                      value: _currentAlgorithm.isEmpty ? '-' : _currentAlgorithm.split('_')[0],
                      subtitle: _selectedAlgorithm.displayName,
                      icon: _selectedAlgorithm.icon,
                      color: AppTheme.primaryColor,
                      animation: _pulseAnimation,
                    ),
                    _buildMetricCard(
                      title: 'ระบบเลือก',
                      value: _selectedAlgorithm.displayName == 'อัตโนมัติ' ? 'AUTO' : 'MANUAL',
                      subtitle: _selectedAlgorithm.displayName,
                      icon: _selectedAlgorithm == AlgorithmChoice.auto ? Icons.psychology : Icons.settings,
                      color: _selectedAlgorithm == AlgorithmChoice.auto ? AppTheme.successColor : AppTheme.warningColor,
                      animation: _pulseAnimation,
                    ),
                    _buildMetricCard(
                      title: 'เวลาเฉลี่ย',
                      value: _averageExecutionTime > 0 ? _selectedTimeUnit.formatTime(_averageExecutionTime.round()) : '-',
                      subtitle: _selectedTimeUnit.symbol,
                      icon: Icons.timer,
                      color: AppTheme.errorColor,
                      animation: _pulseAnimation,
                    ),
                    _buildMetricCard(
                      title: 'เวลาล่าสุด',
                      value: _performanceHistory.isNotEmpty ? _selectedTimeUnit.formatTime(_performanceHistory.last.executionTime) : '-',
                      subtitle: '${_totalTests} tests',
                      icon: Icons.schedule,
                      color: AppTheme.secondaryColor,
                      animation: _pulseAnimation,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Performance chart
                _buildPerformanceChart(),

                const SizedBox(height: 24),

                // Algorithm distribution
                _buildAlgorithmDistribution(),

                const SizedBox(height: 24),

                // Data Size Statistics
                _buildDataSizeStatistics(),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PerformanceResult {
  final int dataSize;
  final String algorithm;
  final int executionTime;
  final double throughput;
  final DateTime timestamp;

  PerformanceResult({
    required this.dataSize,
    required this.algorithm,
    required this.executionTime,
    required this.throughput,
    required this.timestamp,
  });
}

class PerformanceChartPainter extends CustomPainter {
  final List<PerformanceResult> data;
  final double maxThroughput;
  final double animationValue;

  PerformanceChartPainter({required this.data, required this.maxThroughput, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || maxThroughput == 0 || size.width.isNaN || size.height.isNaN) return;

    final paint = Paint()
      ..color = AppTheme.accentColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = AppTheme.accentColor.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final stepX = data.length > 1 ? size.width / (data.length - 1) : 0.0;
    final visibleDataCount = (data.length * animationValue).ceil();

    for (int i = 0; i < visibleDataCount && i < data.length; i++) {
      final x = (i * stepX).toDouble();
      double y = size.height;
      if (maxThroughput > 0) {
        y = size.height - (data[i].throughput / maxThroughput * size.height);
        if (y.isNaN || y.isInfinite) y = size.height;
      }

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    if (visibleDataCount > 0 && data.length > 1) {
      fillPath.lineTo(((visibleDataCount - 1) * stepX).toDouble(), size.height);
      fillPath.close();

      canvas.drawPath(fillPath, fillPaint);
      canvas.drawPath(path, paint);

      // Draw points
      for (int i = 0; i < visibleDataCount && i < data.length; i++) {
        final x = (i * stepX).toDouble();
        double y = size.height;
        if (maxThroughput > 0) {
          y = size.height - (data[i].throughput / maxThroughput * size.height);
          if (y.isNaN || y.isInfinite) y = size.height;
        }
        canvas.drawCircle(Offset(x, y), 4.0, Paint()..color = AppTheme.accentColor);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

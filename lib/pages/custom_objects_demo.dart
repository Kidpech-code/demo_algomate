import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:demo_algomate/presentation/theme/app_theme.dart';

class Person implements Comparable<Person> {
  const Person(this.name, this.age, this.department, this.salary);

  final String name;
  final int age;
  final String department;
  final double salary;

  @override
  int compareTo(Person other) {
    // Primary sort: salary (descending), secondary sort: age (ascending)
    final salaryComparison = other.salary.compareTo(salary);
    return salaryComparison != 0 ? salaryComparison : age.compareTo(other.age);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Person && other.name == name && other.age == age && other.department == department && other.salary == salary);

  @override
  int get hashCode => Object.hash(name, age, department, salary);

  @override
  String toString() => 'Person(name: $name, age: $age, dept: $department, salary: \$${salary.toStringAsFixed(0)})';
}

class Product implements Comparable<Product> {
  const Product(this.id, this.name, this.price, this.category, this.rating);

  final int id;
  final String name;
  final double price;
  final String category;
  final double rating;

  @override
  int compareTo(Product other) {
    // Primary sort: rating (descending), secondary: price (ascending)
    final ratingComparison = other.rating.compareTo(rating);
    return ratingComparison != 0 ? ratingComparison : price.compareTo(other.price);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product && other.id == id && other.name == name && other.price == price && other.category == category && other.rating == rating);

  @override
  int get hashCode => Object.hash(id, name, price, category, rating);

  @override
  String toString() => 'Product(id: $id, name: $name, price: \$${price.toStringAsFixed(2)}, rating: ${rating.toStringAsFixed(1)})';
}

class CustomObjectsDemo extends StatefulWidget {
  const CustomObjectsDemo({super.key});

  @override
  State<CustomObjectsDemo> createState() => _CustomObjectsDemoState();
}

class _CustomObjectsDemoState extends State<CustomObjectsDemo> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  // Demo data
  List<Person> _people = [];
  List<Product> _products = [];

  // Performance metrics
  String _lastAlgorithm = '';
  int _lastExecutionTime = 0;
  int _throughput = 0;
  bool _isRunning = false;
  String _demoStatus = 'พร้อมสำหรับการสาธิต Custom Objects';

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);

    _animation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);

    _animationController.forward();
    _generateDemoData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _generateDemoData() {
    final random = math.Random();

    // Generate people data
    final names = ['Alice', 'Bob', 'Carol', 'David', 'Emma', 'Frank', 'Grace', 'Henry', 'Iris', 'Jack'];
    final departments = ['Engineering', 'Marketing', 'Sales', 'HR', 'Finance'];

    _people = List.generate(
      50,
      (index) => Person(
        names[random.nextInt(names.length)],
        20 + random.nextInt(40), // Age 20-60
        departments[random.nextInt(departments.length)],
        (30000 + random.nextDouble() * 120000).round().toDouble(), // Salary 30k-150k
      ),
    );

    // Generate products data
    final productNames = ['Laptop', 'Phone', 'Tablet', 'Watch', 'Headphones', 'Mouse', 'Keyboard', 'Monitor'];
    final categories = ['Electronics', 'Accessories', 'Computing', 'Mobile'];

    _products = List.generate(
      100,
      (index) => Product(
        1000 + index,
        productNames[random.nextInt(productNames.length)],
        (50 + random.nextDouble() * 2000).roundToDouble(), // Price 50-2050
        categories[random.nextInt(categories.length)],
        (1.0 + random.nextDouble() * 4.0), // Rating 1.0-5.0
      ),
    );
  }

  Future<void> _demonstratePersonSorting() async {
    setState(() {
      _isRunning = true;
      _demoStatus = 'กำลังเรียงลำดับพนักงาน ${_people.length} คน...';
    });

    try {
      final stopwatch = Stopwatch()..start();

      // Use Dart's built-in sort which will call our compareTo method
      final sortedPeople = List<Person>.from(_people);
      sortedPeople.sort();

      stopwatch.stop();

      setState(() {
        _people = sortedPeople;
        _lastAlgorithm = 'Generic Sort (Custom Comparable)';
        _lastExecutionTime = stopwatch.elapsedMicroseconds;
        _throughput = (_people.length / _lastExecutionTime * 1000000).round();
        _demoStatus = 'สำเร็จ! เรียงตามเงินเดือน (สูง→ต่ำ) แล้วอายุ (น้อย→มาก)';
        _isRunning = false;
      });
    } catch (e) {
      setState(() {
        _demoStatus = 'เกิดข้อผิดพลาด: $e';
        _isRunning = false;
      });
    }
  }

  Future<void> _demonstrateProductSorting() async {
    setState(() {
      _isRunning = true;
      _demoStatus = 'กำลังเรียงลำดับสินค้า ${_products.length} รายการ...';
    });

    try {
      final stopwatch = Stopwatch()..start();

      // Use Dart's built-in sort
      final sortedProducts = List<Product>.from(_products);
      sortedProducts.sort();

      stopwatch.stop();

      setState(() {
        _products = sortedProducts;
        _lastAlgorithm = 'Generic Sort (Custom Comparable)';
        _lastExecutionTime = stopwatch.elapsedMicroseconds;
        _throughput = (_products.length / _lastExecutionTime * 1000000).round();
        _demoStatus = 'สำเร็จ! เรียงตามเรตติ้ง (สูง→ต่ำ) แล้วราคา (ต่ำ→สูง)';
        _isRunning = false;
      });
    } catch (e) {
      setState(() {
        _demoStatus = 'เกิดข้อผิดพลาด: $e';
        _isRunning = false;
      });
    }
  }

  Widget _buildCustomObjectCard({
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

  Widget _buildGlassCard({required Widget child, EdgeInsetsGeometry? padding, EdgeInsetsGeometry? margin}) {
    return Container(
      margin: margin ?? const EdgeInsets.all(8),
      padding: padding ?? const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration,
      child: child,
    );
  }

  Widget _buildDataPreview<T>(List<T> data, String title) {
    return _buildGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: math.min(data.length, 5),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    data[index].toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontFamily: 'monospace', color: AppTheme.accentColor),
                  ),
                );
              },
            ),
          ),
          if (data.length > 5)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '... และอีก ${data.length - 5} รายการ',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.7)),
              ),
            ),
        ],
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
              opacity: _animation,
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
                      Expanded(child: Text('Custom Objects Demo', style: Theme.of(context).textTheme.displayMedium)),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'สาธิตการใช้งาน AlgoMate กับ Custom Objects',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.accentColor),
                  ),

                  const SizedBox(height: 24),

                  // Performance Status
                  _buildGlassCard(
                    child: Row(
                      children: [
                        if (_isRunning)
                          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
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
                              Text(_demoStatus, style: Theme.of(context).textTheme.bodyLarge),
                              if (_lastExecutionTime > 0)
                                Text(
                                  'Algorithm: $_lastAlgorithm | Time: ${_lastExecutionTime}μs | Throughput: ${_throughput.toStringAsFixed(0)} items/sec',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.7)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Custom Object Demos
                  _buildCustomObjectCard(
                    title: 'Employee Sorting (Person Objects)',
                    description: 'เรียงลำดับพนักงานตามเงินเดือนและอายุ',
                    onTap: _demonstratePersonSorting,
                    icon: Icons.people,
                    gradientColors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                  ),

                  _buildCustomObjectCard(
                    title: 'Product Sorting (Product Objects)',
                    description: 'เรียงลำดับสินค้าตามเรตติ้งและราคา',
                    onTap: _demonstrateProductSorting,
                    icon: Icons.inventory,
                    gradientColors: [AppTheme.successColor, AppTheme.accentColor],
                  ),

                  const SizedBox(height: 24),

                  // Data Preview
                  Text('ตัวอย่างข้อมูล', style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: 16),

                  _buildDataPreview(_people, 'Employee Data (${_people.length} คน)'),
                  const SizedBox(height: 16),
                  _buildDataPreview(_products, 'Product Data (${_products.length} รายการ)'),

                  const SizedBox(height: 24),

                  // Technical Details
                  _buildGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('เทคนิคการใช้งาน', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildTechDetail('1. Implement Comparable<T>', 'คลาสต้องใช้ Comparable<T> interface และกำหนด compareTo method'),
                        _buildTechDetail('2. Multi-criteria Sorting', 'สามารถเรียงตามเกณฑ์หลายตัวได้ เช่น เงินเดือน แล้วอายุ'),
                        _buildTechDetail('3. Type Safety', 'Generic algorithms รับประกันความปลอดภัยของประเภทข้อมูล'),
                        _buildTechDetail('4. Performance', 'ประสิทธิภาพเดียวกับ built-in algorithms ของ Dart'),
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
    );
  }

  Widget _buildTechDetail(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(color: AppTheme.accentColor, borderRadius: BorderRadius.circular(4)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text(description, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

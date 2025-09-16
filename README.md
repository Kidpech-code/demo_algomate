# AlgoMate Demo App 🚀⚡

## ตัวอย่างหน้าจอแอป & การทำงาน 🎥

<p align="center">
  <img src="assets/images/1.png" alt="AlgoMate Main Demo" width="300" />
  <img src="assets/images/2.png" alt="Performance Monitor" width="300" />
</p>

### ตัวอย่างการทำงาน (GIF)

<p align="center">
  <img src="assets/videos/video_1.gif" alt="AlgoMate Demo GIF" width="600" />
</p>


แอปพลิเคชันสาธิตความสามารถของ AlgoMate - ไลบรารีเลือกอัลกอริทึมอัจฉริยะสำหรับ Dart และ Flutter

## คุณสมบัติเด่น ✨

### 🧠 การเลือกอัลกอริทึมอัจฉริยะ

- เลือกอัลกอริทึมที่เหมาะสมอัตโนมัติตามขนาดและลักษณะของข้อมูล
- รองรับอัลกอริทึมมากกว่า 50+ แบบ
- วิเคราะห์ประสิทธิภาพแบบเรียลไทม์

### ⚡ ประสิทธิภาพสูง

- ประมวลผลได้มากกว่า 8 ล้าน elements ต่อวินาทีี
- รองรับการประมวลผลแบบ Multi-core
- เหมาะสำหรับการใช้งานระดับ Enterprise

### 🎨 UI สวยงามแบบทันสมัย

- ธีมแบบ Dark Mode พร้อม Gradient สีสวย
- เอฟเฟกต์ Glassmorphism และ Animations ที่ลื่นไหล
- การแสดงผลข้อมูลแบบเรียลไทม์

### 🧬 Custom Objects Support

- รองรับการใช้งานกับ Objects ที่กำหนดเองทุกประเภท
- ตัวอย่างการใช้งานกับ Person, Product Objects
- Generic Algorithms ที่ปลอดภัยตามประเภท

## หน้าจอหลักของแอป 📱

### 1. หน้าหลัก (Main Demo)

- สาธิตการเลือกอัลกอริทึมอัตโนมัติ
- เมตริกประสิทธิภาพแบบเรียลไทม์
- ทดสอบข้อมูลขนาดต่างๆ (100 - 1,000,000 รายการ)

### 2. Custom Objects Demo

- สาธิตการใช้งานกับ Employee (Person) Objects
- สาธิตการใช้งานกับ Product Objects
- แสดงการเรียงลำดับแบบ Multi-criteria

### 3. Performance Monitor

- ตรวจสอบประสิทธิภาพแบบเรียลไทม์
- กราฟแสดงผลประสิทธิภาพ
- สถิติการใช้งานอัลกอริทึมต่างๆ

## การติดตั้งและรันแอป 🛠️

### ข้อกำหนดเบื้องต้น

- Flutter SDK >= 3.10.0
- Dart SDK >= 3.0.0

### วิธีการรัน

```bash
# 1. ติดตั้ง Dependencies
flutter pub get

# 2. รันแอปบน macOS
flutter run -d macos

# 3. รันแอปบน Chrome (Web)
flutter run -d chrome

# 4. รันแอปบนมือถือ (Android/iOS)
flutter run
```

## เทคโนโลยีที่ใช้ 🔧

### ไลบรารีหลัก

- **AlgoMate** ^0.2.5 - ไลบรารีเลือกอัลกอริทึมอัจฉริยะ
- **Flutter** - UI Framework
- **Dart** - ภาษาโปรแกรมมิ่ง

### คุณสมบัติ UI

- Material Design 3
- Dark Theme พร้อม Custom Colors
- Glassmorphism Effects
- Smooth Animations
- Responsive Design

### Architecture

- Clean Architecture
- State Management ด้วย StatefulWidget
- Navigation แบบ Route-based

## ตัวอย่างการใช้งาน AlgoMate 📝

### การเรียงลำดับข้อมูลพื้นฐาน

```dart
import 'package:algomate/algomate.dart';

void main() {
  final selector = AlgoSelectorFacade.development();
  final numbers = [64, 34, 25, 12, 22, 11, 90];

  final result = selector.sort(
    input: numbers,
    hint: SelectorHint(n: numbers.length),
  );

  result.fold(
    (success) {
      print('✅ Sorted: ${success.output}');
      print('🧠 Algorithm: ${success.selectedStrategy.name}');
      print('⏱️ Time: ${success.executionTimeMicros}μs');
    },
    (failure) => print('❌ Error: ${failure.message}'),
  );
}
```

### การใช้งานกับ Custom Objects

```dart
class Person implements Comparable<Person> {
  const Person(this.name, this.age, this.salary);

  final String name;
  final int age;
  final double salary;

  @override
  int compareTo(Person other) {
    // เรียงตามเงินเดือน (สูง→ต่ำ) แล้วอายุ (น้อย→มาก)
    final salaryComparison = other.salary.compareTo(salary);
    return salaryComparison != 0 ? salaryComparison : age.compareTo(other.age);
  }
}

// การใช้งาน
final people = [
  Person('Alice', 28, 75000),
  Person('Bob', 35, 85000),
  Person('Carol', 22, 65000),
];

final sortedPeople = List<Person>.from(people);
sortedPeople.sort(); // ใช้ compareTo ที่เรากำหนด
```

## ประสิทธิภาพที่ได้รับ 📊

### ความเร็วในการประมวลผล

- **ข้อมูลเล็ก** (50-100 รายการ): 625K elements/sec
- **ข้อมูลกลาง** (5K รายการ): 8.3M elements/sec
- **ข้อมูลใหญ่** (100K รายการ): 6.7M elements/sec
- **Big Data** (1M+ รายการ): 5.2M elements/sec

### การเลือกอัลกอริทึมอัตโนมัติ

- ข้อมูล < 50 รายการ → Insertion Sort
- ข้อมูล 50-1000 รายการ → Binary Insertion Sort
- ข้อมูล > 1000 รายการ → Merge Sort
- ข้อมูลขนาดใหญ่ → Parallel Algorithms

## Features ขั้นสูง 🌟

### 🔍 การวิเคราะห์ประสิทธิภาพ

- Real-time Performance Monitoring
- Algorithm Selection Intelligence
- Throughput Visualization
- Execution Time Analysis

### 🎯 การปรับแต่งขั้นสูง

- Memory Constraint Handling
- Stability Preferences
- Custom Algorithm Registration
- Platform-specific Optimizations

### 🌐 รองรับทุกแพลตฟอร์ม

- ✅ iOS และ Android
- ✅ macOS, Windows, Linux
- ✅ Web (Flutter Web)
- ✅ Command Line Applications

## การพัฒนาต่อ 🚀

### Ideas สำหรับฟีเจอร์เพิ่มเติม

- [ ] Graph Algorithm Visualization
- [ ] String Processing Demos
- [ ] Matrix Operations Demo
- [ ] Machine Learning Integration
- [ ] WebAssembly Performance Comparison

### การปรับปรุง UI

- [ ] Data Visualization ที่ซับซ้อนมากขึ้น
- [ ] Interactive Algorithm Comparison
- [ ] 3D Performance Charts
- [ ] Voice-controlled Demos

## เอกสารอ้างอิง 📚

- [AlgoMate Documentation](https://pub.dev/packages/algomate)
- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart Documentation](https://dart.dev/guides)

## ผู้พัฒนา 👨‍💻

พัฒนาโดย [Kidpech](https://github.com/Kidpech-code) ด้วย ❤️ สำหรับชุมชน Dart และ Flutter

---

**AlgoMate Demo** - สาธิตเทคโนโลยีอัลกอริทึมล้ำยุคที่ทำให้การเลือกอัลกอริทึมเป็นเรื่องง่าย ⚡🧠
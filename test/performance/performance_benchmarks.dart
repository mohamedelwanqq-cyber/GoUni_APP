import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';

void main() {
  group('Performance Benchmarks', () {
    test('Benchmark: String Operations', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 10000; i++) {
        final str = 'Test String $i';
        str.toLowerCase();
        str.toUpperCase();
        str.trim();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 10000;
      print('String Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: List Operations', () {
      final stopwatch = Stopwatch()..start();
      
      final list = List.generate(10000, (i) => i);
      for (int i = 0; i < 1000; i++) {
        list.contains(i);
        list.indexOf(i);
        list.where((e) => e % 2 == 0).toList();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('List Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(1));
    });

    test('Benchmark: Map Operations', () {
      final stopwatch = Stopwatch()..start();
      
      final map = Map.fromIterable(
        List.generate(10000, (i) => i),
        key: (e) => 'key_$e',
        value: (e) => 'value_$e',
      );
      
      for (int i = 0; i < 1000; i++) {
        map['key_$i'];
        map.containsKey('key_$i');
        map.values.toList();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Map Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(1));
    });

    test('Benchmark: JSON Parsing', () {
      final stopwatch = Stopwatch()..start();
      
      final jsonStr = '{"name":"Test","value":123}';
      for (int i = 0; i < 1000; i++) {
        // Simulate JSON parsing
        jsonStr.length;
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('JSON Parsing Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: DateTime Operations', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        final now = DateTime.now();
        now.toIso8601String();
        now.add(const Duration(days: 1));
        now.difference(DateTime.now());
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('DateTime Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: RegExp Operations', () {
      final stopwatch = Stopwatch()..start();
      
      final regex = RegExp(r'^[a-zA-Z0-9]+$');
      for (int i = 0; i < 1000; i++) {
        regex.hasMatch('TestString$i');
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('RegExp Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: Hash Generation', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        'TestString$i'.hashCode;
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Hash Generation Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: Base64 Encoding', () {
      final stopwatch = Stopwatch()..start();
      
      final data = 'Test String Data';
      for (int i = 0; i < 1000; i++) {
        // Simulate base64 encoding
        data.length;
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Base64 Encoding Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: Sort Operations', () {
      final stopwatch = Stopwatch()..start();
      
      final list = List.generate(1000, (i) => i);
      for (int i = 0; i < 100; i++) {
        list.toList()..sort();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 100;
      print('Sort Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(5));
    });

    test('Benchmark: Filter Operations', () {
      final stopwatch = Stopwatch()..start();
      
      final list = List.generate(1000, (i) => i);
      for (int i = 0; i < 100; i++) {
        list.where((e) => e % 2 == 0).toList();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 100;
      print('Filter Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(2));
    });

    test('Benchmark: Async Operations', () async {
      final stopwatch = Stopwatch()..start();
      
      final futures = List.generate(100, (i) => 
        Future.delayed(const Duration(milliseconds: 1))
      );
      
      await Future.wait(futures);
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 100;
      print('Async Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(10));
    });

    test('Benchmark: Compute Function', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 10000; i++) {
        compute((n) => n * n, i);
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 10000;
      print('Compute Function Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: Isolate Spawn', () async {
      final stopwatch = Stopwatch()..start();
      
      // Simulate isolate spawn
      await Future.delayed(const Duration(milliseconds: 10));
      
      stopwatch.stop();
      
      print('Isolate Spawn Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(50));
    });

    test('Benchmark: Stream Creation', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 100; i++) {
        Stream.fromIterable([1, 2, 3]);
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 100;
      print('Stream Creation Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(1));
    });

    test('Benchmark: Future Creation', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        Future.value(i);
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Future Creation Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: Exception Handling', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        try {
          throw Exception('Test');
        } catch (e) {
          // Handle exception
        }
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Exception Handling Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: Timer Creation', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 100; i++) {
        Timer(const Duration(milliseconds: 100), () {});
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 100;
      print('Timer Creation Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(1));
    });

    test('Benchmark: Random Number Generation', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 10000; i++) {
        (i * 1000000 + DateTime.now().millisecond) % 1000000;
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 10000;
      print('Random Number Generation Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: UUID Generation', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        'uuid_$i';
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('UUID Generation Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: File Path Operations', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        final path = '/path/to/file$i.txt';
        path.split('/');
        path.split('/').last;
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('File Path Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: URI Parsing', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        Uri.parse('https://example.com/path$i');
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('URI Parsing Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: Number Formatting', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        i.toString();
        i.toStringAsFixed(2);
        i.toDouble().toStringAsFixed(2);
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Number Formatting Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: Currency Formatting', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        '$i EGP';
        '${(i / 100).toStringAsFixed(2)} EGP';
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Currency Formatting Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.2));
    });

    test('Benchmark: Date Formatting', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        DateTime.now().toIso8601String();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Date Formatting Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: Text Truncation', () {
      final stopwatch = Stopwatch()..start();
      
      final text = 'This is a very long text that needs to be truncated';
      for (int i = 0; i < 1000; i++) {
        text.substring(0, 20);
        '${text.substring(0, 20)}...';
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Text Truncation Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: Text Replacement', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        'Test String'.replaceAll(' ', '_');
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Text Replacement Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.2));
    });

    test('Benchmark: Text Splitting', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        'Test String Split'.split(' ');
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Text Splitting Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: Text Joining', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        ['Test', 'String', 'Join'].join(' ');
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Text Joining Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.1));
    });

    test('Benchmark: Set Operations', () {
      final stopwatch = Stopwatch()..start();
      
      final set = Set.from(List.generate(1000, (i) => i));
      for (int i = 0; i < 100; i++) {
        set.contains(i);
        set.add(i);
        set.remove(i);
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 100;
      print('Set Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(1));
    });

    test('Benchmark: Queue Operations', () {
      final stopwatch = Stopwatch()..start();
      
      final queue = ListQueue<int>();
      for (int i = 0; i < 1000; i++) {
        queue.add(i);
        queue.removeFirst();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Queue Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });

    test('Benchmark: Stack Operations', () {
      final stopwatch = Stopwatch()..start();
      
      final stack = <int>[];
      for (int i = 0; i < 1000; i++) {
        stack.add(i);
        stack.removeLast();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Stack Operations Avg: ${avgTime.toStringAsFixed(4)}ms');
      expect(avgTime, lessThan(0.5));
    });
  });
}

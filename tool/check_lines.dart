// ignore_for_file: avoid_print
import 'dart:io';

void main() {
  final dir = Directory('lib');
  int violations = 0;
  for (final file in dir.listSync(recursive: true)) {
    if (file is File && file.path.endsWith('.dart')) {
      final lines = file.readAsLinesSync().length;
      if (lines >= 300) {
        print('VIOLATION: ${file.path} has $lines lines (limit is <300)');
        violations++;
      }
    }
  }
  if (violations == 0) {
    print('SUCCESS: All Dart files in lib/ are strictly under 300 lines!');
  } else {
    print('Total violations: $violations');
    exit(1);
  }
}

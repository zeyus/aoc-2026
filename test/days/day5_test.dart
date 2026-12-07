import 'package:test/test.dart';
import 'package:aoc_2026/days/day5.dart';

void main() {
  final String day5TestData = '''
[9] [*9] [/2] [1->9] [oct] [bksp]
''';

  test('calculator reset', () {
    final c = MicroCalculator();
    c.set([1, 2, 3]);
    expect(c.displayedValue, equals([1, 2, 3]));
    c.reset();
    expect(c.displayedValue, equals([0]));
    c.reset();
    expect(c.displayedValue, equals([0]));
  });

  test('calculator set', () {
    final c = MicroCalculator();
    c.set([1, 2, 3]);
    expect(c.displayedValue, equals([1, 2, 3]));
    c.set([4, 5]);
    expect(c.displayedValue, equals([4, 5]));
    c.set([0]);
    expect(c.displayedValue, equals([0]));
  });

  test('decimal to octal conversion', () {
    final c = MicroCalculator();
    final op = OctalOperation();
    c.set([1, 0]);
    op.apply(c);
    expect(c.displayedValue, equals([1, 2]));
  });

  test('backspace operation', () {
    final c = MicroCalculator();
    final op = BackSpaceOperation();
    c.set([1, 2, 3]);
    op.apply(c);
    expect(c.displayedValue, equals([1, 2]));
    op.apply(c);
    expect(c.displayedValue, equals([1]));
    op.apply(c);
    expect(c.displayedValue, equals([0]));
    op.apply(c);
    expect(c.displayedValue, equals([0]));
    op.apply(c);
    expect(c.displayedValue, equals([0]));
  });

  test('digit operation', () {
    final c = MicroCalculator();
    final op = Digit(5);
    c.set([1, 2]);
    op.apply(c);
    expect(c.displayedValue, equals([1, 2, 5]));
    op.apply(c);
    expect(c.displayedValue, equals([1, 2, 5, 5]));
    c.reset();
    op.apply(c);
    expect(c.displayedValue, equals([5]));
  });

  test('replacing digit operation', () {
    final c = MicroCalculator();
    final op = Replace(1, 9);
    c.set([1, 2, 1, 3]);
    op.apply(c);
    expect(c.displayedValue, equals([9, 2, 9, 3]));
    op.apply(c);
    expect(c.displayedValue, equals([9, 2, 9, 3]));
    c.reset();
    c.set([1, 1, 1]);
    op.apply(c);
    expect(c.displayedValue, equals([9, 9, 9]));
  });

  test('setting from integer value', () {
    final c = MicroCalculator();
    c.setInt(123);
    expect(c.displayedValue, equals([1, 2, 3]));
    c.setInt(0);
    expect(c.displayedValue, equals([0]));
    c.setInt(4567);
    expect(c.displayedValue, equals([4, 5, 6, 7]));
  });

  test('multiplication operation', () {
    final c = MicroCalculator();
    final op = Mult(3);
    c.set([1, 2]);
    op.apply(c);
    expect(c.displayedValue, equals([3, 6]));
    op.apply(c);
    expect(c.displayedValue, equals([1, 0, 8]));
    c.reset();
    c.set([0]);
    op.apply(c);
    expect(c.displayedValue, equals([0]));
  });

  test('division operation', () {
    final c = MicroCalculator();
    final op = Div(2);
    c.set([1, 2]);
    op.apply(c);
    expect(c.displayedValue, equals([6]));
    op.apply(c);
    expect(c.displayedValue, equals([3]));
    c.reset();
    c.set([0]);
    op.apply(c);
    expect(c.displayedValue, equals([0]));
  });

  test('calculator toInt', () {
    final c = MicroCalculator();
    c.set([1, 2, 3]);
    expect(c.toInt, equals(123));
    c.set([0]);
    expect(c.toInt, equals(0));
    c.set([4, 5, 6, 7]);
    expect(c.toInt, equals(4567));
  });

  test('operation parsing', () {
    final instructions = ['[oct]', '[bksp]', '[1->9]', '[/2]', '[*3]', '[5]'];
    final expectedTypes = [
      OctalOperation,
      BackSpaceOperation,
      Replace,
      Div,
      Mult,
      Digit,
    ];
    for (var i = 0; i < instructions.length; i++) {
      final instruction = instructions[i];
      final expectedType = expectedTypes[i];
      final operation = MicroCalculator.operationTypes
          .map((f) => f(instruction))
          .firstWhere((op) => op != null);
      expect(operation.runtimeType, equals(expectedType));
    }
    final d = Div.fromInstruction('[/5]');
    expect(d, isNotNull);
    expect(d!.A, equals(5));

    final m = Mult.fromInstruction('[*7]');
    expect(m, isNotNull);
    expect(m!.A, equals(7));

    final r = Replace.fromInstruction('[3->8]');
    expect(r, isNotNull);
    expect(r!.A, equals(3));
    expect(r.B, equals(8));

    final digit = Digit.fromInstruction('[4]');
    expect(digit, isNotNull);
    expect(digit!.A, equals(4));
  });

  test('expect solution to test data', () {
    final day5 = Day5();
    day5.parse(day5TestData.trim().split('\n'));
    expect(day5.solve(1), equals(4268));
  });

  test('expect solution to test data (part 2)', () {
    final day5 = Day5();
    day5.parse(day5TestData.trim().split('\n'));
    expect(day5.solve(2), equals(35332647));
  });

  test('expect any operation that goes over the displayLength to trhow', () {
    final c = MicroCalculator();
    expect(() => c.setInt(12345), throwsException);
    expect(() => c.set([1, 2, 3, 4, 5]), throwsException);
    final op = Digit(9);
    c.set([1, 2, 3, 4]);
    expect(() => op.apply(c), throwsException);
    final op2 = Mult(9);
    c.set([1, 2, 3, 4]);
    expect(() => op2.apply(c), throwsException);
    final op3 = OctalOperation();
    c.set([9, 9, 9, 9]);
    expect(() => op3.apply(c), throwsException);
  });
}

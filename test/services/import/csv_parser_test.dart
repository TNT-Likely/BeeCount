import 'package:beecount/services/import/csv_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('引号内的换行留在字段里，引号外的换行分隔记录', () {
    final rows = CsvParser.parse('a,b\r\n"x\ry",1\n"p\r\nq",2\r3,4');
    expect(rows, [
      ['a', 'b'],
      ['x\ny', '1'],
      ['p\nq', '2'],
      ['3', '4'],
    ]);
  });

  test('引号不成对时仍逐行切分', () {
    final rows = CsvParser.parse('说明,"未闭合\n日期,金额\n2026-12-01,5');
    expect(rows.length, 3);
    expect(rows[2], ['2026-12-01', '5']);
  });

  test('字段中间的孤立引号不会把前后的记录并成一条', () {
    // 两行各有一个未转义的引号，整份文件的引号数是偶数，不会触发回退
    final rows = CsvParser.parse('a,b\nx,27"\ny,32"\nz,1');
    expect(rows, [
      ['a', 'b'],
      ['x', '27'],
      ['y', '32'],
      ['z', '1'],
    ]);
  });
}

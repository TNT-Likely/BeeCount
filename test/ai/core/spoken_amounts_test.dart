import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/ai/core/spoken_amounts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a transcript without an amount cannot produce a transaction', () {
    for (final transcript in [
      'I.',
      '开饭时间早上9点至下午5点。',
      '12月12日 09:30 提醒我买2个苹果',
      '2026.12.12, 3 items and 2 people',
    ]) {
      final amounts = SpokenAmounts.fromTranscript(transcript);
      expect(amounts.isEmpty, isTrue, reason: transcript);
      expect(amounts.matchingBills([const BillInfo(amount: -50)]), isEmpty);
    }
  });

  test('rejects amounts invented or repeated by the extraction model', () {
    final amounts = SpokenAmounts.fromTranscript('中午12点打车花了36.8元。');
    const ride = BillInfo(amount: -36.8);
    expect(
      amounts.matchingBills([
        const BillInfo(amount: -12),
        ride,
        ride,
        const BillInfo(amount: -3)
      ]),
      [ride],
    );
  });

  test('recognizes repeated, grouped and full-width monetary amounts', () {
    final amounts =
        SpokenAmounts.fromTranscript('兩次 １５人民幣，1,234.50日元，另外收到3萬元。');
    const bills = [
      BillInfo(amount: -15),
      BillInfo(amount: -1234.50),
      BillInfo(amount: 30000),
    ];
    expect(amounts.matchingBills(bills), bills);
    final separate = SpokenAmounts.fromTranscript(
        r'I spent $15 on lunch and $15 on a ride.');
    expect(separate.matchingBills(List.filled(2, bills.first)), hasLength(2));
  });
}

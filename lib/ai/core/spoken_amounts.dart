import 'bill_info.dart';

/// SenseVoice's inverse text normalization writes spoken amounts as numbers.
/// Keep a count so one mention cannot authorize repeated identical entries.
final class SpokenAmounts {
  const SpokenAmounts._(this._counts);

  static final _fullWidth = RegExp(r'[０-９．，：／－]');
  static final _nonMonetary = RegExp(
    r'\d{1,4}(?:[-/]\d{1,2}){1,2}|\d{4}\.\d{1,2}\.\d{1,2}|'
    r'\d{1,2}:\d{2}(?::\d{2})?|'
    r'\d+(?:\.\d+)?\s*(?:[年月号號时時点點秒个個件%％]|日(?![元圓圆])|'
    r'人(?!民[币幣])|分[钟鐘]|'
    r'o[\x27’]clock\b|items?\b|people\b|minutes?\b|hours?\b)',
    caseSensitive: false,
  );
  static final _numeric = RegExp(
    r'((?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+)\s*([百千万萬亿億])?',
  );
  static const _scales = {
    '百': 100,
    '千': 1000,
    '万': 10000,
    '萬': 10000,
    '亿': 100000000,
    '億': 100000000,
  };

  factory SpokenAmounts.fromTranscript(String transcript) {
    final normalized = transcript
        .replaceAllMapped(_fullWidth,
            (match) => String.fromCharCode(match[0]!.codeUnitAt(0) - 0xFEE0))
        .replaceAll(_nonMonetary, ' ');
    final counts = <double, int>{};
    for (final match in _numeric.allMatches(normalized)) {
      final amount = double.parse(match[1]!.replaceAll(',', '')) *
          (_scales[match[2]] ?? 1);
      if (amount.isFinite && amount > 0) {
        counts.update(amount, (previous) => previous + 1, ifAbsent: () => 1);
      }
    }
    return SpokenAmounts._(counts);
  }

  final Map<double, int> _counts;

  bool get isEmpty => _counts.isEmpty;

  List<BillInfo> matchingBills(List<BillInfo> bills) {
    final remaining = Map.of(_counts);
    return bills.where((bill) {
      final amount = bill.amount?.abs();
      if (amount == null) return false;
      final count = remaining[amount] ?? 0;
      if (count == 0) return false;
      remaining[amount] = count - 1;
      return true;
    }).toList();
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:beecount/pages/transaction/recording/bindings/recording_amount_calculator.dart';

void main() {
  group('RecordingAmountCalculator', () {
    test('初始态与基础数字/小数点输入遵守两位小数和前导零规则', () {
      final calc = RecordingAmountCalculator();
      expect(calc.input, '0');
      expect(calc.hasOperator, isFalse);
      expect(calc.effectiveTotal, 0.0);
      expect(calc.cardDisplayText, '0.00');
      expect(calc.legacyResultText, isNull);

      calc.append('0');
      expect(calc.input, '0');
      calc.append('5');
      expect(calc.input, '5');
      expect(calc.cardDisplayText, '5.00');

      calc.append('.');
      calc.append('.'); // 重复小数点忽略
      calc.append('1');
      calc.append('2');
      calc.append('3'); // 超出两位小数忽略
      expect(calc.input, '5.12');
      expect(calc.cardDisplayText, '5.12');
      expect(calc.effectiveTotal, 5.12);
    });

    test('编辑模式初始金额回显保留最多两位有效小数', () {
      final whole = RecordingAmountCalculator(initialAmount: 12.0);
      expect(whole.input, '12');
      expect(whole.cardDisplayText, '12.00');

      final decimal = RecordingAmountCalculator(initialAmount: 12.5);
      expect(decimal.input, '12.5');
      expect(decimal.cardDisplayText, '12.5');

      final negZero = RecordingAmountCalculator(initialAmount: -0.0);
      expect(negZero.input, '0');
      expect(negZero.cardDisplayText, '0.00');
    });

    test('未输入右操作数时切换运算符仅替换符号，不把占位 0 参与计算', () {
      final calc = RecordingAmountCalculator();
      calc.append('1');
      calc.append('2');
      calc.applyOperator('×');

      expect(calc.hasOperator, isTrue);
      expect(calc.hasRightOperand, isFalse);
      expect(calc.input, '');
      expect(calc.accumulator, 12.0);
      expect(calc.effectiveTotal, 12.0);
      expect(calc.cardDisplayText, '12.00 ×');
      expect(calc.legacyAccumulatedText, '12');
      expect(calc.legacyAmountText, '');
      expect(calc.legacyResultText, '12');

      // 连续切换四则运算符和重复点击同一运算符，左值始终保持 12
      for (final nextOp in ['×', '+', '-', '÷', '×', '−']) {
        calc.applyOperator(nextOp);
        expect(calc.accumulator, 12.0);
        expect(calc.effectiveTotal, 12.0);
        expect(calc.input, '');
      }
      expect(calc.operator, '-');
      expect(calc.cardDisplayText, '12.00 −');
    });

    test('已输入右操作数后按运算符先算上一步，紧接着切换新运算符不误算', () {
      final calc = RecordingAmountCalculator();
      for (final token in ['1', '2']) {
        calc.append(token);
      }
      calc.applyOperator('+');
      calc.append('3');
      expect(calc.cardDisplayText, '12.00 + 3');
      expect(calc.effectiveTotal, 15.0);

      // 按 × 时右操作数非空，先计算 12 + 3 = 15
      calc.applyOperator('×');
      expect(calc.accumulator, 15.0);
      expect(calc.cardDisplayText, '15.00 ×');
      expect(calc.effectiveTotal, 15.0);

      // 尚未输入新右操作数就改成 ÷，直接替换运算符不归零
      calc.applyOperator('÷');
      expect(calc.accumulator, 15.0);
      expect(calc.cardDisplayText, '15.00 ÷');
      expect(calc.effectiveTotal, 15.0);

      calc.append('3');
      expect(calc.effectiveTotal, 5.0);
      expect(calc.applyEquals(), isTrue);
      expect(calc.input, '5');
      expect(calc.hasOperator, isFalse);
    });

    test('用户主动输入 0 作为右操作数时正常参与乘法和切换计算', () {
      final calc = RecordingAmountCalculator();
      calc.append('1');
      calc.append('2');
      calc.applyOperator('×');
      calc.append('0');

      expect(calc.hasRightOperand, isTrue);
      expect(calc.cardDisplayText, '12.00 × 0');
      expect(calc.effectiveTotal, 0.0);

      // 退格删掉主动输入的 0 后回到待输入态，有效值恢复 12
      calc.backspace();
      expect(calc.hasRightOperand, isFalse);
      expect(calc.cardDisplayText, '12.00 ×');
      expect(calc.effectiveTotal, 12.0);

      // 再次主动输入 0 并切换运算符，执行 12 × 0 = 0
      calc.append('0');
      calc.applyOperator('+');
      expect(calc.accumulator, 0.0);
      expect(calc.cardDisplayText, '0.00 +');
      expect(calc.effectiveTotal, 0.0);
    });

    test('退格按右操作数 -> 运算符 -> 左操作数逐级回退', () {
      final calc = RecordingAmountCalculator(initialAmount: 12.5);
      calc.applyOperator('×');
      calc.append('3');
      calc.append('4');
      expect(calc.cardDisplayText, '12.50 × 34');

      calc.backspace();
      expect(calc.cardDisplayText, '12.50 × 3');

      // 删掉右操作数最后一位后进入待输入态，不补假 0
      calc.backspace();
      expect(calc.hasOperator, isTrue);
      expect(calc.input, '');
      expect(calc.cardDisplayText, '12.50 ×');
      expect(calc.effectiveTotal, 12.5);

      // 再按退格删除运算符并还原左操作数 '12.5'
      calc.backspace();
      expect(calc.hasOperator, isFalse);
      expect(calc.input, '12.5');
      expect(calc.cardDisplayText, '12.5');

      // 继续退格编辑左操作数直至归 '0'
      calc.backspace();
      expect(calc.input, '12.');
      calc.backspace();
      expect(calc.input, '12');
      calc.backspace();
      expect(calc.input, '1');
      calc.backspace();
      expect(calc.input, '0');
      calc.backspace();
      expect(calc.input, '0');
    });

    test('待输入右操作数时直接输入小数点自动补全为 0.', () {
      final calc = RecordingAmountCalculator();
      calc.append('1');
      calc.append('2');
      calc.applyOperator('+');
      calc.append('.');
      expect(calc.input, '0.');
      expect(calc.cardDisplayText, '12.00 + 0.');
      expect(calc.effectiveTotal, 12.0);

      calc.append('5');
      expect(calc.input, '0.5');
      expect(calc.cardDisplayText, '12.00 + 0.5');
      expect(calc.effectiveTotal, 12.5);

      // 退格可依次退回 0. -> 0 -> 空 -> 删除 +
      calc.backspace();
      expect(calc.input, '0.');
      calc.backspace();
      expect(calc.input, '0');
      calc.backspace();
      expect(calc.input, '');
      expect(calc.cardDisplayText, '12.00 +');
      calc.backspace();
      expect(calc.hasOperator, isFalse);
      expect(calc.input, '12');
    });

    test('悬空运算符按等号收敛为左操作数，无运算符按等号返回 false', () {
      final calc = RecordingAmountCalculator();
      calc.append('1');
      calc.append('2');
      expect(calc.applyEquals(), isFalse);

      calc.applyOperator('×');
      expect(calc.applyEquals(), isTrue);
      expect(calc.hasOperator, isFalse);
      expect(calc.input, '12');
      expect(calc.cardDisplayText, '12.00');
    });

    test('负数中间结果可继续连算、删除运算符及安全退格归零', () {
      final calc = RecordingAmountCalculator();
      calc.append('5');
      calc.applyOperator('-');
      calc.append('1');
      calc.append('2');
      calc.applyOperator('+');

      expect(calc.accumulator, -7.0);
      expect(calc.cardDisplayText, '-7.00 +');
      expect(calc.legacyAccumulatedText, '-7');

      // 退格删除 + 后还原 '-7'，再退格不能残留孤立 '-'
      calc.backspace();
      expect(calc.hasOperator, isFalse);
      expect(calc.input, '-7');
      expect(calc.cardDisplayText, '-7.00');

      // 仍可继续连算 -7 + 20 = 13
      calc.applyOperator('+');
      calc.append('2');
      calc.append('0');
      expect(calc.effectiveTotal, 13.0);

      // 退回 '-7' 后再删一位直接归 '0'
      calc.backspace();
      calc.backspace();
      calc.backspace();
      expect(calc.input, '-7');
      calc.backspace();
      expect(calc.input, '0');
      expect(calc.cardDisplayText, '0.00');
    });

    for (final side in ['左', '右']) {
      test('$side操作数可输入超过 12 位整数，仍限两位小数', () {
        final calc = RecordingAmountCalculator();
        if (side == '右') calc.applyOperator('+');
        '1234567890123.456'.split('').forEach(calc.append);
        expect(calc.input, '1234567890123.45');
        expect(calc.effectiveTotal, 1234567890123.45);
      });
    }

    test('超大乘积在锁定态保持指数显示，删除运算符进入编辑时展开为十进制并可逐位退格', () {
      final calc = RecordingAmountCalculator();
      '100000000000'.split('').forEach(calc.append);
      calc.applyOperator('×');
      '100000000000'.split('').forEach(calc.append);
      calc.applyOperator('+');
      expect(calc.cardDisplayText, '1e+22 +');
      expect(calc.legacyAccumulatedText, '1e+22');
      expect(calc.legacyResultText, '1e+22');
      // 第一次退格删掉运算符并展开为普通十进制
      calc.backspace();
      expect(calc.effectiveTotal, 1e22);
      expect(calc.input, '10000000000000000000000');
      expect(calc.cardDisplayText, '10000000000000000000000.00');
      // 第二次退格只删一位整数
      calc.backspace();
      expect(calc.effectiveTotal, 1e21);
      expect(calc.input, '1000000000000000000000');
      // 重新按运算符且值仍 >= 10^21 时恢复紧凑指数展示
      calc.applyOperator('+');
      expect(calc.cardDisplayText, '1e+21 +');
      calc.backspace();
      expect(calc.input, '1000000000000000000000');
    });

    test('初始金额与等号结果展开为十进制可逐位编辑，运算中预览保持紧凑格式', () {
      final calc = RecordingAmountCalculator(initialAmount: 1e21);
      const input = '1000000000000000000000';
      const product = '${input}0';
      expect(calc.input, input);
      expect(calc.cardDisplayText, '$input.00');
      calc.applyOperator('×');
      calc.append('1');
      calc.append('0');
      expect(calc.cardDisplayText, '1e+21 × 10');
      expect(calc.legacyAccumulatedText, '1e+21');
      expect(calc.legacyResultText, '1e+22');
      expect(calc.applyEquals(), isTrue);
      expect(calc.legacyAmountText, product);
      expect(calc.cardDisplayText, '$product.00');
      calc.backspace();
      expect(calc.input, input);
    });

    test('小数精度、除零保护与超大数防溢出均安全处理', () {
      // 0.1 + 0.2 精确等于 0.3
      expect(RecordingAmountCalculator.compute(0.1, '+', 0.2), 0.3);
      // 除零保护返回被除数
      expect(RecordingAmountCalculator.compute(12, '÷', 0), 12.0);
      // -0.0 归一化为 0.0
      expect(RecordingAmountCalculator.formatInputNumber(-0.001), '0');

      // 12 位加 1 进位为 13 位
      expect(
        RecordingAmountCalculator.compute(999999999999, '+', 1),
        1000000000000.0,
      );

      // 真正溢出 double 上限时返回 NaN（禁用保存且不抛 FormatException）
      expect(
        RecordingAmountCalculator.compute(1e200, '×', 1e200).isNaN,
        isTrue,
      );
      expect(
        RecordingAmountCalculator.compute(double.infinity, '+', 1).isNaN,
        isTrue,
      );

      final calc = RecordingAmountCalculator();
      ('9' * 310).split('').forEach(calc.append);
      expect(calc.effectiveTotal.isFinite, isFalse);
      // 溢出态按运算符不进入运算态，避免显示 Infinity +
      calc.applyOperator('+');
      expect(calc.hasOperator, isFalse);
      expect(calc.cardDisplayText.contains('Infinity'), isFalse);
      calc.backspace();
      calc.backspace();
      expect(calc.effectiveTotal.isFinite, isTrue);

      expect(
        RecordingAmountCalculator.formatDisplayNumber(1.1e30),
        '1.1e+30',
      );
      expect(
        RecordingAmountCalculator.formatInputNumber(1.1e30),
        '1100000000000000000000000000000',
      );
    });

    test('误按运算符后立即退格保留原输入格式（如 12.50 或 12.）', () {
      final trailingZero = RecordingAmountCalculator();
      for (final t in ['1', '2', '.', '5', '0']) {
        trailingZero.append(t);
      }
      trailingZero.applyOperator('+');
      expect(trailingZero.cardDisplayText, '12.50 +');
      trailingZero.backspace();
      expect(trailingZero.hasOperator, isFalse);
      expect(trailingZero.input, '12.50');

      final trailingDot = RecordingAmountCalculator();
      for (final t in ['1', '2', '.']) {
        trailingDot.append(t);
      }
      trailingDot.applyOperator('+');
      trailingDot.backspace();
      expect(trailingDot.input, '12.');
      trailingDot.backspace();
      expect(trailingDot.input, '12');
    });

    test('clear 重置所有运算与输入状态', () {
      final calc = RecordingAmountCalculator(initialAmount: 88.8);
      calc.applyOperator('×');
      calc.append('2');
      calc.clear();
      expect(calc.input, '0');
      expect(calc.accumulator, 0.0);
      expect(calc.hasOperator, isFalse);
      expect(calc.effectiveTotal, 0.0);
    });
  });
}

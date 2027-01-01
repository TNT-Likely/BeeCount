import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_localizations.dart';

/// 账户分类：资产 vs 负债
enum AccountClassification { asset, liability }

/// 统一账户体系四大分组（App / Cloud / Web 三端一致）
enum AccountGroup {
  /// 日常资金：现金、银行卡、支付宝、微信、其他
  daily,

  /// 信用与负债：信用卡、贷款
  liability,

  /// 投资与储蓄：投资理财、定期存款、公积金/社保、保险
  investment,

  /// 固定与应收：不动产、车辆、应收款
  fixedReceivable,
}

/// 获取账户的资产/负债分类
AccountClassification getAccountClassification(String type) {
  if (isLiabilityType(type)) return AccountClassification.liability;
  return AccountClassification.asset;
}

/// 是否为资产类型
bool isAssetType(String type) => !isLiabilityType(type);

/// 负债类型（信用卡、贷款）的溢缴/超额还本正余额计入正资产，不冲抵其他负债。
/// App / Cloud / Web / MCP 四端口径一致。
bool isAssetBalance(String type, double balance) =>
    isAssetType(type) || (isLiabilityType(type) && balance > 0);

/// Composition shows positive positions, not absolute negative balances.
String? positiveAssetCompositionType(String type, double balance) {
  if (balance <= 0 || !isAssetBalance(type, balance)) return null;
  if (type == 'credit_card') return 'credit_card_overpayment';
  if (type == 'loan') return 'loan_overpayment';
  return type;
}

/// 是否为负债类型
bool isLiabilityType(String type) {
  return type == 'credit_card' || type == 'loan';
}

/// 编辑已有账户时是否允许从 [fromType] 切换为 [toType]：
/// 12 种资产类型之间可自由互转，2 种负债类型之间禁止跨向切资产，防止正负余额语义翻转。
bool canSwitchAccountType(String fromType, String toType) =>
    isLiabilityType(fromType) == isLiabilityType(toType);

/// 历史版本（v39 及之前）禁止流水的 6 类原估值账户，仅用于 v40 升级平滑迁移检测。
const legacyValuationOnlyTypes = [
  'real_estate',
  'vehicle',
  'investment',
  'insurance',
  'social_fund',
  'loan',
];

/// 日常高频消费账户类型（记收支横滑条默认露出、选择器默认展开）
const dailyAccountTypes = ['cash', 'bank_card', 'alipay', 'wechat', 'other'];

/// 信用与负债账户类型
const liabilityAccountTypes = ['credit_card', 'loan'];

/// 投资与储蓄账户类型
const investmentAccountTypes = [
  'investment',
  'deposit',
  'social_fund',
  'insurance',
];

/// 固定与应收账户类型
const fixedReceivableAccountTypes = ['real_estate', 'vehicle', 'receivable'];

/// 是否在日常收支（支出/收入）记账横滑条默认置顶露出
bool isPrimaryRecordingType(String type) =>
    dailyAccountTypes.contains(type) || type == 'credit_card';

/// 是否为偏市值/估值/欠款追踪型账户（仅影响详情页主按钮标签与校准弹窗默认勾选
/// 「生成平账流水 + 不计收支 + 不计预算」，绝不再限制记账或转账）
bool isValuationStyleAccountType(String type) =>
    !isPrimaryRecordingType(type);

/// 获取账户所属四大分组
AccountGroup getAccountGroup(String type) {
  if (isLiabilityType(type) ||
      type == 'credit_card_overpayment' ||
      type == 'loan_overpayment') {
    return AccountGroup.liability;
  }
  if (investmentAccountTypes.contains(type)) return AccountGroup.investment;
  if (fixedReceivableAccountTypes.contains(type)) {
    return AccountGroup.fixedReceivable;
  }
  return AccountGroup.daily;
}

/// 获取指定分组下的全部账户类型
List<String> getAccountTypesInGroup(AccountGroup group) {
  switch (group) {
    case AccountGroup.daily:
      return dailyAccountTypes;
    case AccountGroup.liability:
      return liabilityAccountTypes;
    case AccountGroup.investment:
      return investmentAccountTypes;
    case AccountGroup.fixedReceivable:
      return fixedReceivableAccountTypes;
  }
}

/// 获取账户分组本地化名称
String getAccountGroupLabel(BuildContext context, AccountGroup group) {
  final l10n = AppLocalizations.of(context);
  switch (group) {
    case AccountGroup.daily:
      return l10n.accountGroupDaily;
    case AccountGroup.liability:
      return l10n.accountGroupLiability;
    case AccountGroup.investment:
      return l10n.accountGroupInvestment;
    case AccountGroup.fixedReceivable:
      return l10n.accountGroupFixedReceivable;
  }
}

/// 获取账户分组指示色
Color getAccountGroupColor(AccountGroup group) {
  switch (group) {
    case AccountGroup.daily:
      return const Color(0xFF3B82F6);
    case AccountGroup.liability:
      return const Color(0xFFEF4444);
    case AccountGroup.investment:
      return const Color(0xFFEC4899);
    case AccountGroup.fixedReceivable:
      return const Color(0xFFF59E0B);
  }
}

/// 账户类型常量（按 4 分组 × 14 类型完整排序）
const accountTypeOrder = [
  ...dailyAccountTypes,
  ...liabilityAccountTypes,
  ...investmentAccountTypes,
  ...fixedReceivableAccountTypes,
];

/// 资产类型排序（12 类）
const assetTypeOrder = [
  ...dailyAccountTypes,
  ...investmentAccountTypes,
  ...fixedReceivableAccountTypes,
];

/// 负债类型排序（2 类）
const liabilityTypeOrder = liabilityAccountTypes;

/// 获取账户类型的 Material 图标（备用，用于无 SVG 的场景）
IconData getIconForAccountType(String type) {
  switch (type) {
    case 'cash':
      return Icons.payments_outlined;
    case 'bank_card':
      return Icons.credit_card;
    case 'credit_card':
      return Icons.credit_score;
    case 'alipay':
      return Icons.currency_yuan;
    case 'wechat':
      return Icons.chat;
    case 'investment':
      return Icons.trending_up;
    case 'deposit':
      return Icons.savings_outlined;
    case 'loan':
      return Icons.house_outlined;
    case 'receivable':
      return Icons.call_received;
    case 'real_estate':
      return Icons.home_outlined;
    case 'vehicle':
      return Icons.directions_car_outlined;
    case 'insurance':
      return Icons.health_and_safety_outlined;
    case 'social_fund':
      return Icons.account_balance_outlined;
    case 'other':
      return Icons.account_balance_outlined;
    default:
      return Icons.account_balance_wallet_outlined;
  }
}

/// 获取账户类型名称
String getAccountTypeLabel(BuildContext context, String type) {
  final l10n = AppLocalizations.of(context);
  switch (type) {
    case 'credit_card_overpayment':
      return l10n.creditCardOverpayment;
    case 'loan_overpayment':
      return l10n.loanOverpayment;
    case 'cash':
      return l10n.accountTypeCash;
    case 'bank_card':
      return l10n.accountTypeBankCard;
    case 'credit_card':
      return l10n.accountTypeCreditCard;
    case 'alipay':
      return l10n.accountTypeAlipay;
    case 'wechat':
      return l10n.accountTypeWechat;
    case 'investment':
      return l10n.accountTypeInvestment;
    case 'deposit':
      return l10n.accountTypeDeposit;
    case 'loan':
      return l10n.accountTypeLoan;
    case 'receivable':
      return l10n.accountTypeReceivable;
    case 'real_estate':
      return l10n.accountTypeRealEstate;
    case 'vehicle':
      return l10n.accountTypeVehicle;
    case 'insurance':
      return l10n.accountTypeInsurance;
    case 'social_fund':
      return l10n.accountTypeSocialFund;
    case 'other':
      return l10n.accountTypeOther;
    default:
      return type;
  }
}

/// 获取账户类型的语义色（14 类账户互不撞色，与 Cloud Web 资产构成环图色板对齐）
Color getColorForAccountType(String type, Color primaryColor) {
  switch (type) {
    case 'cash':
      return const Color(0xFFF97316);
    case 'bank_card':
      return const Color(0xFF3B82F6);
    case 'alipay':
      return const Color(0xFF06B6D4);
    case 'wechat':
      return const Color(0xFF22C55E);
    case 'other':
      return const Color(0xFF64748B);
    case 'credit_card':
    case 'credit_card_overpayment':
      return const Color(0xFFEF4444);
    case 'loan':
    case 'loan_overpayment':
      return const Color(0xFFDC2626);
    case 'investment':
      return const Color(0xFFEC4899);
    case 'deposit':
      return const Color(0xFF0EA5E9);
    case 'social_fund':
      return const Color(0xFF84CC16);
    case 'insurance':
      return const Color(0xFF14B8A6);
    case 'real_estate':
      return const Color(0xFF8B5CF6);
    case 'vehicle':
      return const Color(0xFFF59E0B);
    case 'receivable':
      return const Color(0xFF0D9488);
    default:
      return primaryColor;
  }
}

/// 获取 SVG 路径（所有 14 种类型均有彩色 SVG）
String _getSvgPath(String type) {
  switch (type) {
    case 'cash':
      return 'assets/icons/cash.svg';
    case 'bank_card':
      return 'assets/icons/bank_card.svg';
    case 'credit_card':
    case 'credit_card_overpayment':
      return 'assets/icons/credit_card.svg';
    case 'alipay':
      return 'assets/icons/alipay.svg';
    case 'wechat':
      return 'assets/icons/wechat.svg';
    case 'investment':
      return 'assets/icons/investment.svg';
    case 'deposit':
      return 'assets/icons/deposit.svg';
    case 'loan':
    case 'loan_overpayment':
      return 'assets/icons/loan.svg';
    case 'receivable':
      return 'assets/icons/receivable.svg';
    case 'real_estate':
      return 'assets/icons/real_estate.svg';
    case 'vehicle':
      return 'assets/icons/vehicle.svg';
    case 'insurance':
      return 'assets/icons/insurance.svg';
    case 'social_fund':
      return 'assets/icons/social_fund.svg';
    case 'other':
      return 'assets/icons/other_account.svg';
    default:
      return 'assets/icons/other_account.svg';
  }
}

/// 统一的账户类型图标 Widget
/// 所有类型均使用彩色 SVG 图标
/// 设置 [monochrome] 为 true + [color] 可将图标渲染为单色（用于渐变卡片上的白色图标）
class AccountTypeIcon extends StatelessWidget {
  final String type;
  final double size;
  final Color? color;

  /// 是否以单色模式渲染（忽略 SVG 原始颜色，统一用 [color] 着色）
  final bool monochrome;

  const AccountTypeIcon({
    super.key,
    required this.type,
    this.size = 20,
    this.color,
    this.monochrome = false,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      _getSvgPath(type),
      width: size,
      height: size,
      colorFilter: monochrome && color != null
          ? ColorFilter.mode(color!, BlendMode.srcIn)
          : null,
    );
  }
}

// BeeCount GitHub 社区身份、跨项目贡献统计与捐赠荣誉数据模型。
//
// 覆盖主仓库与所有关联生态项目；项目作者（`TNT-Likely` 或清单中登记的维护者）
// 特判享有最高级「蜂巢共创者」荣誉与全部社区典藏奖励。

const String kCommunitySkinWoodblockLamp = 'community_woodblock_lamp';
const String kCommunitySkinHoneyJar = 'community_honey_jar';
const String kCommunitySkinStarlitHive = 'community_starlit_hive';

const Set<String> kAllCommunitySkinIds = {
  kCommunitySkinWoodblockLamp,
  kCommunitySkinHoneyJar,
  kCommunitySkinStarlitHive,
};

/// 内置维护者特判（忽略大小写），确保离线或远端 JSON 未就绪时作者仍享有最高荣誉。
const Set<String> kBuiltInMaintainerLogins = {'tnt-likely'};

class GitHubEcosystemRepo {
  const GitHubEcosystemRepo({
    required this.owner,
    required this.name,
    required this.roleZh,
    required this.roleZhTw,
    required this.roleEn,
  });

  final String owner;
  final String name;
  final String roleZh;
  final String roleZhTw;
  final String roleEn;

  String get fullName => '$owner/$name';
}

/// BeeCount 家族全部关联仓库（与 README 相关项目对齐）。
const List<GitHubEcosystemRepo> kBeeCountEcosystemRepos = [
  GitHubEcosystemRepo(
    owner: 'TNT-Likely',
    name: 'BeeCount',
    roleZh: '蜜蜂记账主 App',
    roleZhTw: '蜜蜂記帳主 App',
    roleEn: 'Main App',
  ),
  GitHubEcosystemRepo(
    owner: 'TNT-Likely',
    name: 'BeeCount-Cloud',
    roleZh: '自建云同步服务端 + Web',
    roleZhTw: '自建雲同步服務端 + Web',
    roleEn: 'Self-hosted Cloud & Web',
  ),
  GitHubEcosystemRepo(
    owner: 'TNT-Likely',
    name: 'BeeCount-Website',
    roleZh: '官网与文档',
    roleZhTw: '官網與文件',
    roleEn: 'Website & Docs',
  ),
  GitHubEcosystemRepo(
    owner: 'TNT-Likely',
    name: 'BeeCount-Design',
    roleZh: '4.0 设计源与组件规范',
    roleZhTw: '4.0 設計源與元件規範',
    roleEn: '4.0 Design System',
  ),
  GitHubEcosystemRepo(
    owner: 'TNT-Likely',
    name: 'beecount-openharmony',
    roleZh: '鸿蒙版本（历史项目）',
    roleZhTw: '鴻蒙版本（歷史專案）',
    roleEn: 'OpenHarmony (Archived)',
  ),
  GitHubEcosystemRepo(
    owner: 'TNT-Likely',
    name: 'honeycomb',
    roleZh: '开发脚手架插件市场',
    roleZhTw: '開發腳手架外掛市場',
    roleEn: 'Dev Skills Marketplace',
  ),
];

/// GitHub API 速率限制状态（由响应头 X-RateLimit-* 解析）。
class GitHubRateLimit {
  const GitHubRateLimit({
    required this.limit,
    required this.remaining,
    this.resetAt,
  });

  final int limit;
  final int remaining;
  final DateTime? resetAt;

  double get ratio => limit <= 0 ? 0 : (remaining / limit).clamp(0.0, 1.0);
  bool get isAuthenticatedQuota => limit >= 1000;

  Map<String, dynamic> toJson() => {
        'limit': limit,
        'remaining': remaining,
        if (resetAt != null) 'resetAt': resetAt!.millisecondsSinceEpoch,
      };

  factory GitHubRateLimit.fromJson(Map<String, dynamic> json) =>
      GitHubRateLimit(
        limit: (json['limit'] as num?)?.toInt() ?? 60,
        remaining: (json['remaining'] as num?)?.toInt() ?? 0,
        resetAt: json['resetAt'] is num
            ? DateTime.fromMillisecondsSinceEpoch(
                (json['resetAt'] as num).toInt())
            : null,
      );
}

/// 单个关联仓库的贡献明细。
class GitHubRepoContribution {
  const GitHubRepoContribution({
    required this.repo,
    this.commits = 0,
    this.mergedPrs = 0,
    this.issues = 0,
  });

  final String repo;
  final int commits;
  final int mergedPrs;
  final int issues;

  bool get hasAnyActivity => commits > 0 || mergedPrs > 0 || issues > 0;
  bool get hasCode => commits > 0 || mergedPrs > 0;

  Map<String, dynamic> toJson() => {
        'repo': repo,
        'commits': commits,
        'mergedPrs': mergedPrs,
        'issues': issues,
      };

  factory GitHubRepoContribution.fromJson(Map<String, dynamic> json) =>
      GitHubRepoContribution(
        repo: json['repo']?.toString() ?? '',
        commits: (json['commits'] as num?)?.toInt() ?? 0,
        mergedPrs: (json['mergedPrs'] as num?)?.toInt() ?? 0,
        issues: (json['issues'] as num?)?.toInt() ?? 0,
      );
}

/// 捐赠支持者档位阈值（优先从 docs/donate/supporters.json 读取）。
class GitHubDonationThresholds {
  const GitHubDonationThresholds({
    this.supporter = 1,
    this.goldPatron = 50,
    this.hiveGuardian = 150,
  });

  final double supporter;
  final double goldPatron;
  final double hiveGuardian;

  Map<String, dynamic> toJson() => {
        'supporter': supporter,
        'goldPatron': goldPatron,
        'hiveGuardian': hiveGuardian,
      };

  factory GitHubDonationThresholds.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GitHubDonationThresholds();
    return GitHubDonationThresholds(
      supporter: (json['supporter'] as num?)?.toDouble() ?? 1,
      goldPatron: (json['goldPatron'] as num?)?.toDouble() ?? 50,
      hiveGuardian: (json['hiveGuardian'] as num?)?.toDouble() ?? 150,
    );
  }
}

/// 匹配到的捐赠信息。
class GitHubDonationInfo {
  const GitHubDonationInfo({
    required this.amountCny,
    this.displayName,
    this.since,
  });

  final double amountCny;
  final String? displayName;
  final String? since;

  Map<String, dynamic> toJson() => {
        'amountCny': amountCny,
        if (displayName != null) 'displayName': displayName,
        if (since != null) 'since': since,
      };

  factory GitHubDonationInfo.fromJson(Map<String, dynamic> json) =>
      GitHubDonationInfo(
        amountCny: (json['amountCny'] as num?)?.toDouble() ?? 0,
        displayName: json['displayName']?.toString(),
        since: json['since']?.toString(),
      );
}

/// 荣誉等级。
enum GitHubHonorTier {
  none,
  stargazer,
  builder,
  coreContributor,
  supporter,
  goldPatron,
  hiveGuardian,
  coCreator,
}

/// 社区 UI 奖励展示开关（全部本地持久化，可随时单独关闭）。
class GitHubRewardPreferences {
  const GitHubRewardPreferences({
    this.showHaloAndBadge = true,
    this.showCustomGreeting = true,
    this.showPosterStamp = true,
  });

  final bool showHaloAndBadge;
  final bool showCustomGreeting;
  final bool showPosterStamp;

  GitHubRewardPreferences copyWith({
    bool? showHaloAndBadge,
    bool? showCustomGreeting,
    bool? showPosterStamp,
  }) =>
      GitHubRewardPreferences(
        showHaloAndBadge: showHaloAndBadge ?? this.showHaloAndBadge,
        showCustomGreeting: showCustomGreeting ?? this.showCustomGreeting,
        showPosterStamp: showPosterStamp ?? this.showPosterStamp,
      );

  Map<String, dynamic> toJson() => {
        'showHaloAndBadge': showHaloAndBadge,
        'showCustomGreeting': showCustomGreeting,
        'showPosterStamp': showPosterStamp,
      };

  factory GitHubRewardPreferences.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GitHubRewardPreferences();
    return GitHubRewardPreferences(
      showHaloAndBadge: json['showHaloAndBadge'] as bool? ?? true,
      showCustomGreeting: json['showCustomGreeting'] as bool? ?? true,
      showPosterStamp: json['showPosterStamp'] as bool? ?? true,
    );
  }
}

/// 完整的 GitHub 社区身份快照（可序列化缓存 24 小时）。
class GitHubCommunityProfile {
  const GitHubCommunityProfile({
    required this.login,
    this.displayName,
    this.avatarUrl,
    this.isMaintainer = false,
    this.starredMainRepo = false,
    this.contributions = const [],
    this.donation,
    this.donationThresholds = const GitHubDonationThresholds(),
    this.rateLimit,
    required this.fetchedAt,
  });

  final String login;
  final String? displayName;
  final String? avatarUrl;
  final bool isMaintainer;
  final bool starredMainRepo;
  final List<GitHubRepoContribution> contributions;
  final GitHubDonationInfo? donation;
  final GitHubDonationThresholds donationThresholds;
  final GitHubRateLimit? rateLimit;
  final DateTime fetchedAt;

  int get totalCommits =>
      contributions.fold(0, (sum, item) => sum + item.commits);
  int get totalMergedPrs =>
      contributions.fold(0, (sum, item) => sum + item.mergedPrs);
  int get totalIssues =>
      contributions.fold(0, (sum, item) => sum + item.issues);
  int get activeCodeRepoCount => contributions.where((c) => c.hasCode).length;
  List<GitHubRepoContribution> get nonEmptyContributions =>
      contributions.where((c) => c.hasAnyActivity).toList();

  /// 是否达到代码贡献者门槛（≥1 次 Commit 或 ≥1 个已合并 PR，或项目维护者特判）。
  /// 提 Issue 不计入代码贡献门槛。
  bool get hasCodeHonor =>
      isMaintainer || totalCommits > 0 || totalMergedPrs > 0;

  /// 是否达到捐赠支持者门槛（匹配到支持者名单且金额 > 0，或项目维护者特判）。
  bool get hasDonationHonor =>
      isMaintainer || (donation != null && donation!.amountCny >= donationThresholds.supporter);

  /// 代码贡献细分等级。
  GitHubHonorTier get codeTier {
    if (isMaintainer ||
        totalMergedPrs >= 5 ||
        totalCommits >= 20 ||
        activeCodeRepoCount >= 2) {
      return GitHubHonorTier.coreContributor;
    }
    if (hasCodeHonor) {
      return GitHubHonorTier.builder;
    }
    return GitHubHonorTier.none;
  }

  /// 捐赠支持细分等级。
  GitHubHonorTier get donationTier {
    if (isMaintainer) return GitHubHonorTier.hiveGuardian;
    final amount = donation?.amountCny ?? 0;
    if (amount >= donationThresholds.hiveGuardian) {
      return GitHubHonorTier.hiveGuardian;
    }
    if (amount >= donationThresholds.goldPatron) {
      return GitHubHonorTier.goldPatron;
    }
    if (amount >= donationThresholds.supporter) {
      return GitHubHonorTier.supporter;
    }
    return GitHubHonorTier.none;
  }

  /// 是否同时具备代码贡献与捐赠支持（或作者特判）。
  bool get isCoCreator => isMaintainer || (hasCodeHonor && hasDonationHonor);

  /// 对外展示的最高主身份等级。
  GitHubHonorTier get primaryTier {
    if (isCoCreator) return GitHubHonorTier.coCreator;
    if (hasCodeHonor) return codeTier;
    if (hasDonationHonor) return donationTier;
    if (starredMainRepo) return GitHubHonorTier.stargazer;
    return GitHubHonorTier.none;
  }

  /// 判断用户是否已达成指定荣誉等级（用于荣誉体系总览高亮）。
  bool hasUnlockedTier(GitHubHonorTier tier) {
    if (isMaintainer) return tier != GitHubHonorTier.none;
    return switch (tier) {
      GitHubHonorTier.none => true,
      GitHubHonorTier.stargazer =>
        starredMainRepo || hasCodeHonor || hasDonationHonor,
      GitHubHonorTier.builder => hasCodeHonor,
      GitHubHonorTier.coreContributor =>
        codeTier == GitHubHonorTier.coreContributor,
      GitHubHonorTier.supporter => hasDonationHonor,
      GitHubHonorTier.goldPatron =>
        donationTier == GitHubHonorTier.goldPatron ||
            donationTier == GitHubHonorTier.hiveGuardian,
      GitHubHonorTier.hiveGuardian =>
        donationTier == GitHubHonorTier.hiveGuardian,
      GitHubHonorTier.coCreator => isCoCreator,
    };
  }

  /// 是否有资格在分享海报上加盖落款印（代码贡献者、捐赠者或作者）。
  bool get hasPosterChopHonor =>
      isCoCreator || hasCodeHonor || hasDonationHonor;

  /// 已解锁的社区典藏皮肤 ID 集合。
  Set<String> get unlockedCommunitySkinIds {
    if (isCoCreator) {
      return kAllCommunitySkinIds;
    }
    return {
      if (hasCodeHonor) kCommunitySkinWoodblockLamp,
      if (hasDonationHonor) kCommunitySkinHoneyJar,
    };
  }

  GitHubCommunityProfile copyWith({
    GitHubRateLimit? rateLimit,
  }) =>
      GitHubCommunityProfile(
        login: login,
        displayName: displayName,
        avatarUrl: avatarUrl,
        isMaintainer: isMaintainer,
        starredMainRepo: starredMainRepo,
        contributions: contributions,
        donation: donation,
        donationThresholds: donationThresholds,
        rateLimit: rateLimit ?? this.rateLimit,
        fetchedAt: fetchedAt,
      );

  Map<String, dynamic> toJson() => {
        'login': login,
        if (displayName != null) 'displayName': displayName,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        'isMaintainer': isMaintainer,
        'starredMainRepo': starredMainRepo,
        'contributions': [for (final c in contributions) c.toJson()],
        if (donation != null) 'donation': donation!.toJson(),
        'donationThresholds': donationThresholds.toJson(),
        if (rateLimit != null) 'rateLimit': rateLimit!.toJson(),
        'fetchedAt': fetchedAt.millisecondsSinceEpoch,
      };

  factory GitHubCommunityProfile.fromJson(Map<String, dynamic> json) {
    final login = json['login']?.toString() ?? '';
    final isMaintainer = (json['isMaintainer'] as bool? ?? false) ||
        kBuiltInMaintainerLogins.contains(login.toLowerCase());
    final rawContributions = json['contributions'] as List? ?? const [];
    return GitHubCommunityProfile(
      login: login,
      displayName: json['displayName']?.toString(),
      avatarUrl: json['avatarUrl']?.toString(),
      isMaintainer: isMaintainer,
      starredMainRepo: json['starredMainRepo'] as bool? ?? false,
      contributions: [
        for (final item in rawContributions)
          if (item is Map)
            GitHubRepoContribution.fromJson(Map<String, dynamic>.from(item))
      ],
      donation: json['donation'] is Map
          ? GitHubDonationInfo.fromJson(
              Map<String, dynamic>.from(json['donation'] as Map))
          : null,
      donationThresholds: json['donationThresholds'] is Map
          ? GitHubDonationThresholds.fromJson(
              Map<String, dynamic>.from(json['donationThresholds'] as Map))
          : const GitHubDonationThresholds(),
      rateLimit: json['rateLimit'] is Map
          ? GitHubRateLimit.fromJson(
              Map<String, dynamic>.from(json['rateLimit'] as Map))
          : null,
      fetchedAt: json['fetchedAt'] is num
          ? DateTime.fromMillisecondsSinceEpoch(
              (json['fetchedAt'] as num).toInt())
          : DateTime.now(),
    );
  }
}

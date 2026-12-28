import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../providers/ai_provider_config.dart';

/// 当前 AI 隐私"告知+同意"文案版本。文案实质变更时 +1,可强制用户重新同意。
const int kAiPrivacyConsentVersion = 1;

/// Granular per-(scene, providerId, endpoint) cloud sharing consent record.
///
/// Stored strictly on-device; never synced or exported.
class AiSceneConsentGrant {
  const AiSceneConsentGrant({
    required this.scene,
    required this.providerId,
    required this.endpoint,
    required this.grantedAt,
  });

  final AICapabilityType scene;
  final String providerId;
  final String endpoint;
  final DateTime grantedAt;

  static String keyFor({
    required AICapabilityType scene,
    required String providerId,
    required String endpoint,
  }) =>
      '${scene.name}|$providerId|${endpoint.trim().toLowerCase()}';

  String get grantKey =>
      keyFor(scene: scene, providerId: providerId, endpoint: endpoint);

  factory AiSceneConsentGrant.fromJson(Map<String, dynamic> json) {
    final rawScene = json['scene'] as String? ?? 'chat';
    final scene = AICapabilityType.values.firstWhere(
      (s) => s.name == rawScene,
      orElse: () => AICapabilityType.chat,
    );
    return AiSceneConsentGrant(
      scene: scene,
      providerId: json['providerId'] as String? ?? '',
      endpoint: json['endpoint'] as String? ?? '',
      grantedAt: DateTime.tryParse(json['grantedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => {
        'scene': scene.name,
        'providerId': providerId,
        'endpoint': endpoint,
        'grantedAt': grantedAt.toIso8601String(),
      };
}

/// AI 第三方数据共享"告知+同意"的持久化存取(纯逻辑,便于单测)。
///
/// 仅本机授权状态:不入库、不参与云同步。
class AiPrivacyConsentStore {
  AiPrivacyConsentStore._();

  static const String prefsKey = 'ai_privacy_consent_version';
  static const String sceneGrantsPrefsKey = 'ai_privacy_consent_grants_v1';

  /// 已同意的文案版本;从未同意返回 0。
  static Future<int> readVersion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(prefsKey) ?? 0;
  }

  /// 是否已对**当前**文案版本同意。
  static Future<bool> isConsented() async {
    return await readVersion() >= kAiPrivacyConsentVersion;
  }

  /// 记录用户对当前文案版本的同意。
  static Future<void> accept() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(prefsKey, kAiPrivacyConsentVersion);
  }

  /// Reads all device-local per-scene/provider/endpoint grants.
  static Future<Map<String, AiSceneConsentGrant>> readSceneGrants() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(sceneGrantsPrefsKey);
    if (raw == null || raw.isEmpty) return <String, AiSceneConsentGrant>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return <String, AiSceneConsentGrant>{};
      }
      final result = <String, AiSceneConsentGrant>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map) {
          final grant = AiSceneConsentGrant.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
          if (grant.providerId.isNotEmpty) {
            result[entry.key] = grant;
          }
        }
      }
      return result;
    } catch (_) {
      return <String, AiSceneConsentGrant>{};
    }
  }

  /// Whether the user has consented to send [scene] data to [providerId] at
  /// [endpoint] on this device.
  static Future<bool> hasSceneGrant({
    required AICapabilityType scene,
    required String providerId,
    required String endpoint,
  }) async {
    if (providerId == AIServiceProviderConfig.onDeviceId) return true;
    final grants = await readSceneGrants();
    final key = AiSceneConsentGrant.keyFor(
      scene: scene,
      providerId: providerId,
      endpoint: endpoint,
    );
    return grants.containsKey(key);
  }

  /// Records device-local consent for [scene] + [providerId] + [endpoint] and
  /// also marks the global consent version accepted.
  static Future<void> acceptForScene({
    required AICapabilityType scene,
    required String providerId,
    required String endpoint,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(prefsKey, kAiPrivacyConsentVersion);
    if (providerId == AIServiceProviderConfig.onDeviceId) return;
    final grants = await readSceneGrants();
    final grant = AiSceneConsentGrant(
      scene: scene,
      providerId: providerId,
      endpoint: endpoint.trim(),
      grantedAt: DateTime.now(),
    );
    grants[grant.grantKey] = grant;
    await prefs.setString(
      sceneGrantsPrefsKey,
      jsonEncode({
        for (final entry in grants.entries) entry.key: entry.value.toJson(),
      }),
    );
  }

  /// Clears stored grants for a deleted or modified provider.
  static Future<void> revokeForProvider(String providerId) async {
    final prefs = await SharedPreferences.getInstance();
    final grants = await readSceneGrants();
    grants.removeWhere((_, value) => value.providerId == providerId);
    await prefs.setString(
      sceneGrantsPrefsKey,
      jsonEncode({
        for (final entry in grants.entries) entry.key: entry.value.toJson(),
      }),
    );
  }
}

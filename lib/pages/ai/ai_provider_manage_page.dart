import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/providers/ai_provider_config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/ai_config_providers.dart';
import '../shared/scaffold/widgets/page_scaffold.dart';
import 'providers/ai_provider_library_page.dart';
import 'providers/bindings/ai_provider_catalog.dart';
import 'providers/bindings/ai_provider_editor.dart';

export 'providers/bindings/ai_provider_catalog.dart'
    show aiProviderListRefreshProvider, aiProvidersProvider;
export 'providers/controllers/ai_provider_editor_controller.dart'
    show TestStatus;

class AIProviderManagePage extends ConsumerWidget {
  const AIProviderManagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);

    void refreshLists() {
      ref.read(aiProviderListRefreshProvider.notifier).state++;
      ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
      ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
    }

    Future<void> openLibrary() async {
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => const AIProviderLibraryPage(),
        ),
      );
      if (changed == true && context.mounted) {
        refreshLists();
      }
    }

    Future<void> editProvider(AIServiceProviderConfig provider) async {
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => AIProviderConfigPage(provider: provider),
        ),
      );
      if (changed == true && context.mounted) {
        refreshLists();
      }
    }

    return V4PageScaffold(
      body: Column(
        children: [
          BeePageHeader(
            title: l.aiProviderManageTitle,
            leading: const BackButton(),
            actions: [
              BeeIconButton(
                label: l.aiProviderAdd,
                icon: const BeeLineIcon('Plus'),
                onPressed: openLibrary,
              ),
            ],
          ),
          Expanded(
            child: AIProviderCatalog(
              onEdit: editProvider,
              onAdd: openLibrary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Preserved public dialog entry for callers embedding the configuration dialog.
class AIProviderEditPage extends StatelessWidget {
  const AIProviderEditPage({super.key, this.provider});
  final AIServiceProviderConfig? provider;

  @override
  Widget build(BuildContext context) => AIProviderEditor(provider: provider);
}

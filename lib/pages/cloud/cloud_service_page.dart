import 'package:flutter/material.dart';
import 'configuration/bindings/cloud_configuration_controls.dart';

class CloudServicePage extends StatelessWidget {
  const CloudServicePage(
      {super.key, this.initialTab, this.openWebdavConfiguration = false});
  final String? initialTab;
  final bool openWebdavConfiguration;
  @override
  Widget build(BuildContext context) => CloudConfigurationControls(
      initialTab: initialTab, openWebdavConfiguration: openWebdavConfiguration);
}

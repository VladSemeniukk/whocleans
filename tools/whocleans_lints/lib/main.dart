import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/domain_layer_imports.dart';

/// The analyzer loads this top-level variable to start the plugin.
final plugin = WhocleansLintsPlugin();

class WhocleansLintsPlugin extends Plugin {
  @override
  String get name => 'whocleans_lints';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(DomainLayerImports());
  }
}

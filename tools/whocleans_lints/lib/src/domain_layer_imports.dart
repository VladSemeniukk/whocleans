import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Packages the domain layer must not depend on (see docs/architecture.md).
const _forbiddenPackages = [
  'flutter',
  'material_ui',
  'cupertino_ui',
  'cloud_firestore',
  'json_annotation',
];

/// Every Firebase package: `firebase_core`, `firebase_auth` and so on.
const _forbiddenPrefix = 'package:firebase_';

/// Keeps `lib/**/domain/` pure Dart: no Flutter, Firebase or json_annotation.
class DomainLayerImports extends AnalysisRule {
  DomainLayerImports()
    : super(
        name: 'domain_layer_imports',
        description: 'The domain layer must stay pure Dart.',
      );

  static const LintCode code = LintCode(
    'domain_layer_imports',
    "The domain layer can't import '{0}'.",
    correctionMessage:
        'Keep domain pure Dart: move this code to data/ or presentation/.',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (!_isInDomainLayer(context)) return;
    registry.addImportDirective(this, _Visitor(this));
  }

  /// True for files under `lib/`, inside any `domain` folder.
  static bool _isInDomainLayer(RuleContext context) {
    if (!context.isInLibDir) return false;
    final file = context.definingUnit.file;
    final segments = file.provider.pathContext.split(file.path);
    final libIndex = segments.lastIndexOf('lib');
    return segments.skip(libIndex + 1).contains('domain');
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.uri.stringValue;
    if (uri == null) return;
    final isForbidden =
        uri.startsWith(_forbiddenPrefix) ||
        _forbiddenPackages.any((name) => uri.startsWith('package:$name/'));
    if (isForbidden) {
      rule.reportAtNode(node.uri, arguments: [uri]);
    }
  }
}

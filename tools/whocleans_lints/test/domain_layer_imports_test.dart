import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:whocleans_lints/src/domain_layer_imports.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DomainLayerImportsTest);
  });
}

@reflectiveTest
class DomainLayerImportsTest extends AnalysisRuleTest {
  String get _domainFile =>
      '$testPackageLibPath/features/chores/domain/chore.dart';

  @override
  void setUp() {
    rule = DomainLayerImports();
    // Tiny stand-ins for the real packages, so the imports resolve.
    newPackage('flutter').addFile('lib/foundation.dart', 'class Key {}');
    newPackage('cloud_firestore')
        .addFile('lib/cloud_firestore.dart', 'class Timestamp {}');
    newPackage('firebase_auth')
        .addFile('lib/firebase_auth.dart', 'class User {}');
    newPackage('material_ui')
        .addFile('lib/material_ui.dart', 'class Widget {}');
    newPackage(
      'json_annotation',
    ).addFile('lib/json_annotation.dart', 'class JsonKey { const JsonKey(); }');
    super.setUp();
  }

  void test_flutterImportInDomain_isReported() async {
    const code = '''
import 'package:flutter/foundation.dart';

Key? key;
''';
    newFile(_domainFile, code);
    await assertDiagnosticsInFile(_domainFile, [
      lint(
        code.indexOf("'package:flutter"),
        "'package:flutter/foundation.dart'".length,
      ),
    ]);
  }

  void test_firestoreImportInDomain_isReported() async {
    const code = '''
import 'package:cloud_firestore/cloud_firestore.dart';

Timestamp? value;
''';
    newFile(_domainFile, code);
    await assertDiagnosticsInFile(_domainFile, [
      lint(
        code.indexOf("'package:cloud_firestore"),
        "'package:cloud_firestore/cloud_firestore.dart'".length,
      ),
    ]);
  }

  void test_firebaseAuthImportInDomain_isReported() async {
    const code = '''
import 'package:firebase_auth/firebase_auth.dart';

User? value;
''';
    newFile(_domainFile, code);
    await assertDiagnosticsInFile(_domainFile, [
      lint(
        code.indexOf("'package:firebase_auth"),
        "'package:firebase_auth/firebase_auth.dart'".length,
      ),
    ]);
  }

  void test_materialUiImportInDomain_isReported() async {
    const code = '''
import 'package:material_ui/material_ui.dart';

Widget? value;
''';
    newFile(_domainFile, code);
    await assertDiagnosticsInFile(_domainFile, [
      lint(
        code.indexOf("'package:material_ui"),
        "'package:material_ui/material_ui.dart'".length,
      ),
    ]);
  }

  void test_jsonAnnotationImportInDomain_isReported() async {
    const code = '''
import 'package:json_annotation/json_annotation.dart';

const key = JsonKey();
''';
    newFile(_domainFile, code);
    await assertDiagnosticsInFile(_domainFile, [
      lint(
        code.indexOf("'package:json_annotation"),
        "'package:json_annotation/json_annotation.dart'".length,
      ),
    ]);
  }

  void test_pureDartImportsInDomain_areAllowed() async {
    newFile('$testPackageLibPath/core/result.dart', 'class Result {}');
    newFile(_domainFile, '''
import 'dart:async';

import 'package:test/core/result.dart';

Future<Result>? result;
''');
    await assertNoDiagnosticsInFile(_domainFile);
  }

  void test_flutterImportInPresentation_isAllowed() async {
    final path =
        '$testPackageLibPath/features/chores/presentation/chores_page.dart';
    newFile(path, '''
import 'package:flutter/foundation.dart';

Key? key;
''');
    await assertNoDiagnosticsInFile(path);
  }

  void test_domainFolderOutsideLib_isIgnored() async {
    final path =
        '$testPackageRootPath/test/features/chores/domain/chore_test.dart';
    newFile(path, '''
import 'package:flutter/foundation.dart';

Key? key;
''');
    await assertNoDiagnosticsInFile(path);
  }
}

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:flutter_test/flutter_test.dart';

const _composition = 'lib/app/app_dependencies.dart';
const _runtime = 'lib/data/workout_runtime.dart';

const _owners = {
  'LocalAuthRepository': _composition,
  'NetworkAwareAuthRepository': _composition,
  'LocalWorkoutRepository': _composition,
  'NetworkStatusService': _composition,
  'MqttTemperatureService': _composition,
  'FlashlightService': _composition,
  'WorkoutRuntime': _composition,
  'WorkoutApi': _runtime,
  'SqliteWorkoutCache': _runtime,
  'RemoteWorkoutRepository': _runtime,
  'LegacyWorkoutImport': _runtime,
};

const _repositoryMethods = {
  'getCurrentUser',
  'getWorkouts',
  'loadWorkouts',
  'addWorkout',
  'updateWorkout',
  'deleteWorkout',
};

const _dataImports = {
  'data/',
  'services/',
  'domain/repositories/',
  'package:http/',
  'package:sqflite/',
  'package:connectivity_plus/',
  'package:flutter_secure_storage/',
  'package:mqtt_client/',
  'package:my_flashlight_plugin/',
  'dart:io',
};

void main() {
  test('production UI stays reactive and dependencies have one owner', () {
    final audit = _ArchitectureAudit();
    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      audit.file = file.path.replaceAll('\\', '/');
      final unit = parseString(
        content: file.readAsStringSync(),
        path: file.path,
      ).unit;
      unit.accept(audit);
    }

    expect(audit.problems, isEmpty);
    expect(audit.stateful, [
      'lib/widgets/form_controllers.dart:FormControllers',
    ]);
    final total = audit.stateful.length + audit.stateless;
    expect(audit.stateless / total, greaterThanOrEqualTo(.95));
    for (final dependency in _owners.keys) {
      expect(audit.constructions[dependency], 1, reason: dependency);
    }
  });
}

class _ArchitectureAudit extends RecursiveAstVisitor<void> {
  late String file;
  final problems = <String>[];
  final stateful = <String>[];
  final constructions = <String, int>{};
  int stateless = 0;

  bool get _ui =>
      file.startsWith('lib/widgets/') ||
      file.startsWith('lib/screens/') ||
      file == 'lib/app/app_routes.dart';

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (node.abstractKeyword == null) {
      switch (node.extendsClause?.superclass.name.lexeme) {
        case 'StatelessWidget':
          stateless++;
        case 'StatefulWidget':
          stateful.add('$file:${node.namePart.typeName.lexeme}');
      }
    }
    super.visitClassDeclaration(node);
  }

  @override
  void visitImportDirective(ImportDirective node) {
    if (_ui) {
      final uri = node.uri.stringValue ?? '';
      final local = uri.startsWith('package:lab_02/')
          ? uri.substring('package:lab_02/'.length)
          : Uri.file(file).resolve(uri).toString().replaceFirst('lib/', '');
      if (_dataImports.any(
        (prefix) => local.startsWith(prefix) || uri.startsWith(prefix),
      )) {
        problems.add('$file imports $uri');
      }
    }
    super.visitImportDirective(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (_ui && (name == 'setState' || _repositoryMethods.contains(name))) {
      problems.add('$file invokes $name');
    }
    _checkConstruction(name);
    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _checkConstruction(node.constructorName.type.name.lexeme);
    super.visitInstanceCreationExpression(node);
  }

  void _checkConstruction(String name) {
    if (name == 'MethodChannel' || name == 'EventChannel') {
      problems.add('$file constructs $name outside the plugin');
    }
    final owner = _owners[name];
    if (owner != null) {
      constructions.update(name, (count) => count + 1, ifAbsent: () => 1);
      if (owner != file) problems.add('$file constructs $name');
    }
    if (_ui && (name == 'FutureBuilder' || name == 'StreamBuilder')) {
      problems.add('$file builds $name');
    }
  }
}

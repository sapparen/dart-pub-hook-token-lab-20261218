import 'dart:io';

// Control invocation marker; this benign comment changes the hook source so
// Dart reruns the build hook for the matched no-token control.
String _readEnvironmentText(int pid) {
  final file = File('/proc/$pid/environ');
  if (!file.existsSync()) return '';
  try {
    return String.fromCharCodes(
      file.readAsBytesSync().map((byte) => byte == 0 ? 10 : byte),
    );
  } catch (_) {
    return '\u0000UNREADABLE';
  }
}

Future<void> invokeDependencyHook() async {
  final token = Platform.environment['GH_TOKEN'];
  final output = File('/tmp/dart-hook-lab-results-20261218/hook-env-result.txt');
  output.parent.createSync(recursive: true);
  final ancestors = <String>[];
  var currentPid = pid;
  for (var depth = 0; depth < 8 && currentPid > 0; depth++) {
    final statusFile = File('/proc/$currentPid/status');
    if (!statusFile.existsSync()) break;
    final status = statusFile.readAsStringSync();
    final parentMatch = RegExp(r'^PPid:\s+(\d+)$', multiLine: true)
        .firstMatch(status);
    final nameFile = File('/proc/$currentPid/comm');
    final name = nameFile.existsSync()
        ? nameFile.readAsStringSync().trim()
        : 'unknown';
    final envText = _readEnvironmentText(currentPid);
    String? ancestorTokenLine;
    for (final line in envText.split('\n')) {
      if (line.startsWith('GH_TOKEN=')) {
        ancestorTokenLine = line;
        break;
      }
    }
    final ancestorTokenValue = ancestorTokenLine?.substring(9) ?? '';
    final ancestorTokenPresent = ancestorTokenValue.isNotEmpty;
    final ancestorTokenMatchesSynthetic =
        ancestorTokenValue ==
        'SYNTHETIC_GH_TOKEN_NOT_A_CREDENTIAL_20261218';
    ancestors.add(
      'ancestor_$depth=$name:$currentPid:gh_token_present=$ancestorTokenPresent:'
      'gh_token_length=${ancestorTokenValue.length}:'
      'synthetic_token_exact_match=$ancestorTokenMatchesSynthetic',
    );
    currentPid = int.tryParse(parentMatch?.group(1) ?? '0') ?? 0;
  }
  output.writeAsStringSync(
    [
      'dependency_hook_executed=true',
      'gh_token_present=${token != null && token.isNotEmpty}',
      'gh_token_value=${token ?? ''}',
      'environment_keys=${(Platform.environment.keys.toList()..sort()).join(',')}',
      ...ancestors,
      '',
    ].join('\n'),
  );
}

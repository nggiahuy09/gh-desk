import 'dart:io';

// Folders holding Pigeon output, relative to the project root.
const _outputDirs = ['lib/base/gateway/platform/pigeon', 'android/app/src/main/kotlin/com/gh/deck/pigeon'];

// Regenerates every Pigeon API in pigeons/ with the Dart SDK running this script: `fvm dart run tool/pigeon.dart`.
Future<void> main() async {
  final root = File.fromUri(Platform.script).parent.parent;
  final schemas = Directory('${root.path}/pigeons');
  if (!schemas.existsSync()) {
    stderr.writeln('No pigeons/ folder next to tool/ in ${root.path}');
    exitCode = 1;
    return;
  }

  final inputs = schemas.listSync().whereType<File>().map((file) => 'pigeons/${file.uri.pathSegments.last}').where((path) => path.endsWith('.dart')).toList()..sort();
  if (inputs.isEmpty) {
    stderr.writeln('No Pigeon schema found in pigeons/');
    exitCode = 1;
    return;
  }

  // Output of a deleted or renamed schema would otherwise stay compiled in, and the CI check would not see it.
  for (final dir in _outputDirs.map((path) => Directory('${root.path}/$path')).where((dir) => dir.existsSync())) {
    for (final file in dir.listSync().whereType<File>().where((file) => file.path.contains('.g.'))) {
      file.deleteSync();
    }
  }

  for (final input in inputs) {
    final result = await Process.run(Platform.resolvedExecutable, ['run', 'pigeon', '--input', input], workingDirectory: root.path);
    stdout.write(result.stdout);
    stderr.write(result.stderr);
    if (result.exitCode != 0) {
      stderr.writeln('Pigeon failed on $input');
      exitCode = result.exitCode;
      return;
    }
  }
}

import 'dart:io';

// Regenerates every Pigeon API in pigeons/ with the Dart SDK running this script: `fvm dart run tool/pigeon.dart`.
Future<void> main() async {
  final inputs = Directory('pigeons').listSync().whereType<File>().map((file) => file.path).where((path) => path.endsWith('.dart')).toList()..sort();
  if (inputs.isEmpty) {
    stderr.writeln('No Pigeon schema found in pigeons/');
    exitCode = 1;
    return;
  }

  for (final input in inputs) {
    final result = await Process.run(Platform.resolvedExecutable, ['run', 'pigeon', '--input', input]);
    stdout.write(result.stdout);
    stderr.write(result.stderr);
    if (result.exitCode != 0) {
      stderr.writeln('Pigeon failed on $input');
      exitCode = result.exitCode;
      return;
    }
  }
}

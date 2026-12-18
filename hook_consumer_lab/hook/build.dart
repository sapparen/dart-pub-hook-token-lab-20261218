import 'package:hook_dependency/hook_dependency.dart';
import 'package:hooks/hooks.dart';

Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    await invokeDependencyHook();
  });
}

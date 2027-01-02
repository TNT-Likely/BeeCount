import 'dart:io';

// 在临时 Git 仓库中走真实命令、退出状态和 Actions 摘要，无需 Flutter 或网络。
void main() {
  final dir = Directory.systemTemp.createTempSync('architecture-check-');
  final script = Platform.script.resolve('check.dart').toFilePath();
  final summary = File('${dir.path}/summary.md');

  ProcessResult run(String executable, List<String> args) =>
      Process.runSync(executable, args,
          workingDirectory: dir.path,
          includeParentEnvironment: false,
          environment: {
            'PATH': Platform.environment['PATH']!,
            'HOME': dir.path,
            'GITHUB_STEP_SUMMARY': summary.path,
          });

  void git(List<String> args) {
    final result = run('git', [
      '-c',
      'user.name=Fixture',
      '-c',
      'user.email=fixture@example.invalid',
      ...args
    ]);
    if (result.exitCode != 0) throw StateError(result.stderr);
  }

  void write(String path, String content) {
    File('${dir.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  void check(String name, List<String> args, int code, List<String> expected) {
    summary.writeAsStringSync('');
    final result = run(Platform.resolvedExecutable, [script, ...args]);
    final report = summary.readAsStringSync();
    if (result.exitCode != code || !expected.every(report.contains)) {
      throw StateError(
          '$name 退出 ${result.exitCode}\n${result.stdout}\n${result.stderr}\n$report');
    }
    print('通过 $name');
  }

  try {
    git(['init', '-q']);
    write('lib/main.dart', 'void main() {}');
    write('lib/pages/home.dart', 'class Home {}');
    git(['add', '.']);
    git(['commit', '-qm', 'base']);
    const file = 'lib/providers/含 空格.dart';
    write(file, "import '../pages/home.dart';");
    write('.gitattributes', 'lib/providers/** export-ignore\n');
    git(['add', 'lib', '.gitattributes']);
    git(['commit', '-qm', 'candidate']);

    // 工作区内容与提交故意不同。Git 对比必须使用原始对象。
    write(file, '// 已移除');
    check('候选提交不受工作区或归档排除影响', ['HEAD^', 'HEAD'], 1, ['拦截 1', 'R01', file]);
    check('旧依赖已移除', ['HEAD'], 0, ['拦截 0', '移除 1', file]);
    write('lib/utils/untracked.dart', '// 新文件');
    check('本地未跟踪文件也受约束', ['HEAD^'], 1, ['PATH', 'untracked.dart']);
    write(file, 'void broken(');
    check('语法错误拒绝放行', ['HEAD'], 2, []);
    check('缺少基准拒绝放行', ['missing-ref'], 2, []);
  } finally {
    dir.deleteSync(recursive: true);
  }
}

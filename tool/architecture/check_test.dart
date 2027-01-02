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
    write('.gitignore', 'lib/utils/\nlib/modules/\n');
    write('lib/utils/untracked.dart', '// 新文件');
    File('${dir.path}/lib/pages/home.dart').deleteSync();
    check('工作区包含被忽略的新文件，排除已删除的文件', ['HEAD^'], 1,
        ['拦截 1', 'PATH', 'untracked.dart']);
    write(file, 'void broken(');
    check('语法错误拒绝放行', ['HEAD'], 2, []);
    check('缺少基准拒绝放行', ['missing-ref'], 2, []);

    const recording = 'lib/modules/recording/recording.dart';
    const amount = 'lib/modules/recording/domain/amount.dart';
    const renamed = 'lib/modules/recording/domain/金额 规则.dart';
    write(recording, "export 'domain/amount.dart';");
    write(amount, "import 'dart:io';");
    write('.gitattributes', 'lib/modules/** export-ignore\n');
    git(['add', '-f', recording, amount, '.gitignore', '.gitattributes']);
    git(['commit', '-qm', 'add domain']);
    git(['mv', amount, renamed]);
    check('提交中新增的领域文件必须扫描，即使本地已重命名', ['HEAD^', 'HEAD'], 1,
        ['拦截 1', 'R02', amount, 'dart:io']);
    git(['commit', '-qm', 'rename domain']);
    check('等量重命名分别核验新旧路径', ['HEAD^', 'HEAD'], 1,
        ['拦截 1', '移除 1', 'R02', amount, renamed]);
    git(['rm', recording]);
    git(['commit', '-qm', 'remove module entry']);
    check('删除公开入口不能留下无入口的业务模块', ['HEAD^', 'HEAD'], 1,
        ['拦截 1', 'PATH', recording, renamed]);

    const service = 'lib/services/platform/share.dart';
    const util = 'lib/utils/old.dart';
    write(service, "import 'dart:io';");
    write(util, 'void format() {}');
    git(['add', '-f', service, util]);
    git(['commit', '-qm', 'existing utility']);
    write(util, "import 'dart:math';");
    write(service, "import '../../pages/home.dart';");
    write(
        'lib/pages/summary.dart', "import 'package:beecount/utils/old.dart';");
    git(['add', '-f', service, util, 'lib/pages/summary.dart']);
    git(['commit', '-qm', 'new dependencies']);
    check('旧工具可原地修复，服务反向依赖和新增工具调用各拦一次', ['HEAD^', 'HEAD'], 1,
        ['拦截 2', 'R13', service, 'R14', 'lib/pages/summary.dart', util]);
    check('移除两处越界后可通过', ['HEAD', 'HEAD^'], 0, ['拦截 0', '移除 2', 'R13', 'R14']);
  } finally {
    dir.deleteSync(recursive: true);
  }
}

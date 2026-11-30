// ignore_for_file: avoid_print
import 'dart:io';

/// Renames the template into a new app.
///
///   dart run tool/rename_project.dart --name my_app --id com.acme.myapp --label "My App"
///   dart run tool/rename_project.dart --name my_app --id com.acme.myapp --label "My App" --dry-run
///
/// Updates: pubspec name, `package:` imports, Android applicationId/namespace,
/// MainActivity package + folder, app label, iOS bundle ids and display name.
/// Web / Windows names are left alone (remove those platforms if unused).
/// Commit first and review `git diff` afterwards.
void main(List<String> args) {
  final o = _parseArgs(args);
  final name = o['name'];
  final id = o['id'];
  final label = o['label'];
  final dry = o.containsKey('dry-run');

  if (name == null || id == null || label == null) {
    _usage();
    exit(64);
  }
  if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name)) {
    _fail('--name must be snake_case, e.g. my_app');
  }
  if (!RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(id)) {
    _fail('--id must look like com.company.app');
  }
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    _fail('Run from the project root (pubspec.yaml not found).');
  }

  final oldName = RegExp(r'^name:\s*(\S+)', multiLine: true)
      .firstMatch(pubspec.readAsStringSync())
      ?.group(1);

  if (oldName == null) {
    _fail('Could not read package name from pubspec.yaml');
  }

  final r = _Renamer(dry);
  print(dry
      ? 'DRY RUN - no files will be changed.\n'
      : 'Renaming $oldName -> $name ...\n');

  // 1. pubspec + Dart imports
  r.edit(
      pubspec,
      (s) => s.replaceFirst(
          RegExp(r'^name:\s*\S+', multiLine: true), 'name: $name'));
  for (final dir in ['lib', 'test', 'integration_test']) {
    final d = Directory(dir);
    if (!d.existsSync()) continue;
    for (final f in d.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      r.edit(f, (s) => s.replaceAll('package:$oldName/', 'package:$name/'));
    }
  }

  // 2. Android
  final gradle = [
    File('android/app/build.gradle.kts'),
    File('android/app/build.gradle'),
  ].where((f) => f.existsSync()).firstOrNull;

  if (gradle != null) {
    final src = gradle.readAsStringSync();
    final oldAppId =
        RegExp(r'applicationId\s*=?\s*"([^"]+)"').firstMatch(src)?.group(1);
    final oldNs =
        RegExp(r'namespace\s*=?\s*"([^"]+)"').firstMatch(src)?.group(1);

    String swapIds(String s) {
      var out = s;
      if (oldNs != null) out = out.replaceAll(oldNs, id);
      if (oldAppId != null) out = out.replaceAll(oldAppId, id);
      return out;
    }

    r.edit(gradle, swapIds);
    for (final variant in ['main', 'debug', 'profile']) {
      r.edit(File('android/app/src/$variant/AndroidManifest.xml'), (s) {
        var out = swapIds(s);
        if (variant == 'main') {
          out = out.replaceFirst(
              RegExp(r'android:label="[^"]*"'), 'android:label="$label"');
        }
        return out;
      });
    }
    _moveMainActivity(r, id);
  } else {
    print('Android: build.gradle(.kts) not found, skipped.');
  }

  // 3. iOS
  r.edit(File('ios/Runner.xcodeproj/project.pbxproj'), (s) {
    return s.replaceAllMapped(RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);'),
        (m) {
      final v = m.group(1)!;
      return 'PRODUCT_BUNDLE_IDENTIFIER = ${v.endsWith('.RunnerTests') ? '$id.RunnerTests' : id};';
    });
  });
  r.edit(File('ios/Runner/Info.plist'), (s) {
    return s.replaceAllMapped(
      RegExp(
          r'(<key>(?:CFBundleDisplayName|CFBundleName)</key>\s*<string>)[^<]*(</string>)'),
      (m) => '${m[1]}$label${m[2]}',
    );
  });

  print('\n${r.changed} file(s) ${dry ? 'would change' : 'changed'}.');
  if (!dry) {
    print('Next: flutter clean && flutter pub get, then review `git diff`.');
    print(
        'Also update README.md, web/ and windows/ names if you keep those platforms.');
  }
}

String _n(String p) => p.replaceAll('\\', '/');

void _moveMainActivity(_Renamer r, String newId) {
  for (final lang in ['kotlin', 'java']) {
    final root = Directory('android/app/src/main/$lang');
    if (!root.existsSync()) continue;
    for (final f in root.listSync(recursive: true).whereType<File>()) {
      final base = _n(f.path).split('/').last;
      if (base != 'MainActivity.kt' && base != 'MainActivity.java') continue;

      final updated = f.readAsStringSync().replaceFirst(
          RegExp(r'^package\s+[\w.]+', multiLine: true), 'package $newId');
      final target =
          File('${_n(root.path)}/${newId.replaceAll('.', '/')}/$base');

      if (_n(target.path) == _n(f.path)) {
        r.edit(f, (_) => updated);
        continue;
      }
      print(
          '${r.dry ? '[dry-run] would move' : 'moved'}: ${f.path} -> ${target.path}');
      r.changed++;
      if (!r.dry) {
        target.parent.createSync(recursive: true);
        target.writeAsStringSync(updated);
        f.deleteSync();
        _pruneEmpty(f.parent, root);
      }
    }
  }
}

void _pruneEmpty(Directory dir, Directory stop) {
  var cur = dir;
  while (_n(cur.path) != _n(stop.path) &&
      cur.existsSync() &&
      cur.listSync().isEmpty) {
    final parent = cur.parent;
    cur.deleteSync();
    cur = parent;
  }
}

class _Renamer {
  _Renamer(this.dry);

  final bool dry;
  int changed = 0;

  void edit(File f, String Function(String) transform) {
    if (!f.existsSync()) return;
    final before = f.readAsStringSync();
    final after = transform(before);
    if (before == after) return;
    changed++;
    print('${dry ? '[dry-run] would update' : 'updated'}: ${f.path}');
    if (!dry) f.writeAsStringSync(after);
  }
}

Map<String, String> _parseArgs(List<String> args) {
  final out = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (!a.startsWith('--')) continue;
    final key = a.substring(2);
    if (key == 'dry-run') {
      out[key] = 'true';
    } else if (i + 1 < args.length) {
      out[key] = args[++i];
    }
  }
  return out;
}

void _usage() => print(
      'Usage: dart run tool/rename_project.dart --name <snake_case> --id <com.company.app> '
      '--label "<Display Name>" [--dry-run]',
    );

Never _fail(String msg) {
  stderr.writeln('Error: $msg');
  exit(1);
}

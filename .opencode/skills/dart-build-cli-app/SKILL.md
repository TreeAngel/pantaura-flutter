---
name: dart-build-cli-app
description: Arsitektur & pola aplikasi CLI Dart. Use when designing or implementing a Dart command-line app, argument parsing, commands, and exit codes.
---

# Dart CLI App

## Use when
- Membuat tool/command-line app Dart dengan beberapa perintah dan opsi.

## Workflow
1. `dart create -t console-full <name>` sebagai kerangka, atau tambahkan `package:args`.
2. Definisikan `ArgParser` per command; satu `Command` per subcommand (`package:args/command_runner.dart`).
3. Pisahkan `bin/` (entrypoint), `lib/src/commands/`, `lib/src/services/`.
4. Gunakan `stdout`/`stderr`, `exitCode`, dan `--help` bawaan; jangan `print()` untuk error.
5. Load konfigurasi dari env/flag (`String.fromEnvironment`, `--config`), jangan hardcode secret.
6. Uji parser dengan unit test; jalankan `dart analyze` sebelum rilis.

## Catatan proyek
- Proyek ini adalah aplikasi Flutter, bukan CLI — pakai skill ini hanya untuk script tooling.

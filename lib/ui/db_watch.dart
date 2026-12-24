import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../data/database.dart';

class DbWatch<T> extends StatefulWidget {
  const DbWatch({
    super.key,
    required this.streamFor,
    required this.builder,
    this.seed,
    this.replayKey,
  });

  final Stream<T> Function(AppDatabase database) streamFor;
  final Widget Function(BuildContext context, T data) builder;
  final T? seed;
  final Object? replayKey;

  @override
  State<DbWatch<T>> createState() => _DbWatchState<T>();
}

class _DbWatchState<T> extends State<DbWatch<T>> {
  StreamSubscription<T>? _subscription;
  AppDatabase? _database;
  Object? _replayKey;
  T? _data;
  var _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final database = AppScope.of(context);
    if (identical(database, _database) &&
        _replayKey == widget.replayKey &&
        _subscription != null) {
      return;
    }
    _database = database;
    _replayKey = widget.replayKey;
    _listen();
  }

  @override
  void didUpdateWidget(DbWatch<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.replayKey != widget.replayKey) {
      _replayKey = widget.replayKey;
      _listen();
    }
  }

  void _apply(int generation, T value) {
    if (!mounted || generation != _generation) return;
    void write() {
      if (!mounted || generation != _generation) return;
      setState(() => _data = value);
    }

    final phase = WidgetsBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => write());
      return;
    }
    write();
  }

  void _listen() {
    _subscription?.cancel();
    final generation = ++_generation;
    _subscription = widget.streamFor(_database!).listen((value) {
      _apply(generation, value);
    });
  }

  @override
  void dispose() {
    _generation++;
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data ?? widget.seed;
    if (data == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.4));
    }
    return widget.builder(context, data);
  }
}

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'root_context.g.dart';

@Riverpod(keepAlive: true)
class RootContext extends _$RootContext {
  BuildContext? context;

  RootContext({this.context});

  @override
  BuildContext? build() {
    return context;
  }
}

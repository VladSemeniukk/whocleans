import 'dart:async';

import 'package:flutter/services.dart';

import '../../gen/assets.gen.dart';

/// A short click that may play many times a second, each time at its own
/// volume. See TickSound.swift and TickSound.kt.
class TickSound {
  const TickSound();

  static const _channel = MethodChannel('dev.vladsemeniuk.whocleans/tick');

  void open() => _call('open', Assets.sounds.tick);

  /// [volume] is from 0 to 1.
  void tick(double volume) => _call('tick', volume);

  void close() => _call('close');

  /// Nobody waits for a sound, and without it the app works the same.
  static void _call(String method, [Object? argument]) => unawaited(
    _channel
        .invokeMethod<void>(method, argument)
        .catchError(
          (Object _) {},
          test: (e) => e is PlatformException || e is MissingPluginException,
        ),
  );
}

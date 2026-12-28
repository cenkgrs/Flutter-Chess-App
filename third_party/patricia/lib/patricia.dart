import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// The Patricia chess engine, spoken to in UCI.
///
/// There is one engine per process and it runs until the app is closed, so
/// there is nothing to dispose of and nothing to restart.
class Patricia {
  Patricia._(DynamicLibrary library)
      : _send = library.lookupFunction<Void Function(Pointer<Utf8>),
            void Function(Pointer<Utf8>)>('rok_engine_send'),
        _free = library.lookupFunction<Void Function(Pointer<Utf8>),
            void Function(Pointer<Utf8>)>('rok_engine_free') {
    final start = library.lookupFunction<
        Void Function(Pointer<NativeFunction<_NativeLine>>),
        void Function(Pointer<NativeFunction<_NativeLine>>)>('rok_engine_start');
    start(_listener.nativeFunction);
  }

  static Patricia? _instance;

  /// Starts the engine on first use. Throws where the library is missing.
  static Patricia get instance => _instance ??= Patricia._(Platform.isIOS
      ? DynamicLibrary.open('patricia.framework/patricia')
      : DynamicLibrary.open('libpatricia.so'));

  final void Function(Pointer<Utf8>) _send;
  final void Function(Pointer<Utf8>) _free;
  final _lines = StreamController<String>.broadcast();

  // The engine speaks from its own thread; the listener brings each line back
  // to this isolate.
  late final NativeCallable<_NativeLine> _listener =
      NativeCallable<_NativeLine>.listener(_receive);

  Stream<String> get lines => _lines.stream;

  void send(String command) {
    final text = command.toNativeUtf8();
    try {
      _send(text);
    } finally {
      malloc.free(text);
    }
  }

  void _receive(Pointer<Utf8> line) {
    final text = line.toDartString();
    _free(line);
    _lines.add(text);
  }
}

typedef _NativeLine = Void Function(Pointer<Utf8>);

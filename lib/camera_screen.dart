// STAGE 3: full-screen camera using the official `camera` package.
// Returns the photo as bytes (Uint8List) with Navigator.pop,
// or null if the user closes it.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'theme.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  /// Opens the camera and returns the photo bytes (or null).
  static Future<Uint8List?> takePhoto(BuildContext context) => Navigator.of(
    context,
  ).push<Uint8List>(MaterialPageRoute(builder: (_) => const CameraScreen()));

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _index = 0; // which camera (back / front)
  String? _error;
  bool _busy = false;
  bool _foreground = true;
  bool _opening = false;
  Future<void> _released = Future<void>.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start(0);
  }

  /// Opens camera number [index] and shows its preview.
  Future<void> _start(int index) async {
    if (_opening || !_foreground) return;
    if (!Platform.isAndroid) {
      setState(() => _error = 'Outfit capture is available on Android.');
      return;
    }

    _opening = true;
    _releaseController();
    setState(() => _error = null);
    CameraController? pending;
    try {
      await _released;
      if (!mounted || !_foreground) return;
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
        if (!mounted || !_foreground) return;
        if (_cameras.isEmpty) {
          setState(() => _error = 'No camera found on this device.');
          return;
        }
        final back = _cameras.indexWhere(
          (cam) => cam.lensDirection == CameraLensDirection.back,
        );
        if (back >= 0) index = back;
      }
      _index = index;
      final controller = pending = CameraController(
        _cameras[index],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      // Android can briefly mark the app inactive while it asks for permission.
      if (!mounted || !_foreground) return;
      setState(() => _controller = controller);
      pending = null;
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() {
        _error =
            error.code == 'CameraAccessDenied' ||
                error.code == 'CameraAccessDeniedWithoutPrompt'
            ? 'Camera permission was denied. Allow it in Settings > Apps.'
            : 'Camera error: ${error.description ?? error.code}';
      });
    } finally {
      try {
        await pending?.dispose();
      } finally {
        _opening = false;
        if (mounted && _foreground && _controller == null && _error == null) {
          unawaited(_start(_index));
        }
      }
    }
  }

  void _releaseController() {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      _released = _released.then((_) => controller.dispose());
    }
  }

  /// Takes the photo and sends the bytes back to the screen that opened us.
  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _busy) return;
    setState(() => _busy = true);
    try {
      final photo = await controller.takePicture();
      final bytes = await photo.readAsBytes();
      if (mounted && _foreground && identical(_controller, controller)) {
        Navigator.pop(context, bytes);
      }
    } on CameraException catch (error) {
      if (mounted && identical(_controller, controller)) {
        setState(
          () => _error =
              'Could not take photo: ${error.description ?? error.code}',
        );
      }
    } on FileSystemException {
      if (mounted && identical(_controller, controller)) {
        setState(() => _error = 'Could not read the captured photo.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground && _controller != null) {
      setState(_releaseController);
    } else if (_foreground && _controller == null && _error == null) {
      unawaited(_start(_index));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _releaseController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 14, bottom: 12),
              child: Eyebrow('Frame your whole fit', color: Colors.white70),
            ),
            Expanded(
              child: Center(
                child: _error != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      )
                    : (c == null || !c.value.isInitialized)
                    ? const CircularProgressIndicator()
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: CameraPreview(c),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'Close',
                    iconSize: 32,
                    color: Colors.white,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  // Shutter button
                  GestureDetector(
                    onTap: _capture,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      padding: const EdgeInsets.all(5),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _busy ? Colors.white38 : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Switch camera',
                    iconSize: 32,
                    color: Colors.white,
                    icon: const Icon(Icons.cameraswitch),
                    onPressed:
                        _busy || _controller == null || _cameras.length < 2
                        ? null
                        : () => _start((_index + 1) % _cameras.length),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

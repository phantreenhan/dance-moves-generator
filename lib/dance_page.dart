import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'disco_lights.dart';
import 'music_layout.dart';

const _danceFolder = 'assets/26 điệu nhảy GIF/';
const _accent = Color(0xFFF5F382);

class DancePage extends StatefulWidget {
  const DancePage({super.key});

  @override
  State<DancePage> createState() => _DancePageState();
}

class _DancePageState extends State<DancePage> {
  final _random = Random();
  late final _dances = _loadDances();
  int _selected = 0;

  Future<List<String>> _loadDances() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final dances = manifest.listAssets().where((path) {
      return path.startsWith(_danceFolder) && path.endsWith('.gif');
    }).toList();
    if (dances.isNotEmpty) _selected = _random.nextInt(dances.length);
    return dances;
  }

  void _nextDance(int count) {
    setState(() {
      final next = _random.nextInt(count - 1);
      _selected = next < _selected ? next : next + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MusicLayout(
      body: DiscoLights(
        child: SizedBox.expand(
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: FutureBuilder<List<String>>(
              future: _dances,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final dances = snapshot.data;
                if (dances == null || dances.isEmpty) {
                  return const Center(
                    child: Text('Không tải được danh sách điệu nhảy.'),
                  );
                }
                final asset = dances[_selected];
                final filename = asset.substring(
                  _danceFolder.length,
                  asset.length - '.gif'.length,
                );
                final title = filename.replaceFirst(RegExp(r'^\d+ - '), '');

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'ĐIỆU NHẢY NGẪU NHIÊN',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: _accent,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: Image.asset(
                        asset,
                        key: ValueKey(asset),
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                        frameBuilder: (context, child, frame, sync) {
                          if (sync || frame != null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stack) =>
                            const Center(child: Text('Không tải được GIF.')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: dances.length > 1
                                ? () => _nextDance(dances.length)
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: _accent,
                              foregroundColor: Theme.of(context)
                                  .scaffoldBackgroundColor,
                              minimumSize: const Size(0, 56),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            icon: const Icon(Icons.shuffle_rounded),
                            label: const Text('Điệu nhảy tiếp theo'),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

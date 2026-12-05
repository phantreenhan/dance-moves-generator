import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dance_gif.dart';
import 'dance_instructions.dart';
import 'disco_lights.dart';
import 'music_layout.dart';

const _danceFolder = 'assets/26 điệu nhảy GIF/';
const _modelFolder = 'assets/dance_3d/';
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
  final _halfSpeedBundle = HalfSpeedGifBundle(rootBundle);
  bool _halfSpeed = false;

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
                final original = dances[_selected];
                final filename = original.substring(
                  _danceFolder.length,
                  original.length - '.gif'.length,
                );
                final title = filename.replaceFirst(RegExp(r'^\d+ - '), '');
                final model = '$_modelFolder$filename.gif';
                final instructions =
                    danceInstructions[filename.split(' - ').first];

                final instructionStyle = Theme.of(context)
                    .textTheme
                    .bodyMedium!;

                return CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'ĐIỆU NHẢY NGẪU NHIÊN',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: _accent,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2,
                                ),
                          ),
                          const SizedBox(height: 8),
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
                          const SizedBox(height: 8),
                          Center(
                            child: Semantics(
                              label: 'Tốc độ cả hai GIF',
                              child: SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(
                                    value: false,
                                    label: Text('×1'),
                                  ),
                                  ButtonSegment(
                                    value: true,
                                    label: Text('×0,5'),
                                  ),
                                ],
                                selected: {_halfSpeed},
                                onSelectionChanged: (selection) {
                                  setState(() => _halfSpeed = selection.single);
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 144),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _gifPanel(
                                      'GIF gốc',
                                      original,
                                      Alignment.centerRight,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _gifPanel(
                                      'Mô phỏng 3D',
                                      model,
                                      Alignment.centerLeft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (instructions != null) ...[
                            const SizedBox(height: 12),
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 840,
                                ),
                                child: Text(
                                  instructions,
                                  style: instructionStyle.copyWith(
                                    fontSize: instructionStyle.fontSize! * 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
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

  Widget _gifPanel(String label, String asset, Alignment alignment) {
    return Column(
      children: [
        Align(
          alignment: alignment,
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        const SizedBox(height: 6),
        Expanded(
          // The sliver measures the minimum height before assigning flex space.
          child: SizedBox(
            height: 0,
            child: Image.asset(
              asset,
              key: ValueKey((asset, _halfSpeed)),
              bundle: _halfSpeed ? _halfSpeedBundle : rootBundle,
              scale: 1,
              fit: BoxFit.contain,
              alignment: alignment,
              excludeFromSemantics: true,
              frameBuilder: (context, child, frame, sync) {
                if (sync || frame != null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (context, error, stack) =>
                  const Center(child: Text('Không tải được GIF.')),
            ),
          ),
        ),
      ],
    );
  }
}

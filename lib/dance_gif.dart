import 'package:flutter/services.dart';

/// Uses the existing GIF frames with twice their original display time.
class HalfSpeedGifBundle extends CachingAssetBundle {
  HalfSpeedGifBundle(this.source);

  final AssetBundle source;

  @override
  Future<ByteData> load(String key) async {
    final data = await source.load(key);
    final bytes = Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );

    // Skip the header, logical screen descriptor, and optional global palette.
    var offset = 13 + _paletteSize(bytes[10]);
    while (offset < bytes.length) {
      switch (bytes[offset]) {
        case 0x3B: // Trailer
          return ByteData.sublistView(bytes);
        case 0x21: // Extension
          if (bytes[offset + 1] == 0xF9 && bytes[offset + 2] == 4) {
            final low = offset + 4;
            final delay = bytes[low] | (bytes[low + 1] << 8);
            // GIF decoders may substitute a default duration for 0 or 1 cs.
            final doubled = ((delay < 2 ? 10 : delay) * 2).clamp(0, 0xFFFF);
            bytes[low] = doubled & 0xFF;
            bytes[low + 1] = doubled >> 8;
          }
          offset = _skipSubBlocks(bytes, offset + 2);
        case 0x2C: // Image descriptor, optional local palette, and LZW data
          offset += 11 + _paletteSize(bytes[offset + 9]);
          offset = _skipSubBlocks(bytes, offset);
        default:
          throw FormatException('Khối GIF không hợp lệ', key, offset);
      }
    }
    throw FormatException('GIF thiếu khối kết thúc', key, offset);
  }

  int _paletteSize(int flags) => flags & 0x80 == 0 ? 0 : 3 << ((flags & 7) + 1);

  int _skipSubBlocks(Uint8List bytes, int offset) {
    while (bytes[offset] != 0) {
      offset += bytes[offset] + 1;
    }
    return offset + 1;
  }
}

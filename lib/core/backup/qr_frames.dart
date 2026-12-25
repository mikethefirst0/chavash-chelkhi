import 'dart:convert';
import 'dart:io';

import '../../features/speech/data/sha256_util.dart';

const _limit = 500;
const _chunk = 320;
const _maxBytes = 12 * 1024 * 1024;

List<String> progressFrames(List<int> bytes) {
  if (bytes.isEmpty || bytes.length > _maxBytes) {
    throw const FormatException('Используйте файл JSON');
  }
  final packed = gzip.encode(bytes);
  final data = base64Url.encode(packed);
  final count = (data.length + _chunk - 1) ~/ _chunk;
  if (count > _limit) throw const FormatException('Используйте файл JSON');
  final id = sha256Hex(packed);
  return [
    for (int i = 0; i < count; i++)
      'CV1:$id:$count:$i:${data.substring(i * _chunk, i + 1 == count ? data.length : (i + 1) * _chunk)}',
  ];
}

class ProgressCollector {
  final _parts = <int, String>{};
  int get received => _parts.length;
  int total = 0;
  String? _id;
  bool add(String value) {
    if (value.length > 410) return false;
    final v = value.split(':');
    if (v.length != 5 ||
        v.first != 'CV1' ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(v[1])) {
      return false;
    }
    final n = int.tryParse(v[2]) ?? 0;
    final i = int.tryParse(v[3]) ?? -1;
    if (n < 1 ||
        n > _limit ||
        i < 0 ||
        i >= n ||
        (_id != null && (_id != v[1] || total != n))) {
      return false;
    }
    if (_parts.containsKey(i) ||
        !RegExp(r'^[A-Za-z0-9_-]{1,320}={0,2}$').hasMatch(v[4]) ||
        v[4].length > _chunk) {
      return false;
    }
    _id = v[1];
    total = n;
    _parts[i] = v[4];
    return true;
  }

  Future<List<int>> unpack() async {
    if (total == 0 || received != total) throw const FormatException();
    final packed = base64Url.decode(
      List.generate(total, (i) => _parts[i]!).join(),
    );
    if (sha256Hex(packed) != _id) throw const FormatException();
    final result = <int>[];
    final input = Stream<List<int>>.fromIterable([
      for (int i = 0; i < packed.length; i += 512)
        packed.sublist(i, (i + 512).clamp(0, packed.length)),
    ]);
    await for (final part in gzip.decoder.bind(input)) {
      if (result.length + part.length > _maxBytes) {
        throw const FormatException();
      }
      result.addAll(part);
    }
    return result;
  }
}

library;

import 'dart:typed_data';

bool isGzip(Uint8List bytes) =>
    bytes.length >= 2 && bytes[0] == 0x1F && bytes[1] == 0x8B;

Uint8List gunzip(Uint8List bytes, {int maxOutput = 256 << 20}) {
  if (!isGzip(bytes) || bytes.length < 18) {
    throw const FormatException('not a gzip stream');
  }
  if (bytes[2] != 8) throw const FormatException('gzip: unknown method');
  final flags = bytes[3];
  var p = 10;
  if (flags & 0x04 != 0) {
    if (p + 2 > bytes.length) throw const FormatException('gzip: truncated');
    p += 2 + (bytes[p] | bytes[p + 1] << 8);
  }
  if (flags & 0x08 != 0) p = _skipZeroTerminated(bytes, p);
  if (flags & 0x10 != 0) p = _skipZeroTerminated(bytes, p);
  if (flags & 0x02 != 0) p += 2;
  if (p >= bytes.length) throw const FormatException('gzip: truncated');
  final inflater = _Inflater(bytes, p, maxOutput);
  final out = inflater.run();
  final t = inflater.endOfData;
  if (t + 8 > bytes.length) throw const FormatException('gzip: no trailer');
  final crc = _u32(bytes, t);
  final size = _u32(bytes, t + 4);
  if (size != (out.length & 0xFFFFFFFF) || crc != _crc32(out)) {
    throw const FormatException('gzip: checksum mismatch');
  }
  return out;
}

int _skipZeroTerminated(Uint8List b, int p) {
  while (p < b.length && b[p] != 0) {
    p++;
  }
  return p + 1;
}

int _u32(Uint8List b, int p) =>
    (b[p] | b[p + 1] << 8 | b[p + 2] << 16) + b[p + 3] * 0x1000000;

List<int>? _crcTable;

int _crc32(Uint8List data) {
  final table = _crcTable ??= List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    return c;
  });
  var crc = 0xFFFFFFFF;
  for (var i = 0; i < data.length; i++) {
    crc = table[(crc ^ data[i]) & 0xFF] ^ (crc >> 8);
  }
  return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

const List<int> _lengthBase = [
  3,
  4,
  5,
  6,
  7,
  8,
  9,
  10,
  11,
  13,
  15,
  17,
  19,
  23,
  27,
  31,
  35,
  43,
  51,
  59,
  67,
  83,
  99,
  115,
  131,
  163,
  195,
  227,
  258,
];
const List<int> _lengthExtra = [
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  1,
  1,
  1,
  1,
  2,
  2,
  2,
  2,
  3,
  3,
  3,
  3,
  4,
  4,
  4,
  4,
  5,
  5,
  5,
  5,
  0,
];
const List<int> _distBase = [
  1,
  2,
  3,
  4,
  5,
  7,
  9,
  13,
  17,
  25,
  33,
  49,
  65,
  97,
  129,
  193,
  257,
  385,
  513,
  769,
  1025,
  1537,
  2049,
  3073,
  4097,
  6145,
  8193,
  12289,
  16385,
  24577,
];
const List<int> _distExtra = [
  0,
  0,
  0,
  0,
  1,
  1,
  2,
  2,
  3,
  3,
  4,
  4,
  5,
  5,
  6,
  6,
  7,
  7,
  8,
  8,
  9,
  9,
  10,
  10,
  11,
  11,
  12,
  12,
  13,
  13,
];
const List<int> _codeLengthOrder = [
  16,
  17,
  18,
  0,
  8,
  7,
  9,
  6,
  10,
  5,
  11,
  4,
  12,
  3,
  13,
  2,
  14,
  1,
  15,
];

final class _Huffman {
  _Huffman(List<int> lengths) {
    var maxLen = 0;
    final count = List<int>.filled(16, 0);
    for (final l in lengths) {
      if (l > 0) {
        count[l]++;
        if (l > maxLen) maxLen = l;
      }
    }
    bits = maxLen == 0 ? 1 : maxLen;
    table = Int32List(1 << bits);
    final next = List<int>.filled(16, 0);
    var code = 0;
    for (var len = 1; len < 16; len++) {
      code = (code + count[len - 1]) << 1;
      next[len] = code;
    }
    for (var sym = 0; sym < lengths.length; sym++) {
      final len = lengths[sym];
      if (len == 0) continue;
      final c = next[len]++;
      if (c >= 1 << len) throw const FormatException('inflate: bad code');
      var rev = 0;
      for (var i = 0; i < len; i++) {
        rev |= ((c >> i) & 1) << (len - 1 - i);
      }
      final entry = sym << 4 | len;
      for (var k = rev; k < table.length; k += 1 << len) {
        table[k] = entry;
      }
    }
  }

  late final int bits;
  late final Int32List table;
}

final class _Inflater {
  _Inflater(this.input, this.pos, this.maxOutput);

  final Uint8List input;
  int pos;
  final int maxOutput;
  int bitBuf = 0;
  int bitCount = 0;
  Uint8List out = Uint8List(1 << 16);
  int outLen = 0;

  int get endOfData => pos - (bitCount >> 3);

  Uint8List run() {
    var last = false;
    while (!last) {
      last = take(1) == 1;
      switch (take(2)) {
        case 0:
          stored();
        case 1:
          codes(_fixedLit, _fixedDist);
        case 2:
          dynamicBlock();
        default:
          throw const FormatException('inflate: bad block type');
      }
    }
    return Uint8List.sublistView(out, 0, outLen);
  }

  void need(int n) {
    while (bitCount < n) {
      if (pos >= input.length) {
        throw const FormatException('inflate: truncated');
      }
      bitBuf |= input[pos++] << bitCount;
      bitCount += 8;
    }
  }

  int take(int n) {
    if (n == 0) return 0;
    need(n);
    final v = bitBuf & ((1 << n) - 1);
    bitBuf >>= n;
    bitCount -= n;
    return v;
  }

  int decode(_Huffman h) {
    while (bitCount < h.bits && pos < input.length) {
      bitBuf |= input[pos++] << bitCount;
      bitCount += 8;
    }
    final entry = h.table[bitBuf & ((1 << h.bits) - 1)];
    final len = entry & 15;
    if (len == 0 || len > bitCount) {
      throw const FormatException('inflate: bad code');
    }
    bitBuf >>= len;
    bitCount -= len;
    return entry >> 4;
  }

  void emit(int byte) {
    if (outLen == out.length) grow(outLen + 1);
    out[outLen++] = byte;
  }

  void grow(int min) {
    if (min > maxOutput) throw const FormatException('inflate: too large');
    var size = out.length * 2;
    while (size < min) {
      size *= 2;
    }
    if (size > maxOutput) size = maxOutput;
    out = Uint8List(size)..setRange(0, outLen, out);
  }

  void stored() {
    bitBuf = 0;
    bitCount = 0;
    if (pos + 4 > input.length) {
      throw const FormatException('inflate: truncated');
    }
    final len = input[pos] | input[pos + 1] << 8;
    final nlen = input[pos + 2] | input[pos + 3] << 8;
    pos += 4;
    if (len != (~nlen & 0xFFFF)) {
      throw const FormatException('inflate: bad stored block');
    }
    if (pos + len > input.length) {
      throw const FormatException('inflate: truncated');
    }
    if (outLen + len > out.length) grow(outLen + len);
    out.setRange(outLen, outLen + len, input, pos);
    outLen += len;
    pos += len;
  }

  void codes(_Huffman lit, _Huffman dist) {
    while (true) {
      final sym = decode(lit);
      if (sym < 256) {
        emit(sym);
      } else if (sym == 256) {
        return;
      } else {
        final li = sym - 257;
        if (li >= _lengthBase.length) {
          throw const FormatException('inflate: bad length');
        }
        final len = _lengthBase[li] + take(_lengthExtra[li]);
        final di = decode(dist);
        if (di >= _distBase.length) {
          throw const FormatException('inflate: bad distance');
        }
        final d = _distBase[di] + take(_distExtra[di]);
        if (d > outLen) {
          throw const FormatException('inflate: distance too far');
        }
        if (outLen + len > out.length) grow(outLen + len);
        final o = out;
        var from = outLen - d;
        for (var i = 0; i < len; i++) {
          o[outLen++] = o[from++];
        }
      }
    }
  }

  void dynamicBlock() {
    final nlen = take(5) + 257;
    final ndist = take(5) + 1;
    final ncode = take(4) + 4;
    if (nlen > 286 || ndist > 30) {
      throw const FormatException('inflate: bad counts');
    }
    final codeLengths = List<int>.filled(19, 0);
    for (var i = 0; i < ncode; i++) {
      codeLengths[_codeLengthOrder[i]] = take(3);
    }
    final lencode = _Huffman(codeLengths);
    final lengths = List<int>.filled(nlen + ndist, 0);
    var i = 0;
    while (i < nlen + ndist) {
      final sym = decode(lencode);
      if (sym < 16) {
        lengths[i++] = sym;
        continue;
      }
      int repeat;
      var value = 0;
      if (sym == 16) {
        if (i == 0) {
          throw const FormatException('inflate: repeat with no length');
        }
        value = lengths[i - 1];
        repeat = 3 + take(2);
      } else if (sym == 17) {
        repeat = 3 + take(3);
      } else {
        repeat = 11 + take(7);
      }
      if (i + repeat > nlen + ndist) {
        throw const FormatException('inflate: too many lengths');
      }
      for (var k = 0; k < repeat; k++) {
        lengths[i++] = value;
      }
    }
    if (lengths[256] == 0) throw const FormatException('inflate: no end code');
    codes(_Huffman(lengths.sublist(0, nlen)), _Huffman(lengths.sublist(nlen)));
  }
}

final _Huffman _fixedLit = _Huffman([
  for (var i = 0; i < 144; i++) 8,
  for (var i = 144; i < 256; i++) 9,
  for (var i = 256; i < 280; i++) 7,
  for (var i = 280; i < 288; i++) 8,
]);

final _Huffman _fixedDist = _Huffman(List<int>.filled(30, 5));

import 'package:archive/archive.dart';

/// Limits decompressed output before it can grow beyond the declared size.
class BoundedOutputMemoryStream extends OutputMemoryStream {
  BoundedOutputMemoryStream(this.limit, this.overflow);

  final int limit;
  final Object overflow;

  void _check(int count) {
    if (count < 0 || length + count > limit) throw overflow;
  }

  @override
  void writeByte(int value) {
    _check(1);
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _check(length ?? bytes.length);
    super.writeBytes(bytes, length: length);
  }

  @override
  void writeStream(InputStream stream) {
    _check(stream.length);
    super.writeStream(stream);
  }

  @override
  void writeBackReference(int distance, int count) {
    _check(count);
    super.writeBackReference(distance, count);
  }
}

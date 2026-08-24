const ticketAttachmentBucket = 'ticket-attachments';
const ticketAttachmentSignedUrlTtlSeconds = 60 * 60;

class TicketAttachmentReference {
  final String bucket;
  final String path;

  const TicketAttachmentReference({required this.bucket, required this.path});
}

TicketAttachmentReference? parseTicketAttachmentReference(String? reference) {
  if (reference == null) return null;
  final value = reference.trim();
  if (value.isEmpty) return null;

  final uri = Uri.tryParse(value);
  if (uri == null) return null;

  if (uri.scheme == 'storage') {
    if (uri.host != ticketAttachmentBucket) return null;
    return _fromPath(uri.path);
  }

  if (uri.scheme == 'https' || uri.scheme == 'http') {
    final segments = uri.pathSegments;
    final storageIndex = segments.indexOf('storage');
    if (storageIndex >= 0 &&
        storageIndex + 6 <= segments.length &&
        segments[storageIndex + 1] == 'v1' &&
        segments[storageIndex + 2] == 'object' &&
        {
          'public',
          'sign',
          'authenticated',
        }.contains(segments[storageIndex + 3]) &&
        segments[storageIndex + 4] == ticketAttachmentBucket) {
      return _fromPath(segments.sublist(storageIndex + 5).join('/'));
    }
    return null;
  }

  var path = value.replaceFirst(RegExp(r'^/+'), '');
  final bucketPrefix = '$ticketAttachmentBucket/';
  if (path.toLowerCase().startsWith(bucketPrefix)) {
    path = path.substring(bucketPrefix.length);
  }
  return _fromPath(path);
}

String? normalizeTicketAttachmentReference(String? reference) {
  return parseTicketAttachmentReference(reference)?.path;
}

TicketAttachmentReference? _fromPath(String rawPath) {
  String path;
  try {
    path = Uri.decodeFull(rawPath).replaceFirst(RegExp(r'^/+'), '');
  } on ArgumentError {
    return null;
  }
  if (!_isSafeStoragePath(path)) return null;
  return TicketAttachmentReference(bucket: ticketAttachmentBucket, path: path);
}

bool _isSafeStoragePath(String path) {
  if (path.isEmpty || path.contains('..') || path.startsWith('/')) return false;
  final segments = path.split('/');
  return segments.length == 2 &&
      segments.every((segment) => segment.trim().isNotEmpty);
}

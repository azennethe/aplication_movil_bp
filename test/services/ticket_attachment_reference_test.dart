import 'package:flutter_test/flutter_test.dart';
import 'package:gomedical_app/services/ticket_attachment_reference.dart';

void main() {
  group('ticket attachment contract', () {
    const path = '11111111-1111-4111-8111-111111111111/photo.webp';

    test('accepts the canonical path produced by Web', () {
      final reference = parseTicketAttachmentReference(path);
      expect(reference?.bucket, ticketAttachmentBucket);
      expect(reference?.path, path);
    });

    test('normalizes the historical storage URI produced by mobile', () {
      expect(
        normalizeTicketAttachmentReference(
          'storage://ticket-attachments/$path',
        ),
        path,
      );
    });

    test('normalizes a historical bucket plus path value', () {
      expect(
        normalizeTicketAttachmentReference('ticket-attachments/$path'),
        path,
      );
    });

    test('extracts a historical Supabase signed URL', () {
      final reference = parseTicketAttachmentReference(
        'https://project.supabase.co/storage/v1/object/sign/ticket-attachments/$path?token=expired',
      );
      expect(reference?.path, path);
    });

    test('extracts historical public and authenticated URLs', () {
      for (final accessType in ['public', 'authenticated']) {
        final reference = parseTicketAttachmentReference(
          'https://project.supabase.co/storage/v1/object/$accessType/ticket-attachments/$path',
        );
        expect(reference?.path, path);
      }
    });

    test('rejects another bucket and external URLs', () {
      expect(
        parseTicketAttachmentReference('storage://other-bucket/$path'),
        isNull,
      );
      expect(
        parseTicketAttachmentReference('https://files.example.com/$path'),
        isNull,
      );
    });

    test('rejects unsafe or malformed paths', () {
      expect(parseTicketAttachmentReference('../secret.webp'), isNull);
      expect(parseTicketAttachmentReference('only-one-segment.webp'), isNull);
      expect(parseTicketAttachmentReference('a/b/c.webp'), isNull);
      expect(parseTicketAttachmentReference('ticket/%invalid.webp'), isNull);
    });

    test('uses a one-hour signed URL TTL', () {
      expect(ticketAttachmentSignedUrlTtlSeconds, 3600);
    });
  });
}

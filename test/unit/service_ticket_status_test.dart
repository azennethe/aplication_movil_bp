import 'package:flutter_test/flutter_test.dart';
import 'package:gomedical_app/models/service_ticket.dart';

ServiceTicket ticketWithStatus(String status) => ServiceTicket(
  id: 'ticket-1',
  ticketNumber: 'TCK-001',
  title: 'Servicio técnico',
  status: status,
  priority: 'medium',
  type: 'correctivo',
  createdAt: DateTime.utc(2026, 8, 12),
);

void main() {
  group('ServiceTicket paused compatibility', () {
    test('parses and displays paused', () {
      final ticket = ServiceTicket.fromJson({
        'id': 'ticket-1',
        'ticket_number': 'TCK-001',
        'title': 'Servicio técnico',
        'status': 'paused',
        'priority': 'medium',
        'type': 'correctivo',
        'created_at': '2026-08-12T10:00:00Z',
      });

      expect(ticket.status, 'paused');
      expect(ticket.statusLabel, 'En pausa');
    });

    test('keeps waiting_parts as legacy pause', () {
      expect(ticketWithStatus('waiting_parts').statusLabel, 'En pausa');
    });
  });
}

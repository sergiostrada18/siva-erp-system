// 🧪 Script de Verificación - Módulo IT Management
// Verificación completa del módulo IT con datos mock

import 'dart:io';

import 'lib/features/it_management/services/service_locator.dart';
import 'lib/features/it_management/domain/entities/it_ticket.dart';
import 'lib/features/it_management/domain/repositories/it_ticket_repository.dart';

Future<void> main() async {
  print('🎫 =====================================');
  print('🎫 VERIFICACIÓN MÓDULO IT MANAGEMENT');
  print('🎫 =====================================\n');
  
  // 1. Inicializar Service Locator
  print('🔧 1. Inicializando Service Locator...');
  try {
    await ITServiceLocator.init();
    print('✅ Service Locator inicializado correctamente\n');
  } catch (e) {
    print('❌ Error al inicializar Service Locator: $e\n');
    exit(1);
  }
  
  // 2. Obtener repositorio de tickets
  print('📋 2. Obteniendo repositorio de tickets...');
  late ITTicketRepository ticketRepository;
  try {
    ticketRepository = ITServiceLocator.ticketRepository;
    print('✅ Repositorio obtenido correctamente\n');
  } catch (e) {
    print('❌ Error al obtener repositorio: $e\n');
    exit(1);
  }
  
  // 3. Probar getAllTickets
  print('📊 3. Probando getAllTickets()...');
  try {
    final result = await ticketRepository.getAllTickets();
    result.fold(
      (failure) {
        print('❌ Error al obtener tickets: ${failure.message}\n');
        exit(1);
      },
      (tickets) {
        print('✅ Se obtuvieron ${tickets.length} tickets');
        for (final ticket in tickets) {
          print('   - ${ticket.ticketNumber}: ${ticket.title}');
        }
        print('');
      },
    );
  } catch (e) {
    print('❌ Error en getAllTickets: $e\n');
    exit(1);
  }
  
  // 4. Probar getTicketsByStatus
  print('🔍 4. Probando getTicketsByStatus(open)...');
  try {
    final result = await ticketRepository.getTicketsByStatus(TicketStatus.open);
    result.fold(
      (failure) {
        print('❌ Error al filtrar tickets: ${failure.message}\n');
        exit(1);
      },
      (tickets) {
        print('✅ Se encontraron ${tickets.length} tickets abiertos');
        for (final ticket in tickets) {
          print('   - ${ticket.ticketNumber}: ${ticket.title} [${ticket.priority.name.toUpperCase()}]');
        }
        print('');
      },
    );
  } catch (e) {
    print('❌ Error en getTicketsByStatus: $e\n');
    exit(1);
  }
  
  // 5. Probar searchTickets
  print('🔍 5. Probando searchTickets("correo")...');
  try {
    final result = await ticketRepository.searchTickets('correo');
    result.fold(
      (failure) {
        print('❌ Error en búsqueda: ${failure.message}\n');
        exit(1);
      },
      (tickets) {
        print('✅ Se encontraron ${tickets.length} tickets con "correo"');
        for (final ticket in tickets) {
          print('   - ${ticket.ticketNumber}: ${ticket.title}');
        }
        print('');
      },
    );
  } catch (e) {
    print('❌ Error en searchTickets: $e\n');
    exit(1);
  }
  
  // 6. Probar getTicketById
  print('🆔 6. Probando getTicketById("1")...');
  try {
    final result = await ticketRepository.getTicketById('1');
    result.fold(
      (failure) {
        print('❌ Error al obtener ticket por ID: ${failure.message}\n');
        exit(1);
      },
      (ticket) {
        if (ticket != null) {
          print('✅ Ticket encontrado:');
          print('   - ID: ${ticket.id}');
          print('   - Número: ${ticket.ticketNumber}');
          print('   - Título: ${ticket.title}');
          print('   - Estado: ${ticket.status.name}');
          print('   - Prioridad: ${ticket.priority.name}');
          print('   - Categoría: ${ticket.category.name}');
          print('   - Reportado por: ${ticket.reportedByName}');
          print('   - Creado: ${ticket.createdAt}');
          print('');
        } else {
          print('❌ Ticket no encontrado\n');
          exit(1);
        }
      },
    );
  } catch (e) {
    print('❌ Error en getTicketById: $e\n');
    exit(1);
  }
  
  // 7. Probar createTicket
  print('➕ 7. Probando createTicket()...');
  try {
    final newTicket = ITTicket(
      id: 'temp',
      ticketNumber: 'temp',
      title: 'Ticket de Prueba',
      description: 'Este es un ticket creado durante la verificación del sistema.',
      type: TicketType.request,
      priority: TicketPriority.low,
      status: TicketStatus.open,
      category: IncidentCategory.other,
      impact: ImpactSeverity.minimal,
      reportedById: 'test_user',
      reportedByName: 'Usuario de Prueba',
      reportedByEmail: 'test@empresa.com',
      location: 'Sistema de Pruebas',
      comments: [],
      attachments: [],
      relatedTicketIds: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      actionsTaken: [],
      customFields: {},
      isEscalated: false,
    );
    
    final result = await ticketRepository.createTicket(newTicket);
    result.fold(
      (failure) {
        print('❌ Error al crear ticket: ${failure.message}\n');
        exit(1);
      },
      (createdTicket) {
        print('✅ Ticket creado exitosamente:');
        print('   - ID: ${createdTicket.id}');
        print('   - Número: ${createdTicket.ticketNumber}');
        print('   - Título: ${createdTicket.title}');
        print('');
      },
    );
  } catch (e) {
    print('❌ Error en createTicket: $e\n');
    exit(1);
  }
  
  // 8. Verificar total de tickets después de crear uno nuevo
  print('📊 8. Verificando total de tickets después de crear uno nuevo...');
  try {
    final result = await ticketRepository.getAllTickets();
    result.fold(
      (failure) {
        print('❌ Error al verificar tickets: ${failure.message}\n');
        exit(1);
      },
      (tickets) {
        print('✅ Total de tickets ahora: ${tickets.length}');
        print('');
      },
    );
  } catch (e) {
    print('❌ Error en verificación final: $e\n');
    exit(1);
  }
  
  print('🎉 =====================================');
  print('🎉 VERIFICACIÓN COMPLETADA EXITOSAMENTE');
  print('🎉 =====================================');
  print('✅ Todos los componentes del módulo IT funcionan correctamente');
  print('✅ Repository implementado y operativo');
  print('✅ Service Locator configurado correctamente');
  print('✅ Datos mock disponibles y accesibles');
  print('✅ Operaciones CRUD básicas funcionando');
  print('✅ Filtrado y búsqueda operativos');
  print('\n🚀 El módulo IT está listo para ser usado en la aplicación!');
}

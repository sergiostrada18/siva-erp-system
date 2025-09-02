import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/lifting_equipment.dart';

class LiftingSimulationScreen extends StatefulWidget {
  final LiftingCalculation calculation;
  final LiftingCalculationResult result;

  const LiftingSimulationScreen({
    super.key,
    required this.calculation,
    required this.result,
  });

  @override
  State<LiftingSimulationScreen> createState() => _LiftingSimulationScreenState();
}

class _LiftingSimulationScreenState extends State<LiftingSimulationScreen> {
  double _viewScale = 1.0;
  bool _showForces = true;
  bool _showDimensions = true;
  bool _showAngles = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulación de Izaje'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showSimulationInfo,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildControls(),
          Expanded(
            child: _buildSimulationView(),
          ),
          _buildDataPanel(),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                const Text('Escala: '),
                Expanded(
                  child: Slider(
                    value: _viewScale,
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    label: '${(_viewScale * 100).round()}%',
                    onChanged: (value) {
                      setState(() {
                        _viewScale = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('Fuerzas'),
                    value: _showForces,
                    dense: true,
                    onChanged: (value) {
                      setState(() {
                        _showForces = value ?? false;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('Dimensiones'),
                    value: _showDimensions,
                    dense: true,
                    onChanged: (value) {
                      setState(() {
                        _showDimensions = value ?? false;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('Ángulos'),
                    value: _showAngles,
                    dense: true,
                    onChanged: (value) {
                      setState(() {
                        _showAngles = value ?? false;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimulationView() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: CustomPaint(
        painter: LiftingDiagramPainter(
          calculation: widget.calculation,
          result: widget.result,
          scale: _viewScale,
          showForces: _showForces,
          showDimensions: _showDimensions,
          showAngles: _showAngles,
        ),
        child: Container(),
      ),
    );
  }

  Widget _buildDataPanel() {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Datos de la Simulación',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDataColumn([
                    _buildDataRow('Peso Total:', '${widget.result.totalWeight.toStringAsFixed(2)} ton'),
                    _buildDataRow('Altura:', '${widget.calculation.liftHeight.toStringAsFixed(1)} m'),
                    _buildDataRow('Radio:', '${widget.calculation.liftRadius.toStringAsFixed(1)} m'),
                  ]),
                ),
                Expanded(
                  child: _buildDataColumn([
                    _buildDataRow('Tensión/Ramal:', '${widget.result.slingTensions.tensionPerLeg.toStringAsFixed(2)} ton'),
                    _buildDataRow('Factor Seguridad:', '${widget.result.safetyFactor.toStringAsFixed(1)}'),
                    _buildDataRow('Ángulo:', '${widget.calculation.slingConfiguration.slingAngle.toStringAsFixed(0)}°'),
                  ]),
                ),
                Expanded(
                  child: _buildDataColumn([
                    _buildDataRow('Momento:', '${widget.result.overturningMoment.toStringAsFixed(2)} ton·m'),
                    _buildDataRow('Ramales:', '${widget.calculation.slingConfiguration.numberOfLegs}'),
                    _buildDataRow('Estado:', widget.result.isSafe ? 'SEGURO' : 'REVISAR'),
                  ]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataColumn(List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: value.contains('SEGURO') ? Colors.green : 
                     value.contains('REVISAR') ? Colors.red : null,
            ),
          ),
        ],
      ),
    );
  }

  void _showSimulationInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Información de la Simulación'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Las líneas rojas representan las eslingas'),
            Text('• Los vectores azules muestran las fuerzas'),
            Text('• El rectángulo verde es la carga'),
            Text('• Las dimensiones se muestran en metros'),
            Text('• Los ángulos se muestran en grados'),
            SizedBox(height: 8),
            Text(
              'Esta simulación es una representación 2D simplificada '
              'para fines de visualización.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}

class LiftingDiagramPainter extends CustomPainter {
  final LiftingCalculation calculation;
  final LiftingCalculationResult result;
  final double scale;
  final bool showForces;
  final bool showDimensions;
  final bool showAngles;

  LiftingDiagramPainter({
    required this.calculation,
    required this.result,
    required this.scale,
    required this.showForces,
    required this.showDimensions,
    required this.showAngles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Configurar coordenadas de dibujo
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final pixelsPerMeter = 20 * scale;

    // Punto de izaje (gancho de la grúa)
    final hookPoint = Offset(centerX, centerY - calculation.liftHeight * pixelsPerMeter);

    // Dimensiones de la carga en píxeles
    final loadWidth = calculation.loadDimensions.width * pixelsPerMeter;
    final loadLength = calculation.loadDimensions.length * pixelsPerMeter;
    final loadHeight = calculation.loadDimensions.height * pixelsPerMeter;

    // Centro de la carga
    final loadCenter = Offset(
      centerX + calculation.centerOfGravity.x * pixelsPerMeter,
      centerY,
    );

    // Dibujar la carga
    _drawLoad(canvas, loadCenter, loadWidth, loadLength, loadHeight);

    // Dibujar las eslingas
    _drawSlings(canvas, hookPoint, loadCenter, loadWidth, loadLength);

    // Dibujar fuerzas si está habilitado
    if (showForces) {
      _drawForces(canvas, hookPoint, loadCenter, loadWidth, loadLength);
    }

    // Dibujar dimensiones si está habilitado
    if (showDimensions) {
      _drawDimensions(canvas, hookPoint, loadCenter, loadWidth, loadLength, pixelsPerMeter);
    }

    // Dibujar ángulos si está habilitado
    if (showAngles) {
      _drawAngles(canvas, hookPoint, loadCenter, loadWidth, loadLength);
    }

    // Dibujar punto de referencia (suelo)
    _drawGround(canvas, size, centerY);

    // Dibujar gancho
    _drawHook(canvas, hookPoint);
  }

  void _drawLoad(Canvas canvas, Offset center, double width, double length, double height) {
    final paint = Paint()
      ..color = Colors.green[300]!
      ..style = PaintingStyle.fill;

    final rect = Rect.fromCenter(
      center: center,
      width: width,
      height: length,
    );

    canvas.drawRect(rect, paint);

    // Borde de la carga
    final borderPaint = Paint()
      ..color = Colors.green[800]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRect(rect, borderPaint);

    // Centro de gravedad
    final cgPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 4, cgPaint);
  }

  void _drawSlings(Canvas canvas, Offset hookPoint, Offset loadCenter, double loadWidth, double loadLength) {
    final slingPaint = Paint()
      ..color = Colors.red[600]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final numberOfLegs = calculation.slingConfiguration.numberOfLegs;
    // final slingAngle = calculation.slingConfiguration.slingAngle; // No usado actualmente

    // Calcular puntos de conexión en la carga
    List<Offset> connectionPoints = _calculateConnectionPoints(
      loadCenter, loadWidth, loadLength, numberOfLegs);

    // Dibujar eslingas desde el gancho a cada punto de conexión
    for (final point in connectionPoints) {
      canvas.drawLine(hookPoint, point, slingPaint);
    }

    // Dibujar punto de convergencia (spreader o gancho principal)
    final convergencePaint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.fill;

    canvas.drawCircle(hookPoint, 6, convergencePaint);
  }

  void _drawForces(Canvas canvas, Offset hookPoint, Offset loadCenter, double loadWidth, double loadLength) {
    final forcePaint = Paint()
      ..color = Colors.blue[600]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Vector de peso (hacia abajo)
    final weightVector = Offset(loadCenter.dx, loadCenter.dy + 50);
    _drawArrow(canvas, loadCenter, weightVector, forcePaint);

    // Etiqueta del peso
    _drawText(canvas, 'W = ${calculation.loadWeight.toStringAsFixed(1)}t', 
              Offset(loadCenter.dx + 10, loadCenter.dy + 25), Colors.blue[600]!);

    // Vectores de tensión en eslingas
    final numberOfLegs = calculation.slingConfiguration.numberOfLegs;
    final connectionPoints = _calculateConnectionPoints(
      loadCenter, loadWidth, loadLength, numberOfLegs);

    for (int i = 0; i < connectionPoints.length; i++) {
      final point = connectionPoints[i];
      final direction = (hookPoint - point).normalize();
      final forceEnd = point + direction * 40;
      
      _drawArrow(canvas, point, forceEnd, forcePaint);
      
      // Etiqueta de tensión
      final tension = result.slingTensions.tensionPerLeg;
      _drawText(canvas, 'T = ${tension.toStringAsFixed(1)}t', 
                Offset(point.dx + 5, point.dy - 20), Colors.blue[600]!);
    }
  }

  void _drawDimensions(Canvas canvas, Offset hookPoint, Offset loadCenter, 
                      double loadWidth, double loadLength, double pixelsPerMeter) {
    final dimensionPaint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Altura de izaje
    _drawDimensionLine(
      canvas,
      Offset(hookPoint.dx - 40, hookPoint.dy),
      Offset(hookPoint.dx - 40, loadCenter.dy),
      '${calculation.liftHeight.toStringAsFixed(1)}m',
      dimensionPaint,
    );

    // Ancho de la carga
    _drawDimensionLine(
      canvas,
      Offset(loadCenter.dx - loadWidth/2, loadCenter.dy + loadLength/2 + 20),
      Offset(loadCenter.dx + loadWidth/2, loadCenter.dy + loadLength/2 + 20),
      '${calculation.loadDimensions.width.toStringAsFixed(1)}m',
      dimensionPaint,
    );

    // Largo de la carga
    _drawDimensionLine(
      canvas,
      Offset(loadCenter.dx + loadWidth/2 + 20, loadCenter.dy - loadLength/2),
      Offset(loadCenter.dx + loadWidth/2 + 20, loadCenter.dy + loadLength/2),
      '${calculation.loadDimensions.length.toStringAsFixed(1)}m',
      dimensionPaint,
    );
  }

  void _drawAngles(Canvas canvas, Offset hookPoint, Offset loadCenter, double loadWidth, double loadLength) {
    final anglePaint = Paint()
      ..color = Colors.purple[600]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final numberOfLegs = calculation.slingConfiguration.numberOfLegs;
    if (numberOfLegs >= 2) {
      final connectionPoints = _calculateConnectionPoints(
        loadCenter, loadWidth, loadLength, numberOfLegs);

      // Dibujar ángulo entre el primer y segundo ramal
      if (connectionPoints.length >= 2) {
        final point1 = connectionPoints[0];
        final point2 = connectionPoints[1];
        
        final vector1 = (hookPoint - point1).normalize();
        final vector2 = (hookPoint - point2).normalize();
        
        // Calcular ángulo
        final angle = math.acos(vector1.dx * vector2.dx + vector1.dy * vector2.dy);
        final angleDegrees = angle * 180 / math.pi;
        
        // Dibujar arco del ángulo
        final arcCenter = hookPoint;
        final arcRadius = 30.0;
        
        canvas.drawArc(
          Rect.fromCircle(center: arcCenter, radius: arcRadius),
          -math.pi/2 - angle/2,
          angle,
          false,
          anglePaint,
        );

        // Etiqueta del ángulo
        _drawText(canvas, '${angleDegrees.toStringAsFixed(0)}°', 
                  Offset(hookPoint.dx + 35, hookPoint.dy + 10), Colors.purple[600]!);
      }
    }
  }

  void _drawGround(Canvas canvas, Size size, double groundY) {
    final groundPaint = Paint()
      ..color = Colors.brown[300]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    canvas.drawLine(
      Offset(0, groundY + 50),
      Offset(size.width, groundY + 50),
      groundPaint,
    );

    // Patrón de suelo
    for (int i = 0; i < size.width.toInt(); i += 20) {
      canvas.drawLine(
        Offset(i.toDouble(), groundY + 50),
        Offset(i + 10.0, groundY + 60),
        groundPaint,
      );
    }
  }

  void _drawHook(Canvas canvas, Offset hookPoint) {
    final hookPaint = Paint()
      ..color = Colors.grey[800]!
      ..style = PaintingStyle.fill;

    // Gancho principal
    canvas.drawCircle(hookPoint, 8, hookPaint);

    // Cable hacia arriba
    final cablePaint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawLine(
      hookPoint,
      Offset(hookPoint.dx, hookPoint.dy - 50),
      cablePaint,
    );
  }

  List<Offset> _calculateConnectionPoints(Offset center, double width, double length, int numberOfLegs) {
    List<Offset> points = [];
    
    switch (numberOfLegs) {
      case 2:
        points = [
          Offset(center.dx - width/3, center.dy - length/3),
          Offset(center.dx + width/3, center.dy + length/3),
        ];
        break;
      case 3:
        points = [
          Offset(center.dx, center.dy - length/2),
          Offset(center.dx - width/2, center.dy + length/3),
          Offset(center.dx + width/2, center.dy + length/3),
        ];
        break;
      case 4:
        points = [
          Offset(center.dx - width/3, center.dy - length/3),
          Offset(center.dx + width/3, center.dy - length/3),
          Offset(center.dx - width/3, center.dy + length/3),
          Offset(center.dx + width/3, center.dy + length/3),
        ];
        break;
    }
    
    return points;
  }

  void _drawArrow(Canvas canvas, Offset start, Offset end, Paint paint) {
    canvas.drawLine(start, end, paint);
    
    // Punta de flecha
    final direction = (end - start).normalize();
    final arrowLength = 8.0;
    final arrowAngle = math.pi / 6;
    
    final arrowPoint1 = end + Offset(
      -direction.dx * arrowLength * math.cos(arrowAngle) + direction.dy * arrowLength * math.sin(arrowAngle),
      -direction.dy * arrowLength * math.cos(arrowAngle) - direction.dx * arrowLength * math.sin(arrowAngle),
    );
    
    final arrowPoint2 = end + Offset(
      -direction.dx * arrowLength * math.cos(-arrowAngle) + direction.dy * arrowLength * math.sin(-arrowAngle),
      -direction.dy * arrowLength * math.cos(-arrowAngle) - direction.dx * arrowLength * math.sin(-arrowAngle),
    );
    
    canvas.drawLine(end, arrowPoint1, paint);
    canvas.drawLine(end, arrowPoint2, paint);
  }

  void _drawDimensionLine(Canvas canvas, Offset start, Offset end, String label, Paint paint) {
    canvas.drawLine(start, end, paint);
    
    // Líneas de extensión
    final direction = (end - start).normalize();
    final perpendicular = Offset(-direction.dy, direction.dx);
    
    canvas.drawLine(start, start + perpendicular * 5, paint);
    canvas.drawLine(end, end + perpendicular * 5, paint);
    
    // Etiqueta
    final midPoint = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
    _drawText(canvas, label, midPoint + perpendicular * 15, Colors.grey[600]!);
  }

  void _drawText(Canvas canvas, String text, Offset position, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

extension OffsetExtension on Offset {
  Offset normalize() {
    final length = math.sqrt(dx * dx + dy * dy);
    return length == 0 ? Offset.zero : Offset(dx / length, dy / length);
  }
}

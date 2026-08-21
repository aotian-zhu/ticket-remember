import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:ticket_app/ticketing/ticket_domain.dart';

class ElectronicTicketCard extends StatelessWidget {
  const ElectronicTicketCard({
    super.key,
    required this.memory,
    required this.language,
    this.height = 220,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OriginalTicketArtwork(
        memory: memory,
        language: language,
        showDetails: true,
      ),
    );
  }
}

class OriginalTicketArtwork extends StatelessWidget {
  const OriginalTicketArtwork({
    super.key,
    required this.memory,
    required this.language,
    required this.showDetails,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    final Uint8List imageBytes = base64Decode(memory.imageBase64);
    final List<Color> colors = memory.type.colors;
    final _TicketVisualSpec spec = _TicketVisualSpec.fromType(memory.type);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(spec.borderRadius),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors.first.withValues(alpha: 0.24),
                blurRadius: 30,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(spec.borderRadius),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.memory(imageBytes, fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.black.withValues(alpha: 0.10),
                        Colors.black.withValues(alpha: showDetails ? 0.18 : 0.08),
                        Colors.black.withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
                _MaterialOverlay(
                  material: memory.material,
                  colors: colors,
                ),
                if (spec.showPerforation)
                  Align(
                    alignment: spec.perforationAlignment,
                    child: Container(
                      width: double.infinity,
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            Colors.white.withValues(alpha: 0.00),
                            Colors.white.withValues(alpha: 0.38),
                            Colors.white.withValues(alpha: 0.00),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Row(
                    children: <Widget>[
                      _TopBadge(label: memory.type.label(language)),
                      const Spacer(),
                      _TopBadge(label: memory.material.label(language)),
                    ],
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        memory.title,
                        maxLines: showDetails ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: showDetails ? spec.titleSize : 20,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                          shadows: const <Shadow>[
                            Shadow(
                              blurRadius: 16,
                              color: Color(0x66000000),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _buildTicketCaption(memory),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.86),
                        ),
                      ),
                      if (showDetails) ...<Widget>[
                        const SizedBox(height: 12),
                        _ElectronicTicketMetaRow(memory: memory),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (spec.showSideNotches)
          Positioned(
            left: -12,
            top: 0,
            bottom: 0,
            child: _TicketStubNotch(color: spec.notchColor),
          ),
        if (spec.showSideNotches)
          Positioned(
            right: -12,
            top: 0,
            bottom: 0,
            child: _TicketStubNotch(color: spec.notchColor),
          ),
      ],
    );
  }
}

class _TicketVisualSpec {
  const _TicketVisualSpec({
    required this.borderRadius,
    required this.titleSize,
    required this.showSideNotches,
    required this.showPerforation,
    required this.perforationAlignment,
    required this.notchColor,
  });

  final double borderRadius;
  final double titleSize;
  final bool showSideNotches;
  final bool showPerforation;
  final Alignment perforationAlignment;
  final Color notchColor;

  factory _TicketVisualSpec.fromType(TicketType type) {
    switch (type) {
      case TicketType.train:
        return const _TicketVisualSpec(
          borderRadius: 24,
          titleSize: 23,
          showSideNotches: true,
          showPerforation: true,
          perforationAlignment: Alignment.center,
          notchColor: Color(0xFF0B1220),
        );
      case TicketType.flight:
        return const _TicketVisualSpec(
          borderRadius: 30,
          titleSize: 24,
          showSideNotches: true,
          showPerforation: true,
          perforationAlignment: Alignment(0, -0.15),
          notchColor: Color(0xFF0B1220),
        );
      case TicketType.movie:
        return const _TicketVisualSpec(
          borderRadius: 18,
          titleSize: 25,
          showSideNotches: false,
          showPerforation: true,
          perforationAlignment: Alignment.center,
          notchColor: Color(0xFF0B1220),
        );
      case TicketType.concert:
        return const _TicketVisualSpec(
          borderRadius: 32,
          titleSize: 26,
          showSideNotches: true,
          showPerforation: false,
          perforationAlignment: Alignment.center,
          notchColor: Color(0xFF0B1220),
        );
      case TicketType.scenic:
        return const _TicketVisualSpec(
          borderRadius: 28,
          titleSize: 24,
          showSideNotches: false,
          showPerforation: false,
          perforationAlignment: Alignment.center,
          notchColor: Color(0xFF0B1220),
        );
      case TicketType.other:
        return const _TicketVisualSpec(
          borderRadius: 28,
          titleSize: 24,
          showSideNotches: true,
          showPerforation: false,
          perforationAlignment: Alignment.center,
          notchColor: Color(0xFF0B1220),
        );
    }
  }
}

class _TopBadge extends StatelessWidget {
  const _TopBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MaterialOverlay extends StatelessWidget {
  const _MaterialOverlay({
    required this.material,
    required this.colors,
  });

  final TicketMaterial material;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    switch (material) {
      case TicketMaterial.original:
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
        );
      case TicketMaterial.matte:
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                Colors.white.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
        );
      case TicketMaterial.holographic:
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    colors.first.withValues(alpha: 0.18),
                    const Color(0xFF67E8F9).withValues(alpha: 0.18),
                    const Color(0xFFF9A8D4).withValues(alpha: 0.16),
                    colors.last.withValues(alpha: 0.16),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 90,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      Colors.white.withValues(alpha: 0.00),
                      Colors.white.withValues(alpha: 0.22),
                      Colors.white.withValues(alpha: 0.00),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      case TicketMaterial.prism:
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    const Color(0xFF60A5FA).withValues(alpha: 0.20),
                    const Color(0xFF22D3EE).withValues(alpha: 0.14),
                    const Color(0xFFF472B6).withValues(alpha: 0.18),
                    const Color(0xFFFDE68A).withValues(alpha: 0.12),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              ),
            ),
            IgnorePointer(
              child: CustomPaint(
                painter: _PrismPainter(),
              ),
            ),
          ],
        );
    }
  }
}

class _PrismPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.18);

    for (double x = -size.height; x < size.width; x += 28) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TicketStubNotch extends StatelessWidget {
  const _TicketStubNotch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        width: 24,
        height: 52,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _ElectronicTicketMetaRow extends StatelessWidget {
  const _ElectronicTicketMetaRow({required this.memory});

  final TicketMemory memory;

  @override
  Widget build(BuildContext context) {
    if (memory.type.supportsRoute &&
        memory.routeFrom.isNotEmpty &&
        memory.routeTo.isNotEmpty) {
      return Row(
        children: <Widget>[
          Expanded(child: _MetaPill(label: 'FROM', value: memory.routeFrom)),
          const SizedBox(width: 8),
          Expanded(child: _MetaPill(label: 'TO', value: memory.routeTo)),
          const SizedBox(width: 8),
          Expanded(child: _MetaPill(label: 'DATE', value: memory.date)),
        ],
      );
    }

    return Row(
      children: <Widget>[
        Expanded(child: _MetaPill(label: 'PLACE', value: memory.venue)),
        const SizedBox(width: 8),
        Expanded(child: _MetaPill(label: 'DATE', value: memory.date)),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.black.withValues(alpha: 0.22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.1,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

String _buildTicketCaption(TicketMemory memory) {
  if (memory.type.supportsRoute &&
      memory.routeFrom.isNotEmpty &&
      memory.routeTo.isNotEmpty) {
    return '${memory.date}  ·  ${memory.routeFrom} -> ${memory.routeTo}';
  }

  if (memory.venue.isNotEmpty) {
    return '${memory.date}  ·  ${memory.venue}';
  }

  return memory.date;
}

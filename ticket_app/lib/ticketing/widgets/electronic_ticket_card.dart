import 'dart:convert';
import 'dart:typed_data';
import 'dart:math' as math;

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
    if (memory.type == TicketType.train) {
      return _ChinaTrainTicketArtwork(
        memory: memory,
        language: language,
        showDetails: showDetails,
      );
    }

    final _TicketVisualSpec spec = _TicketVisualSpec.fromType(memory.type);
    final List<Color> colors = memory.type.colors;
    final bool hasOriginalImage = memory.imageBase64.trim().isNotEmpty;
    final Uint8List? imageBytes =
        hasOriginalImage ? base64Decode(memory.imageBase64) : null;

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
                if (imageBytes != null)
                  Image.memory(imageBytes, fit: BoxFit.cover)
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          colors.first.withValues(alpha: 0.96),
                          colors[1].withValues(alpha: 0.88),
                          colors.last.withValues(alpha: 0.78),
                        ],
                      ),
                    ),
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        colors.first.withValues(
                          alpha: showDetails ? 0.28 : 0.16,
                        ),
                        colors[1].withValues(alpha: showDetails ? 0.12 : 0.08),
                        colors.last.withValues(
                          alpha: showDetails ? 0.22 : 0.14,
                        ),
                      ],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.black.withValues(alpha: 0.10),
                        Colors.black.withValues(
                          alpha: showDetails ? 0.18 : 0.12,
                        ),
                        Colors.black.withValues(
                          alpha: showDetails ? 0.72 : 0.58,
                        ),
                      ],
                    ),
                  ),
                ),
                _MaterialOverlay(material: memory.material, colors: colors),
                if (imageBytes == null)
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-0.75, -0.8),
                          radius: 1.2,
                          colors: <Color>[
                            Colors.white.withValues(alpha: 0.16),
                            Colors.white.withValues(alpha: 0.00),
                          ],
                        ),
                      ),
                    ),
                  ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                      borderRadius: BorderRadius.circular(spec.borderRadius),
                    ),
                  ),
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
                Positioned.fill(
                  child: _TicketTemplateOverlay(
                    memory: memory,
                    language: language,
                    spec: spec,
                    showDetails: showDetails,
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

class _ChinaTrainTicketArtwork extends StatelessWidget {
  const _ChinaTrainTicketArtwork({
    required this.memory,
    required this.language,
    required this.showDetails,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double scale = math
            .min(constraints.maxWidth / 430, constraints.maxHeight / 212)
            .clamp(0.78, 1.32);

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF6B8EAA).withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFB2D3E5),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          const Color(0xFFC1DDED),
                          const Color(0xFFB0D2E5),
                          const Color(0xFF9BC4DC),
                        ],
                      ),
                    ),
                  ),
                ),
                CustomPaint(
                  painter: _TraditionalTrainTicketPainter(),
                  child: const SizedBox.expand(),
                ),
                Positioned(
                  left: 18 * scale,
                  top: 12 * scale,
                  child: Text(
                    _displayRecordNumber(memory.serialNumber),
                    style: TextStyle(
                      fontSize: 20 * scale,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFCD2E2E),
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                Positioned(
                  right: 18 * scale,
                  top: 13 * scale,
                  child: Text(
                    language == AppLanguage.zh ? '中国铁路' : 'CHINA RAILWAY',
                    style: TextStyle(
                      fontSize: 11 * scale,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF4B5563),
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Positioned(
                  left: 18 * scale,
                  right: 18 * scale,
                  top: 46 * scale,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: _TrainStationTitle(
                          station: memory.routeFrom,
                          alignEnd: false,
                          scale: scale,
                        ),
                      ),
                      SizedBox(width: 10 * scale),
                      Column(
                        children: <Widget>[
                          Text(
                            _displayTrainNumber(memory.extraInfo),
                            style: TextStyle(
                              fontSize: 20 * scale,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          SizedBox(height: 8 * scale),
                          Container(
                            width: 46 * scale,
                            height: 1.4 * scale,
                            color: const Color(0xFF84B9D8),
                          ),
                        ],
                      ),
                      SizedBox(width: 10 * scale),
                      Expanded(
                        child: _TrainStationTitle(
                          station: memory.routeTo,
                          alignEnd: true,
                          scale: scale,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 18 * scale,
                  right: 18 * scale,
                  top: 110 * scale,
                  child: Wrap(
                    spacing: 10 * scale,
                    runSpacing: 8 * scale,
                    children: <Widget>[
                      _TrainMetaCell(
                        label: language == AppLanguage.zh ? '发车日期' : 'DATE',
                        value: _displayTrainDate(memory.date),
                        width: 132 * scale,
                        scale: scale,
                      ),
                      _TrainMetaCell(
                        label: language == AppLanguage.zh ? '发车时间' : 'TIME',
                        value: _displayDepartureTime(memory),
                        width: 82 * scale,
                        scale: scale,
                      ),
                      _TrainMetaCell(
                        label: language == AppLanguage.zh ? '车厢号' : 'COACH',
                        value: _displayCoachNumber(memory),
                        width: 70 * scale,
                        scale: scale,
                      ),
                      _TrainMetaCell(
                        label: language == AppLanguage.zh ? '座位号' : 'SEAT',
                        value: _displaySeatNumber(memory),
                        width: 86 * scale,
                        scale: scale,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 18 * scale,
                  right: 18 * scale,
                  bottom: 36 * scale,
                  child: Text(
                    language == AppLanguage.zh
                        ? '个人馆藏记录票 · 仅作回忆归档'
                        : 'Personal archive ticket record',
                    style: TextStyle(
                      fontSize: 11.5 * scale,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF334155),
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 24 * scale,
                    color: const Color(0xFF8FC8E4),
                    padding: EdgeInsets.symmetric(horizontal: 18 * scale),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${_displayTrainNumber(memory.extraInfo)}    ${_displayStation(memory.routeFrom)} - ${_displayStation(memory.routeTo)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ),
                if (showDetails) const SizedBox.shrink(),
              ],
            ),
          ),
        );
      },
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
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _TrainStationTitle extends StatelessWidget {
  const _TrainStationTitle({
    required this.station,
    required this.alignEnd,
    required this.scale,
  });

  final String station;
  final bool alignEnd;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Text(
      _displayStation(station),
      maxLines: 1,
      textAlign: alignEnd ? TextAlign.end : TextAlign.start,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 25 * scale,
        height: 1.04,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF0F172A),
      ),
    );
  }
}

class _TrainMetaCell extends StatelessWidget {
  const _TrainMetaCell({
    required this.label,
    required this.value,
    required this.width,
    required this.scale,
  });

  final String label;
  final String value;
  final double width;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontSize: 10 * scale,
              letterSpacing: 0.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF3F5566),
            ),
          ),
          SizedBox(height: 4 * scale),
          Text(
            value.trim().isEmpty ? '--' : value.trim(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5 * scale,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }
}

class _TraditionalTrainTicketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint wavePaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = const Color(0xFF74AECD);

    for (
      double y = size.height * 0.18;
      y < size.height;
      y += size.height * 0.22
    ) {
      final Path path =
          Path()
            ..moveTo(-20, y)
            ..quadraticBezierTo(
              size.width * 0.28,
              y - 18,
              size.width * 0.58,
              y + 10,
            )
            ..quadraticBezierTo(
              size.width * 0.82,
              y + 26,
              size.width + 20,
              y - 6,
            );
      canvas.drawPath(path, wavePaint);
    }

    final Paint linePaint =
        Paint()
          ..strokeWidth = 1
          ..color = const Color(0xFF8FBBD4);
    canvas.drawLine(
      Offset(size.width * 0.07, size.height * 0.66),
      Offset(size.width * 0.93, size.height * 0.66),
      linePaint,
    );

    final Paint stripPaint = Paint()..color = const Color(0xFF78B8DA);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 24, size.width, 24),
      stripPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TicketTemplateOverlay extends StatelessWidget {
  const _TicketTemplateOverlay({
    required this.memory,
    required this.language,
    required this.spec,
    required this.showDetails,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final _TicketVisualSpec spec;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    if (!showDetails) {
      return _MinimalTicketOverlay(memory: memory, language: language);
    }

    switch (memory.type) {
      case TicketType.concert:
        return _ConcertTemplate(memory: memory, language: language, spec: spec);
      case TicketType.train:
        return _TrainTemplate(memory: memory, language: language, spec: spec);
      case TicketType.flight:
        return _FlightTemplate(memory: memory, language: language, spec: spec);
      case TicketType.movie:
        return _MovieTemplate(memory: memory, language: language, spec: spec);
      case TicketType.scenic:
        return _ScenicTemplate(memory: memory, language: language, spec: spec);
      case TicketType.other:
        return _ArchiveTemplate(memory: memory, language: language, spec: spec);
    }
  }
}

class _MinimalTicketOverlay extends StatelessWidget {
  const _MinimalTicketOverlay({required this.memory, required this.language});

  final TicketMemory memory;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _TopBadge(label: memory.type.label(language)),
              const Spacer(),
              _TopBadge(label: memory.material.label(language)),
            ],
          ),
          const Spacer(),
          Text(
            memory.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 22,
              height: 1.05,
              fontWeight: FontWeight.w900,
              shadows: <Shadow>[
                Shadow(blurRadius: 16, color: Color(0x66000000)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.black.withValues(alpha: 0.24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Text(
                  memory.type.shortLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                memory.date,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.84),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConcertTemplate extends StatelessWidget {
  const _ConcertTemplate({
    required this.memory,
    required this.language,
    required this.spec,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final _TicketVisualSpec spec;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _TopBadge(label: memory.type.label(language)),
              const SizedBox(width: 8),
              _TopBadge(label: _localized(language, '现场存档', 'LIVE ARCHIVE')),
              const Spacer(),
              _TopBadge(label: memory.material.label(language)),
            ],
          ),
          const Spacer(),
          Container(
            width: 52,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFF472B6), Color(0xFF22D3EE)],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            memory.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: spec.titleSize,
              height: 1.02,
              fontWeight: FontWeight.w900,
              shadows: const <Shadow>[
                Shadow(blurRadius: 18, color: Color(0x8A000000)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _firstNonEmpty(memory.extraInfo, memory.venue, memory.note),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0.6,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '场馆', 'VENUE'),
                  value: memory.venue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '日期', 'DATE'),
                  value: memory.date,
                ),
              ),
              if (memory.seatInfo.isNotEmpty) ...<Widget>[
                const SizedBox(width: 10),
                Expanded(
                  child: _GlassInfoChip(
                    label: _localized(language, '座位', 'SEAT'),
                    value: memory.seatInfo,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TrainTemplate extends StatelessWidget {
  const _TrainTemplate({
    required this.memory,
    required this.language,
    required this.spec,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final _TicketVisualSpec spec;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _TopBadge(label: memory.type.label(language)),
              const Spacer(),
              _TopBadge(label: memory.material.label(language)),
            ],
          ),
          const Spacer(),
          Text(
            _localized(language, '列车行程', 'RAIL PASSAGE'),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.8,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.74),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _RouteStationBlock(
                  label: _localized(language, '出发', 'FROM'),
                  code: _compactCode(memory.routeFrom),
                  name: memory.routeFrom,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
              Expanded(
                child: _RouteStationBlock(
                  label: _localized(language, '到达', 'TO'),
                  code: _compactCode(memory.routeTo),
                  name: memory.routeTo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '车次', 'TRAIN'),
                  value: _displayOrDash(memory.extraInfo),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '日期', 'DATE'),
                  value: memory.date,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '席位', 'SEAT'),
                  value: _displayOrDash(memory.seatInfo),
                ),
              ),
            ],
          ),
          if (memory.serialNumber.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              '${_localized(language, '票号', 'SERIAL')}  ${memory.serialNumber}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.8,
                color: Colors.white.withValues(alpha: 0.74),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlightTemplate extends StatelessWidget {
  const _FlightTemplate({
    required this.memory,
    required this.language,
    required this.spec,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final _TicketVisualSpec spec;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _TopBadge(label: memory.type.label(language)),
                    const Spacer(),
                    _TopBadge(label: memory.material.label(language)),
                  ],
                ),
                const Spacer(),
                Text(
                  _localized(language, '登机通行', 'BOARDING PASS'),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.74),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: _AirportCodeBlock(
                        code: _compactCode(memory.routeFrom),
                        name: memory.routeFrom,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Icon(
                        Icons.flight_takeoff_rounded,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.86),
                      ),
                    ),
                    Expanded(
                      child: _AirportCodeBlock(
                        code: _compactCode(memory.routeTo),
                        name: memory.routeTo,
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _firstNonEmpty(memory.title, memory.venue),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _GlassInfoChip(
                        label: _localized(language, '机场', 'AIRPORT'),
                        value: memory.venue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _GlassInfoChip(
                        label: _localized(language, '航班', 'FLIGHT'),
                        value: _displayOrDash(memory.extraInfo),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 84,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.black.withValues(alpha: 0.24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: Column(
              children: <Widget>[
                Transform.rotate(
                  angle: -math.pi / 2,
                  child: Text(
                    'BOARD',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 2.2,
                      fontWeight: FontWeight.w800,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ),
                const Spacer(),
                _StubMetric(
                  label: _localized(language, '日期', 'DATE'),
                  value: _compactDate(memory.date),
                ),
                const SizedBox(height: 10),
                _StubMetric(
                  label: _localized(language, '座位', 'SEAT'),
                  value: _displayOrDash(memory.seatInfo),
                ),
                if (memory.serialNumber.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  _StubMetric(
                    label: _localized(language, '编号', 'NO.'),
                    value: memory.serialNumber,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieTemplate extends StatelessWidget {
  const _MovieTemplate({
    required this.memory,
    required this.language,
    required this.spec,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final _TicketVisualSpec spec;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _TopBadge(label: memory.type.label(language)),
              const Spacer(),
              _TopBadge(label: memory.material.label(language)),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List<Widget>.generate(
              9,
              (int index) => Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.42),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const Spacer(),
          Text(
            _localized(language, '银幕存根', 'NOW SHOWING'),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.9,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.74),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            memory.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: spec.titleSize,
              height: 1.02,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _firstNonEmpty(memory.extraInfo, memory.venue),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0.6,
              color: Colors.white.withValues(alpha: 0.84),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '影院', 'CINEMA'),
                  value: memory.venue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '日期', 'DATE'),
                  value: memory.date,
                ),
              ),
              if (memory.seatInfo.isNotEmpty) ...<Widget>[
                const SizedBox(width: 10),
                Expanded(
                  child: _GlassInfoChip(
                    label: _localized(language, '座位', 'SEAT'),
                    value: memory.seatInfo,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ScenicTemplate extends StatelessWidget {
  const _ScenicTemplate({
    required this.memory,
    required this.language,
    required this.spec,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final _TicketVisualSpec spec;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _TopBadge(label: memory.type.label(language)),
              const Spacer(),
              _TopBadge(label: memory.material.label(language)),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: const Color(0xFFFDE68A).withValues(alpha: 0.20),
              border: Border.all(
                color: const Color(0xFFFDE68A).withValues(alpha: 0.48),
              ),
            ),
            child: Text(
              _localized(language, '自然展签', 'SCENIC PASS'),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            memory.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: spec.titleSize,
              height: 1.04,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _firstNonEmpty(memory.venue, memory.extraInfo),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '票种', 'PASS'),
                  value: _displayOrDash(memory.extraInfo),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '日期', 'DATE'),
                  value: memory.date,
                ),
              ),
              if (memory.hasValue) ...<Widget>[
                const SizedBox(width: 10),
                Expanded(
                  child: _GlassInfoChip(
                    label: _localized(language, '价值', 'VALUE'),
                    value: '${memory.valueCurrency} ${memory.valueAmount}',
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ArchiveTemplate extends StatelessWidget {
  const _ArchiveTemplate({
    required this.memory,
    required this.language,
    required this.spec,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final _TicketVisualSpec spec;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _TopBadge(label: memory.type.label(language)),
              const Spacer(),
              _TopBadge(label: memory.material.label(language)),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.black.withValues(alpha: 0.24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: Text(
              _localized(language, '未分类馆藏', 'OPEN ARCHIVE'),
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
                color: Colors.white.withValues(alpha: 0.84),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            memory.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: spec.titleSize,
              height: 1.04,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _buildTicketCaption(memory),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.84),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '地点', 'PLACE'),
                  value: memory.venue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GlassInfoChip(
                  label: _localized(language, '日期', 'DATE'),
                  value: memory.date,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MaterialOverlay extends StatelessWidget {
  const _MaterialOverlay({required this.material, required this.colors});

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
            IgnorePointer(child: CustomPaint(painter: _PrismPainter())),
          ],
        );
    }
  }
}

class _PrismPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
        Paint()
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

class _GlassInfoChip extends StatelessWidget {
  const _GlassInfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.0,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.68),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _RouteStationBlock extends StatelessWidget {
  const _RouteStationBlock({
    required this.label,
    required this.code,
    required this.name,
  });

  final String label;
  final String code;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.66),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          code,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 28,
            height: 0.95,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.84),
          ),
        ),
      ],
    );
  }
}

class _AirportCodeBlock extends StatelessWidget {
  const _AirportCodeBlock({
    required this.code,
    required this.name,
    this.alignEnd = false,
  });

  final String code;
  final String name;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          code,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 30,
            height: 0.94,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.82),
          ),
        ),
      ],
    );
  }
}

class _StubMetric extends StatelessWidget {
  const _StubMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.64),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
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
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

String _displayRecordNumber(String value) {
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '000001';
  }
  final String digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) {
    return trimmed;
  }
  return digits.padLeft(6, '0');
}

String _displayTrainNumber(String value) {
  final String trimmed = value.trim();
  return trimmed.isEmpty ? 'G0000' : trimmed.toUpperCase();
}

String _displayTrainDate(String value) {
  final String trimmed = value.trim();
  final RegExpMatch? match = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})',
  ).firstMatch(trimmed);
  if (match != null) {
    return '${match.group(1)}年${match.group(2)}月${match.group(3)}日';
  }
  return trimmed.isEmpty ? '2026年09月01日' : trimmed;
}

String _displayDepartureTime(TicketMemory memory) {
  final String direct = memory.departureTime.trim();
  if (direct.isNotEmpty) {
    return direct;
  }

  final RegExpMatch? match = RegExp(
    r'(\d{1,2}:\d{2})',
  ).firstMatch(memory.extraInfo);
  return match?.group(1) ?? '--:--';
}

String _displayCoachNumber(TicketMemory memory) {
  final String direct = memory.coachNumber.trim();
  if (direct.isNotEmpty) {
    return direct.endsWith('车') ? direct : '$direct车';
  }

  final RegExpMatch? match = RegExp(
    r'(\d{1,2})\s*(?:车|车厢)',
  ).firstMatch(memory.seatInfo);
  if (match != null) {
    return '${match.group(1)}车';
  }
  return '--车';
}

String _displaySeatNumber(TicketMemory memory) {
  final String direct = memory.seatNumber.trim();
  if (direct.isNotEmpty) {
    return direct;
  }

  final RegExpMatch? match = RegExp(
    r'(?:\d{1,2}\s*(?:车|车厢)\s*)?([A-Za-z]?\d+[A-Za-z]?号?|[A-Za-z]?\d+[A-Za-z]?)',
  ).firstMatch(memory.seatInfo);
  return match?.group(1) ?? '--';
}

String _displayStation(String value) {
  final String trimmed = value.trim();
  return trimmed.isEmpty ? '--' : trimmed;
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

String _localized(AppLanguage language, String zh, String en) {
  return language == AppLanguage.zh ? zh : en;
}

String _displayOrDash(String value) {
  final String trimmed = value.trim();
  return trimmed.isEmpty ? '--' : trimmed;
}

String _firstNonEmpty(String first, String second, [String third = '']) {
  for (final String value in <String>[first, second, third]) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
  }
  return '--';
}

String _compactCode(String value) {
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '--';
  }

  if (RegExp(r'^[A-Za-z\s]+$').hasMatch(trimmed)) {
    final String initials =
        trimmed
            .split(RegExp(r'\s+'))
            .where((String item) => item.isNotEmpty)
            .map((String item) => item.substring(0, 1))
            .take(4)
            .join()
            .toUpperCase();
    if (initials.isNotEmpty) {
      return initials;
    }
  }

  final String normalized = trimmed.toUpperCase();
  return normalized.length <= 4 ? normalized : normalized.substring(0, 4);
}

String _compactDate(String value) {
  final String trimmed = value.trim();
  if (trimmed.length <= 5) {
    return trimmed.isEmpty ? '--' : trimmed;
  }

  if (trimmed.contains('-') && trimmed.length >= 10) {
    return trimmed.substring(5, 10);
  }

  return trimmed.length <= 10 ? trimmed : trimmed.substring(0, 10);
}

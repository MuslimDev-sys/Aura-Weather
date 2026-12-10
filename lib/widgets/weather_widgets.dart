import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/weather.dart';
import '../state/app_controller.dart';
import '../theme/weather_palette.dart';
import '../utils/weather_visuals.dart';
import 'card_help.dart';

CardHelp _card(
  ({String title, String summary, List<String> points}) data,
) =>
    CardHelp(title: data.title, summary: data.summary, points: data.points);

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.help,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final CardHelp? help;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    final radius = BorderRadius.circular(26);
    final card = Material(
      color: palette.card,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ??
            (help == null ? null : () => showCardHelp(context, help!)),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: palette.border),
          ),
          child: child,
        ),
      ),
    );
    if (help == null) return card;
    return Semantics(
      hint: AppStrings.of(context).tapForExplanation,
      child: card,
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.help});

  final String title;
  final Widget? trailing;
  final CardHelp? help;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                color: WeatherPalette.of(context).muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: AppStrings.of(context).isArabic ? 0 : 1.2,
              ),
            ),
          ),
          ?trailing,
          if (help != null)
            HelpButton(
              help: help!,
              color: WeatherPalette.of(context).icon,
            ),
        ],
      ),
    );
  }
}

class WeatherGlyph extends StatelessWidget {
  const WeatherGlyph({
    super.key,
    required this.code,
    required this.isDay,
    this.size = 28,
    this.color,
  });

  final int code;
  final bool isDay;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    final icon = weatherIcon(code, isDay: isDay);
    return Icon(icon, size: size, color: color ?? palette.icon);
  }
}

class CurrentHeader extends StatelessWidget {
  const CurrentHeader({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    final s = AppStrings.of(context);
    final bundle = controller.weather!;
    final current = bundle.current;
    final today = bundle.today;
    final localNow = bundle.localNow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          clockLabel(localNow,
              use24Hour: controller.use24Hour,
              locale: 'en'),
          style: TextStyle(color: palette.muted, fontSize: 13),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      '${controller.temperatureValue(current.temperature)}°',
                      maxLines: 1,
                      style: TextStyle(
                        color: palette.foreground,
                        fontSize: 92,
                        fontWeight: FontWeight.w200,
                        height: 0.95,
                        letterSpacing: -3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.weatherDescription(current.weatherCode),
                    style: TextStyle(
                      color: palette.foreground,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${s.feelsLike} ${controller.temperature(current.apparentTemperature)}'
                    '${today == null ? '' : '  ·  ${s.highLow(controller.temperatureValue(today.maxTemperature), controller.temperatureValue(today.minTemperature))}'}',
                    style: TextStyle(color: palette.muted, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.isLight
                        ? Colors.white.withValues(alpha: 0.6)
                        : Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: WeatherGlyph(
                    code: current.weatherCode,
                    isDay: current.isDay,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  current.isDay ? s.day : s.night,
                  style: TextStyle(color: palette.muted, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class HourlySection extends StatelessWidget {
  const HourlySection({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    final s = AppStrings.of(context);
    final hours = controller.nextHours;
    if (hours.isEmpty) return const SizedBox.shrink();

    final values = hours
        .map((h) => controller.convertTemperature(h.temperature))
        .toList();
    final labels = List<String>.generate(hours.length, (i) {
      if (i == 0) return s.now;
      if (i % 4 == 0) {
        return hourLabel(hours[i].time,
                use24Hour: controller.use24Hour,
                locale: 'en')
            .split(':')
            .first;
      }
      return '';
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(s.next24Hours, help: _card(s.hourlyHelp)),
        GlassCard(
          help: _card(s.hourlyHelp),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
          child: Column(
            children: [
              SizedBox(
                height: 140,
                width: double.infinity,
                child: CustomPaint(
                  painter: _TrendPainter(
                    values: values,
                    labels: labels,
                    reverse: s.isArabic,
                    lineColor: palette.foreground,
                    labelColor: palette.muted,
                    fillColor: palette.foreground,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 118.0 *
                    math.max(1.0, MediaQuery.textScalerOf(context).scale(1)),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: hours.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final hour = hours[index];
                    return SizedBox(
                      width: controller.use24Hour ? 58 : 66,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            index == 0
                                ? s.now
                                : hourLabel(hour.time,
                                    use24Hour: controller.use24Hour,
                                    locale: 'en'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: index == 0
                                  ? palette.foreground
                                  : palette.muted,
                              fontSize: 12,
                              fontWeight: index == 0
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          WeatherGlyph(
                            code: hour.weatherCode,
                            isDay: hour.isDay,
                            size: 26,
                          ),
                          SizedBox(
                            height: 14,
                            child: hour.precipitationProbability >= 10
                                ? Text(
                                    '${hour.precipitationProbability}%',
                                    style: TextStyle(
                                      color: palette.precipitation,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : null,
                          ),
                          Text(
                            '${controller.temperatureValue(hour.temperature)}°',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.foreground,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.labels,
    required this.reverse,
    required this.lineColor,
    required this.labelColor,
    required this.fillColor,
  });

  final List<double> values;
  final List<String> labels;
  final bool reverse;
  final Color lineColor;
  final Color labelColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    const top = 26.0;
    const bottom = 24.0;
    final chartHeight = math.max(10.0, size.height - top - bottom);
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = math.max(1.0, maxValue - minValue);

    Offset point(int i) {
      final fraction = i / (values.length - 1);
      final usable = size.width - 8;
      final x = reverse
          ? size.width - 4 - fraction * usable
          : 4 + fraction * usable;
      final ratio = (values[i] - minValue) / range;
      final y = top + (1 - ratio) * chartHeight;
      return Offset(x, y);
    }

    final line = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      final prev = point(i - 1);
      final current = point(i);
      final midX = (prev.dx + current.dx) / 2;
      line.cubicTo(midX, prev.dy, midX, current.dy, current.dx, current.dy);
    }

    final fill = Path.from(line)
      ..lineTo(point(values.length - 1).dx, size.height - bottom)
      ..lineTo(point(0).dx, size.height - bottom)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fillColor.withValues(alpha: 0.28),
            fillColor.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, top, size.width, chartHeight)),
    );

    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < values.length; i++) {
      final p = point(i);
      canvas.drawCircle(p, 2.4, Paint()..color = lineColor);
      if (labels[i].isEmpty) continue;

      final text = '${values[i].round()}°';
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: lineColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            fontFamily: 'Cairo',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(p.dx - painter.width / 2, p.dy - painter.height - 8),
      );
    }

    for (var i = 0; i < labels.length; i++) {
      if (labels[i].isEmpty) continue;
      final p = point(i);
      final painter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
              color: labelColor, fontSize: 11, fontFamily: 'Cairo'),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = (p.dx - painter.width / 2)
          .clamp(0.0, size.width - painter.width)
          .toDouble();
      painter.paint(canvas, Offset(dx, size.height - bottom + 6));
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.labels != labels ||
      oldDelegate.lineColor != lineColor;
}

class DailySection extends StatefulWidget {
  const DailySection({super.key, required this.controller});

  final AppController controller;

  @override
  State<DailySection> createState() => _DailySectionState();
}

class _DailySectionState extends State<DailySection> {
  int? _expanded;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final bundle = widget.controller.weather!;
    final days = bundle.daily;
    if (days.isEmpty) return const SizedBox.shrink();
    final weekMin = days.map((d) => d.minTemperature).reduce(math.min);
    final weekMax = days.map((d) => d.maxTemperature).reduce(math.max);
    final now = bundle.localNow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(s.sevenDay, help: _card(s.dailyHelp)),
        GlassCard(
          help: _card(s.dailyHelp),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < days.length; i++) ...[
                _DayRow(
                  day: days[i],
                  now: now,
                  weekMin: weekMin,
                  weekMax: weekMax,
                  controller: widget.controller,
                  expanded: _expanded == i,
                  onTap: () =>
                      setState(() => _expanded = _expanded == i ? null : i),
                ),
                if (i != days.length - 1)
                  Divider(
                    height: 1,
                    color: WeatherPalette.of(context).border,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.now,
    required this.weekMin,
    required this.weekMax,
    required this.controller,
    required this.expanded,
    required this.onTap,
  });

  final DailyPoint day;
  final DateTime now;
  final double weekMin;
  final double weekMax;
  final AppController controller;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    final s = AppStrings.of(context);
    final total = math.max(1.0, weekMax - weekMin);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            LayoutBuilder(builder: (context, constraints) {
              final compact = constraints.maxWidth < 270;
              return Row(
              children: [
                SizedBox(
                  width: compact ? 64 : 86,
                  child: Text(
                    dayLabel(day.date, now, s),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                WeatherGlyph(
                  code: day.weatherCode,
                  isDay: true,
                  size: 24,
                ),
                const SizedBox(width: 6),
                if (!compact)
                  SizedBox(
                    width: 40,
                    child: Text(
                      day.precipitationProbabilityMax >= 10
                          ? '${day.precipitationProbabilityMax}%'
                          : '',
                      style: TextStyle(
                        color: palette.precipitation,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Text(
                  '${controller.temperatureValue(day.minTemperature)}°',
                  style: TextStyle(color: palette.muted, fontSize: 14),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final left = (day.minTemperature - weekMin) /
                          total *
                          constraints.maxWidth;
                      final width = (day.maxTemperature - day.minTemperature) /
                          total *
                          constraints.maxWidth;
                      return SizedBox(
                        height: 6,
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: palette.isLight
                                    ? Colors.black.withValues(alpha: 0.10)
                                    : Colors.white.withValues(alpha: 0.20),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            Positioned(
                              left: left.clamp(0.0, constraints.maxWidth),
                              width: math.max(6.0, width),
                              top: 0,
                              bottom: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF8BC34A),
                                      Color(0xFFFFCA28),
                                      Color(0xFFFF7043),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 34,
                  child: Text(
                    '${controller.temperatureValue(day.maxTemperature)}°',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: palette.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  color: palette.muted,
                  size: 20,
                ),
              ],
            );
            }),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: expanded
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _Chip(
                            icon: Icons.wb_sunny_outlined,
                            label: s.uvChip(
                              day.uvIndexMax.toStringAsFixed(1),
                              s.uvLabel(day.uvIndexMax),
                            ),
                          ),
                          _Chip(
                            icon: Icons.air,
                            label: s.windChip(
                                controller.windSpeed(day.windSpeedMax)),
                          ),
                          _Chip(
                            icon: Icons.umbrella,
                            label:
                                '${day.precipitationSum.toStringAsFixed(1)} ${s.unitsShortMm}',
                          ),
                          _Chip(
                            icon: Icons.wb_twilight,
                            label:
                                '${clockLabel(day.sunrise, use24Hour: controller.use24Hour, locale: 'en')} / ${clockLabel(day.sunset, use24Hour: controller.use24Hour, locale: 'en')}',
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.isLight
            ? Colors.black.withValues(alpha: 0.05)
            : Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: palette.muted),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: palette.foreground, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class DetailsSection extends StatelessWidget {
  const DetailsSection({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final bundle = controller.weather!;
    final current = bundle.current;
    final today = bundle.today;
    final uv = today?.uvIndexMax ?? 0;

    final items = <_DetailItem>[
      _DetailItem(Icons.thermostat, s.feelsLike,
          controller.temperature(current.apparentTemperature),
          _card(s.feelsLikeHelp)),
      _DetailItem(Icons.water_drop, s.humidity,
          '${current.humidity}%', _card(s.humidityHelp),
          s.humidityLabel(current.humidity)),
      _DetailItem(Icons.air, s.wind,
          controller.windSpeed(current.windSpeed), _card(s.windHelp),
          '${s.windDirection(current.windDirection)} · ${s.gusts} ${controller.windSpeed(current.windGusts)}'),
      _DetailItem(Icons.speed, s.pressure,
          '${current.pressure.round()} hPa', _card(s.pressureHelp)),
      _DetailItem(Icons.wb_sunny_outlined, s.uvIndex,
          uv.toStringAsFixed(1), _card(s.uvHelp), s.uvLabel(uv), uvColor(uv)),
      _DetailItem(Icons.cloud, s.cloudCover,
          '${current.cloudCover.round()}%', _card(s.cloudCoverHelp)),
      _DetailItem(Icons.visibility, s.visibility,
          '${(current.visibility / 1000).toStringAsFixed(1)} ${s.unitsShortKm}',
          _card(s.visibilityHelp)),
      _DetailItem(Icons.opacity, s.dewPoint,
          controller.temperature(current.dewPoint), _card(s.dewPointHelp)),
      _DetailItem(Icons.umbrella, s.rainNow,
          '${current.precipitation.toStringAsFixed(1)} ${s.unitsShortMm}',
          _card(s.rainHelp)),
      _DetailItem(
          Icons.wb_twilight,
          s.sunrise,
          today == null
              ? '—'
              : clockLabel(today.sunrise,
                  use24Hour: controller.use24Hour,
                  locale: 'en'),
          _card(s.sunriseHelp),
          today == null
              ? null
              : '${s.sunset} ${clockLabel(today.sunset, use24Hour: controller.use24Hour, locale: 'en')}'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(s.weatherDetails, help: _card(s.detailsHelp)),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 620 ? 4 : 2;
            final width =
                (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final item in items)
                  SizedBox(
                    width: width,
                    child: GlassCard(
                      key: const Key('detail_card'),
                      help: item.help,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(item.icon,
                                  size: 16,
                                  color: WeatherPalette.of(context).icon),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: WeatherPalette.of(context).muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.info_outline,
                                size: 13,
                                color: WeatherPalette.of(context).icon,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 26,
                            width: double.infinity,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                item.value,
                                maxLines: 1,
                                style: TextStyle(
                                  color: item.accent ??
                                      WeatherPalette.of(context).foreground,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          SizedBox(
                            height: 14,
                            child: Text(
                              item.subtitle ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: WeatherPalette.of(context).muted,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DetailItem {
  _DetailItem(this.icon, this.label, this.value, this.help,
      [this.subtitle, this.accent]);
  final IconData icon;
  final String label;
  final String value;
  final CardHelp help;
  final String? subtitle;
  final Color? accent;
}

class AirQualitySection extends StatelessWidget {
  const AirQualitySection({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    final s = AppStrings.of(context);
    final air = controller.weather?.airQuality;
    final aqi = air?.europeanAqi;
    if (air == null || aqi == null) return const SizedBox.shrink();
    final color = aqiColor(aqi);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(s.airQuality, help: _card(s.airQualityHelp)),
        GlassCard(
          help: _card(s.airQualityHelp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.air, color: palette.icon, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    '$aqi',
                    style: TextStyle(
                      color: color,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.aqiDescriptor(s.aqiLabel(aqi)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.foreground,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (air.usAqi != null)
                          Text(
                            s.usAqi(air.usAqi!),
                            style:
                                TextStyle(color: palette.muted, fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 14,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final markerLeft = (aqi.clamp(0, 120) /
                                120 *
                                constraints.maxWidth -
                            7)
                        .clamp(0.0, constraints.maxWidth - 14);
                    return Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              height: 8,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  Color(0xFF4CAF50),
                                  Color(0xFF8BC34A),
                                  Color(0xFFFFC107),
                                  Color(0xFFFF9800),
                                  Color(0xFFF44336),
                                  Color(0xFF7B1FA2),
                                ]),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: markerLeft,
                          top: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: color, width: 3),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (air.pm25 != null)
                    Expanded(
                      child: _Metric(
                          label: 'PM2.5',
                          value: '${air.pm25!.toStringAsFixed(1)} µg/m³'),
                    ),
                  if (air.pm25 != null && air.pm10 != null)
                    const SizedBox(width: 12),
                  if (air.pm10 != null)
                    Expanded(
                      child: _Metric(
                          label: 'PM10',
                          value: '${air.pm10!.toStringAsFixed(1)} µg/m³'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: palette.muted, fontSize: 11)),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(color: palette.foreground, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

class SunSection extends StatelessWidget {
  const SunSection({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    final s = AppStrings.of(context);
    final bundle = controller.weather;
    final today = bundle?.today;
    if (bundle == null || today == null) return const SizedBox.shrink();

    final sunrise = today.sunrise;
    final sunset = today.sunset;
    final daylight = sunset.difference(sunrise);
    final total = math.max(1, daylight.inMinutes);
    final elapsed =
        bundle.localNow.difference(sunrise).inMinutes.clamp(0, total);
    final progress = elapsed / total;
    final daylightText =
        '${s.hourShort(daylight.inHours)} ${s.minuteShort(daylight.inMinutes.remainder(60).toInt())}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(s.sun, help: _card(s.sunHelp)),
        GlassCard(
          help: _card(s.sunHelp),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SunItem(
                      icon: Icons.wb_twilight,
                      label: s.sunrise,
                      value: clockLabel(sunrise,
                          use24Hour: controller.use24Hour,
                          locale: 'en'),
                      sub: monthDayLabel(today.date,
                          locale: 'en'),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 42,
                    color: palette.border,
                  ),
                  Expanded(
                    child: _SunItem(
                      icon: Icons.nightlight_round,
                      label: s.sunset,
                      value: clockLabel(sunset,
                          use24Hour: controller.use24Hour,
                          locale: 'en'),
                      sub: s.daylightValue(daylightText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: palette.isLight
                      ? Colors.black.withValues(alpha: 0.08)
                      : Colors.white.withValues(alpha: 0.16),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFFFFB300)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SunItem extends StatelessWidget {
  const _SunItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
  });

  final IconData icon;
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.of(context);
    return Row(
      children: [
        Icon(icon, color: palette.icon, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(color: palette.muted, fontSize: 11)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    color: palette.foreground,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                sub,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: palette.muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

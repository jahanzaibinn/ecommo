// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/line_style.dart';
import '../models/banner_model.dart';
import 'resha_image.dart';

/// Auto-rotating hero banner carousel driven by the live banners list.
class BannerCarousel extends StatefulWidget {
  const BannerCarousel({
    super.key,
    required this.banners,
    required this.lineNameOf,
    required this.slogan,
    required this.onShopLine,
  });

  final List<BannerModel> banners;

  /// Brand slogan shown on the empty banner.
  final String slogan;

  /// Returns the display name of a product line id.
  final String Function(String? lineId) lineNameOf;

  /// Called when the banner button is pressed. Null means "show all lines".
  final void Function(String? lineId) onShopLine;

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  @override
  void didUpdateWidget(covariant BannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length != widget.banners.length) {
      if (_index >= widget.banners.length) _index = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controller.hasClients) return;
        if (_controller.page?.round() != _index) {
          _controller.jumpToPage(_index);
        }
      });
      _restartTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (widget.banners.length <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients) return;
      final int next = (_index + 1) % widget.banners.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) {
      return _EmptyBanner(
        brandName: widget.lineNameOf(null),
        slogan: widget.slogan,
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool compact = width < 700;
        final double height = compact
            ? _clampDouble(width * 0.62, 230, 300)
            : _clampDouble(width * 0.34, 290, 400);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: height,
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.banners.length,
                onPageChanged: (int index) => setState(() => _index = index),
                itemBuilder: (BuildContext context, int index) {
                  final BannerModel banner = widget.banners[index];
                  final bool hasTarget = banner.targetLineId != null;
                  return _BannerSlide(
                    banner: banner,
                    compact: compact,
                    ctaLabel: hasTarget
                        ? 'Shop ${widget.lineNameOf(banner.targetLineId)}'
                        : 'Shop all products',
                    onPressed: () => widget.onShopLine(banner.targetLineId),
                  );
                },
              ),
            ),
            if (widget.banners.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List<Widget>.generate(widget.banners.length, (
                    int index,
                  ) {
                    final bool active = index == _index;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (!_controller.hasClients) return;
                        _controller.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: active ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.bamboo
                                : AppColors.bamboo.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
          ],
        );
      },
    );
  }
}

double _clampDouble(double value, double low, double high) {
  if (value < low) return low;
  if (value > high) return high;
  return value;
}

class _BannerSlide extends StatelessWidget {
  const _BannerSlide({
    required this.banner,
    required this.compact,
    required this.ctaLabel,
    required this.onPressed,
  });

  final BannerModel banner;
  final bool compact;
  final String ctaLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final LineStyle style = lineStyleForId(banner.targetLineId);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ReshaImage(
            url: banner.imageUrl,
            icon: style.icon,
            tint: style.tint,
            accent: style.accent,
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[
                  AppColors.ink.withValues(alpha: 0.78),
                  AppColors.ink.withValues(alpha: 0.45),
                  AppColors.ink.withValues(alpha: 0.06),
                ],
                stops: const <double>[0.0, 0.58, 1.0],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 16 : 30),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: compact ? double.infinity : 520,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      banner.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 20 : 30,
                        height: 1.12,
                        letterSpacing: -0.4,
                      ),
                    ),
                    if (banner.subtitle.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        banner.subtitle,
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: compact ? 12.5 : 15,
                          height: 1.35,
                        ),
                      ),
                    ],
                    SizedBox(height: compact ? 10 : 16),
                    FilledButton.icon(
                      onPressed: onPressed,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.ink,
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: compact ? 8 : 12,
                        ),
                        minimumSize: Size(0, compact ? 38 : 44),
                        textStyle: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: compact ? 12.5 : 14,
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: Text(
                        ctaLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBanner extends StatelessWidget {
  const _EmptyBanner({required this.brandName, required this.slogan});

  final String brandName;
  final String slogan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.bagasse, AppColors.bagasseLight],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '$brandName — $slogan',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'No active banner right now. Turn one on in the admin panel.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

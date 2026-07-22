import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:gap/gap.dart';
import 'package:template/core/language/locales.dart';
import 'package:template/utilities/text_style_helper.dart';

import '../../data_layer/models/weather_model.dart';

const Color _ink = Color(0xFF20344C); // text color on the frosted card

/// The result card: a frosted white panel floating on the sky, built
/// around one oversized ultra-light temperature numeral.
class WeatherCard extends StatelessWidget {
  final WeatherModel weather;

  // true -> show the "cached data" note under the details
  final bool fromCache;

  const WeatherCard({super.key, required this.weather, this.fromCache = false});

  @override
  Widget build(BuildContext context) {
    final styles = TextStyleHelper.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ---- city + country ----
          Text(
            weather.cityName,
            textAlign: TextAlign.center,
            style: styles.s22SemiBoldTextStyle.copyWith(color: _ink),
          ),
          Text(
            weather.country,
            textAlign: TextAlign.center,
            style: styles.s12RegTextStyle
                .copyWith(color: _ink.withValues(alpha: 0.55), letterSpacing: 1),
          ),
          Gap(12.h),

          // ---- the signature: huge thin temperature + floating icon ----
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weather.tempC.toStringAsFixed(1),
                style: styles
                    .getTextStyle(fontSize: 72, fontWeight: FontWeight.w200)
                    .copyWith(color: _ink, height: 1),
              ),
              // degree mark kept small and high, like on a thermometer dial
              Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: Text(
                  '°C',
                  style: styles
                      .getTextStyle(fontSize: 20, fontWeight: FontWeight.w400)
                      .copyWith(color: _ink.withValues(alpha: 0.7)),
                ),
              ),
            ],
          ),

          // ---- condition icon + description ----
          // falls back to a material icon if the CDN image fails (offline)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.network(
                weather.iconUrl,
                width: 40.w,
                height: 40.w,
                errorBuilder: (_, _, _) => Icon(Icons.cloud_outlined,
                    size: 32.w, color: const Color(0xFFFFB84D)),
              ),
              Gap(6.w),
              Flexible(
                child: Text(
                  weather.condition,
                  style: styles.s16RegTextStyle.copyWith(color: _ink),
                ),
              ),
            ],
          ),
          Gap(20.h),

          // ---- humidity / wind ----
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              color: _ink.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Detail(
                  icon: Icons.water_drop_outlined,
                  label: 'humidity'.tr,
                  value: '${weather.humidity}%',
                ),
                Container(width: 1, height: 32.h, color: _ink.withValues(alpha: 0.1)),
                _Detail(
                  icon: Icons.air,
                  label: 'wind'.tr,
                  value: '${weather.windKph} km/h',
                ),
              ],
            ),
          ),

          if (fromCache) ...[
            Gap(14.h),
            // ---- offline note: this data is from the last successful fetch ----
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.offline_bolt_outlined,
                    size: 16.sp, color: _ink.withValues(alpha: 0.45)),
                Gap(4.w),
                Flexible(
                  child: Text(
                    '${'cached_data'.tr} (${weather.lastUpdated})',
                    style: styles.s12RegTextStyle
                        .copyWith(color: _ink.withValues(alpha: 0.45)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Detail({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final styles = TextStyleHelper.of(context);
    return Column(
      children: [
        Icon(icon, size: 22.sp, color: _ink.withValues(alpha: 0.6)),
        Gap(4.h),
        Text(value, style: styles.s14SemiBoldTextStyle.copyWith(color: _ink)),
        Text(label,
            style: styles.s12RegTextStyle
                .copyWith(color: _ink.withValues(alpha: 0.55))),
      ],
    );
  }
}

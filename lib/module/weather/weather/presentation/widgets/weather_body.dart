import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:gap/gap.dart';
import 'package:template/core/language/locales.dart';
import 'package:template/utilities/text_style_helper.dart';

import '../../cubit/weather_cubit.dart';
import '../../data_layer/models/city_suggestion_model.dart';
import '../../data_layer/web_services/weather_data_handler.dart';
import 'sky_colors.dart';
import 'weather_card.dart';

// errors we produce ourselves are i18n keys, anything else (like the raw
// "No matching location found." from the API) is shown as-is
const Set<String> _localErrorKeys = {'no_internet', 'request_failed', 'empty_city'};

// wait this long after the user stops typing before hitting the API
const Duration _debounceDuration = Duration(milliseconds: 500);

/// Shared body for all screen sizes. The whole screen is a sky gradient
/// that changes with the fetched weather; the content floats on top of it.
/// [maxWidth] lets the tablet / desktop layouts keep the content narrow
/// while the sky still fills the screen.
class WeatherBody extends StatefulWidget {
  final double? maxWidth;

  const WeatherBody({super.key, this.maxWidth});

  @override
  State<WeatherBody> createState() => _WeatherBodyState();
}

class _WeatherBodyState extends State<WeatherBody> {
  final TextEditingController _cityController = TextEditingController();

  Timer? _debounce;
  List<CitySuggestionModel> _suggestions = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _cityController.dispose();
    super.dispose();
  }

  // ---- search + suggestions ------------------------------------------------

  // debounced: restarts a 500ms timer on every keystroke, only the last
  // one actually calls the API
  void _onCityChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () => _fetchSuggestions(text.trim()));
  }

  Future<void> _fetchSuggestions(String query) async {
    if (query.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    final result = await WeatherDataHandler.searchCities(query);
    if (!mounted) return;
    // ignore the result if the user cleared the field meanwhile
    if (_cityController.text.trim().isEmpty) return;
    setState(() => _suggestions = result);
  }

  void _onSuggestionTap(CitySuggestionModel city) {
    _debounce?.cancel();
    _cityController.text = city.name;
    setState(() => _suggestions = []);
    FocusScope.of(context).unfocus(); // close the keyboard
    context.read<WeatherCubit>().getWeather(city.name);
  }

  // manual search (button / keyboard action)
  void _search() {
    _debounce?.cancel();
    setState(() => _suggestions = []);
    FocusScope.of(context).unfocus();
    context.read<WeatherCubit>().getWeather(_cityController.text);
  }

  // ---- UI ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final styles = TextStyleHelper.of(context);

    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        final weather = state is WeatherLoaded ? state.weather : null;
        final sky = SkyColors.forWeather(weather);

        // the animated sky: fades between gradients on every new result
        return AnimatedContainer(
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: sky,
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(maxWidth: widget.maxWidth ?? double.infinity),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ---- title ----
                      Text(
                        'weather_app'.tr,
                        textAlign: TextAlign.center,
                        style: styles.s20SemiBoldTextStyle.copyWith(
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      Gap(24.h),

                      // ---- search pill ----
                      _SearchPill(
                        controller: _cityController,
                        onChanged: _onCityChanged,
                        onSearch: _search,
                      ),

                      // ---- suggestions dropdown ----
                      if (_suggestions.isNotEmpty)
                        _SuggestionsDropdown(
                          suggestions: _suggestions,
                          onTap: _onSuggestionTap,
                        ),
                      Gap(36.h),

                      // ---- result area ----
                      switch (state) {
                        WeatherInitial() => _Message(
                            icon: Icons.wb_sunny_outlined,
                            text: 'search_hint'.tr,
                          ),
                        WeatherLoading() => Padding(
                            padding: EdgeInsets.only(top: 32.h),
                            child: const Center(
                              child: CircularProgressIndicator(
                                  color: Colors.white),
                            ),
                          ),
                        WeatherError(:final message) => _Message(
                            icon: Icons.error_outline,
                            text: _localErrorKeys.contains(message)
                                ? message.tr
                                : message,
                          ),
                        WeatherLoaded(:final weather, :final fromCache) =>
                          WeatherCard(weather: weather, fromCache: fromCache),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// rounded translucent search field with the search action inside it
class _SearchPill extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch;

  const _SearchPill({
    required this.controller,
    required this.onChanged,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final styles = TextStyleHelper.of(context);

    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: (_) => onSearch(),
      style: styles.s14RegTextStyle.copyWith(color: Colors.white),
      cursorColor: Colors.white,
      decoration: InputDecoration(
        hintText: 'enter_city_name'.tr,
        hintStyle: styles.s14RegTextStyle.copyWith(color: Colors.white70),
        prefixIcon: const Icon(Icons.location_on_outlined, color: Colors.white70),
        // the search button lives inside the pill
        suffixIcon: IconButton(
          onPressed: onSearch,
          tooltip: 'search'.tr,
          icon: const Icon(Icons.search, color: Colors.white),
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.18),
        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28.r),
          borderSide: const BorderSide(color: Colors.white54),
        ),
      ),
    );
  }
}

class _SuggestionsDropdown extends StatelessWidget {
  final List<CitySuggestionModel> suggestions;
  final ValueChanged<CitySuggestionModel> onTap;

  const _SuggestionsDropdown({required this.suggestions, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final styles = TextStyleHelper.of(context);

    return Container(
      margin: EdgeInsets.only(top: 6.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(vertical: 4.h),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const Divider(height: 1, indent: 48),
        itemBuilder: (context, index) {
          final city = suggestions[index];
          return ListTile(
            dense: true,
            leading: Icon(Icons.location_on_outlined,
                size: 20.sp, color: const Color(0xFF3F8FD6)),
            title: Text(
              city.display,
              style: styles.s14RegTextStyle
                  .copyWith(color: const Color(0xFF20344C)),
            ),
            onTap: () => onTap(city),
          );
        },
      ),
    );
  }
}

// centered icon + text on the sky, used for the initial hint and errors
class _Message extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Message({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 32.h),
      child: Column(
        children: [
          Icon(icon, size: 44.sp, color: Colors.white70),
          Gap(10.h),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyleHelper.of(context)
                .s14RegTextStyle
                .copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

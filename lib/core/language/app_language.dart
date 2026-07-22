import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../utilities/enum.dart';
import 'cubit/language_cubit.dart';

export 'cubit/language_cubit.dart';

Languages appLanguage(BuildContext context) =>
    context.read<LanguageCubit>().state.appLang;

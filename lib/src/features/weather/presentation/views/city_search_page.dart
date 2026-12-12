import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/define/theme/gd_theme.dart';
import '../blocs/city_search/city_search_bloc.dart';
import 'city_search_view.dart';

// Opened from Settings › Weather, in the Settings theme.
final class CitySearchPage extends StatelessWidget {
  const CitySearchPage({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: GDTheme.settings,
    child: BlocProvider(create: (_) => CitySearchBloc(), child: const CitySearchView()),
  );
}

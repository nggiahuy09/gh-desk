import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/define/theme/gd_theme.dart';
import '../../domain/entities/permission_kind_enum.dart';
import '../blocs/permission_guide_bloc.dart';
import 'permission_guide_view.dart';

// Pops true once the permission is granted, false when the user leaves without it.
final class PermissionGuidePage extends StatelessWidget {
  const PermissionGuidePage({required this.permission, super.key});

  final PermissionKind permission;

  @override
  Widget build(BuildContext context) => Theme(
    data: GDTheme.settings,
    child: BlocProvider(
      create: (_) => PermissionGuideBloc(permission: permission),
      child: PermissionGuideView(permission: permission),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app/global_cubits.dart';
import 'app_strings.dart';

Future<void> confirmAndLogout(
  BuildContext context, {
  VoidCallback? onBeforeLogout,
}) async {
  final strings = AppStrings.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.isGerman ? 'Abmelden?' : 'Log out?'),
      content: Text(
        strings.isGerman
            ? 'Möchten Sie sich wirklich abmelden?'
            : 'Are you sure you want to log out of your account?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(strings.isGerman ? 'Abbrechen' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(strings.isGerman ? 'Abmelden' : 'Log Out'),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    onBeforeLogout?.call();
    context.read<AuthCubit>().logout();
  }
}
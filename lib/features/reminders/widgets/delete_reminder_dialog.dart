import 'package:flutter/material.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';

/// Laging may tanong bago burahin. true = pinindot ang "Delete".
/// Paulit-ulit na reminder → kasama ang lahat ng ulit.
Future<bool> confirmDeleteReminder(BuildContext context, String title, {bool repeats = false}) => showZoeConfirm(
      context,
      title: 'Delete this reminder?',
      message: repeats
          ? '"$title" and all its repeats will be removed. This can\'t be undone.'
          : '"$title" will be removed. This can\'t be undone.',
      confirm: 'Delete',
      danger: true,
    );
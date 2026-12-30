import 'package:flutter/material.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';

/// Laging may tanong bago burahin. true = pinindot ang "Delete".
Future<bool> confirmDeleteTask(BuildContext context, String title) => showZoeConfirm(
      context,
      title: 'Delete this task?',
      message: '"$title" will be removed. This can\'t be undone.',
      confirm: 'Delete',
      danger: true,
    );
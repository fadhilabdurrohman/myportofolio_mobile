import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_client.dart';

Future<void> openRegistration(BuildContext context) async {
  final base = Uri.parse(context.read<ApiClient>().baseUrl);
  final url = base.resolve('/register/');

  try {
    if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
  } on Exception {
    // Jika browser tidak tersedia, pengguna tetap bisa menyalin tautan.
  }

  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: SelectableText('Buka halaman Register di $url')),
  );
}

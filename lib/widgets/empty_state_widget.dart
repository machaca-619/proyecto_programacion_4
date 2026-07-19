import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String mensaje;
  final String? submensaje;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.mensaje,
    this.submensaje,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(mensaje, style: const TextStyle(color: Colors.grey, fontSize: 16)),
          if (submensaje != null) ...[
            const SizedBox(height: 4),
            Text(submensaje!, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ],
      ),
    );
  }
}

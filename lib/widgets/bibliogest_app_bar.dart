import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// AppBar con el logo y nombre de la app, para usar en todas las pantallas.
/// Al tocar "BiblioGest" se vuelve a la pantalla de inicio.
/// No muestra flecha de retroceso: el único camino de regreso es el logo.
class BiblioGestAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BiblioGestAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _irAlInicio(BuildContext context) {
    // Si ya estamos en el inicio, no hace nada.
    if (ModalRoute.of(context)?.settings.name == '/') return;

    // Vuelve al inicio y limpia el historial de pantallas.
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false, // quita la flecha automática
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      title: InkWell(
        onTap: () => _irAlInicio(context),
        borderRadius: BorderRadius.circular(8),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded, size: 30),
              SizedBox(width: 10),
              Text(
                'BiblioGest',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
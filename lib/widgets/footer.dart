import 'package:flutter/material.dart';
import 'package:gestion_couture/utils/app_colors.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.darkBackground,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Center(
        child: Text(
          '© ASIELLE WASSA – Tous droits réservés',
          style: TextStyle(color: AppColors.lightBeige, fontSize: 12),
        ),
      ),
    );
  }
}

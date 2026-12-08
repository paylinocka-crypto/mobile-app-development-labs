import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/logic/network/network_cubit.dart';

class NetworkWarningBanner extends StatelessWidget {
  const NetworkWarningBanner({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<NetworkCubit, bool?>(
    builder: (context, isConnected) {
      if (isConnected != false) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: Colors.red.shade700,
        child: const Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Немає мережевого підключення. '
                'Доступний обмежений режим.',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

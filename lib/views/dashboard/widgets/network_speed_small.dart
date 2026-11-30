import 'package:flutter/material.dart';

import 'network_speed.dart';

/// Compact saved layouts retain live rates even when no chart fits.
class NetworkSpeedSmall extends StatelessWidget {
  const NetworkSpeedSmall({super.key});

  @override
  Widget build(BuildContext context) => const NetworkSpeed(compact: true);
}

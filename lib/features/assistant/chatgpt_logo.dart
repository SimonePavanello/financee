import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo di ChatGPT (marchio di OpenAI), monocromatico: prende il colore
/// delle icone attorno, come un'[Icon].
class ChatGptLogo extends StatelessWidget {
  const ChatGptLogo({super.key, this.size, this.color});

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final s = size ?? iconTheme.size ?? 24;
    final c =
        color ?? iconTheme.color ?? Theme.of(context).colorScheme.onSurface;
    return SizedBox.square(
      dimension: s,
      child: Padding(
        // Il logo riempie tutto il riquadro: un margine lo allinea al peso
        // visivo delle icone Material.
        padding: EdgeInsets.all(s / 12),
        child: SvgPicture.asset(
          'assets/branding/chatgpt_logo.svg',
          colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
          semanticsLabel: 'ChatGPT',
        ),
      ),
    );
  }
}

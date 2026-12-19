import 'package:flutter/material.dart';

import 'package:staily_app/ui/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StailyWarmPalette palette = StailyWarmPalette.of(context);
    final Color bg = palette.bg;
    final Color card = palette.card;
    final Color border = palette.border;
    final Color text = palette.text;
    final Color subText = palette.subText;
    final Color brown = palette.accent;
    final Color onBrown = palette.onAccent;

    final List<String> steps = [
      'Add your clothes with a photo and a few tags',
      'Pick an occasion. We check weather, colors and style',
      'Save the outfits you love and plan your week',
    ];

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Material(
                        color: card,
                        shape: CircleBorder(side: BorderSide(color: border)),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pop(context),
                          child: SizedBox(
                            width: 46,
                            height: 46,
                            child: Icon(Icons.arrow_back, color: text),
                          ),
                        ),
                      ),
                    ),
                    Text('About',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: text)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  color: brown,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(Icons.checkroom_outlined,
                    size: 52, color: onBrown),
              ),
              const SizedBox(height: 20),
              Text('Staily',
                  style: TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w800, color: text)),
              const SizedBox(height: 6),
              Text('Version 1.0',
                  style: TextStyle(fontSize: 14, color: subText)),
              const SizedBox(height: 28),
              Text(
                'Staily turns the clothes you already own into outfits that match by color, style, season and the weather.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.5, color: text),
              ),
              const SizedBox(height: 28),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('How it works',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: text)),
              ),
              const SizedBox(height: 16),
              for (int i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: brown, shape: BoxShape.circle),
                        child: Text('${i + 1}',
                            style: TextStyle(
                                color: onBrown,
                                fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(steps[i],
                              style: TextStyle(
                                  fontSize: 15, height: 1.4, color: text)),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Material(
                color: card,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {},
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('Contact us',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: text)),
                        ),
                        Icon(Icons.chevron_right, color: text),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
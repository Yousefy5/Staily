import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  static const Color _brown = Color(0xFFB5643C);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg = isDark ? const Color(0xFF1E1B18) : const Color(0xFFEDE8DC);
    final Color card = isDark ? const Color(0xFF2A2622) : const Color(0xFFF6F3EC);
    final Color border = isDark ? const Color(0xFF3A342E) : const Color(0xFFDDD6C6);
    final Color text = isDark ? const Color(0xFFF2EEE6) : const Color(0xFF1B1A17);
    final Color subText = isDark ? const Color(0xFFA39D90) : const Color(0xFF6B665C);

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
                  color: _brown,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(Icons.checkroom_outlined,
                    size: 52, color: Colors.white),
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
                        decoration: const BoxDecoration(
                            color: _brown, shape: BoxShape.circle),
                        child: Text('${i + 1}',
                            style: const TextStyle(
                                color: Colors.white,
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
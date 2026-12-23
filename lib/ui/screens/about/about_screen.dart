import 'package:flutter/material.dart';

import 'package:staily_app/ui/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _version = '1.0.0';
  static const _repoUrl = 'github.com/Yousefy5/Staily';

  static const _steps = [
    'Add your clothes with a photo and a few tags',
    'Pick an occasion. We check weather, colors and style',
    'Save the outfits you love and plan your week',
  ];

  static const _team = [
    'Yousef', 'Sandy', 'Yosr', 'Shahd', 'Lamar',
    'Losanda', 'Manar', 'Yassa', 'Heba', 'Oraby',
  ];

  void _showContact(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Contact us'),
        content: const SelectableText(_repoUrl),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = StailyWarmPalette.of(context);
    final heading = TextStyle(
        fontSize: 17, fontWeight: FontWeight.w700, color: c.text);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        elevation: 0,
        centerTitle: true,
        title: const Text('About'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(Icons.checkroom_outlined,
                    size: 52, color: c.onAccent),
              ),
            ),
            const SizedBox(height: 20),
            Text('Staily',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: c.text)),
            const SizedBox(height: 6),
            Text('Version $_version',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: c.subText)),
            const SizedBox(height: 28),
            Text(
              'Staily turns the clothes you already own into outfits that match by color, style, season and the weather.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.5, color: c.text),
            ),
            const SizedBox(height: 28),
            Text('How it works', style: heading),
            const SizedBox(height: 16),
            for (var i = 0; i < _steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: c.accent,
                      child: Text('${i + 1}',
                          style: TextStyle(color: c.onAccent)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(_steps[i],
                          style: TextStyle(
                              fontSize: 15, height: 1.4, color: c.text)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Text('Our team (Group 9)', style: heading),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in _team)
                  Chip(
                    label: Text(name, style: TextStyle(color: c.text)),
                    backgroundColor: c.card,
                    side: BorderSide(color: c.border),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              color: c.card,
              child: ListTile(
                title: Text('Contact us', style: TextStyle(color: c.text)),
                trailing: Icon(Icons.chevron_right, color: c.text),
                onTap: () => _showContact(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
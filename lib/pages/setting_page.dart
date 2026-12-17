import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/appsettings_provider.dart';

class SettingPage extends StatefulWidget {
  final void Function(Locale)? onLocaleChanged;
  const SettingPage({super.key, this.onLocaleChanged});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool isEnglish = true;
  String? _appVersion;
  bool _initialized = false;
  bool devModeEnabled = false;
  int _versionTapCount = 0;

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final locale = Localizations.localeOf(context);
      setState(() {
        isEnglish = locale.languageCode.toLowerCase().startsWith('en');
        _initialized = true;
      });
    }
  }

  Future<void> _loadAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final appSettings = Provider.of<AppsettingsProvider>(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(10),
          ),
          child: AppBar(
            title: Text(
              loc.settings,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.orange,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: ListTile(
                          title: Text(loc.language),
                          subtitle: Text(isEnglish ? loc.english : loc.german),
                        ),
                      ),
                      Switch(
                        value: isEnglish,
                        onChanged: (val) {
                          setState(() {
                            isEnglish = val;
                          });
                          if (widget.onLocaleChanged != null) {
                            widget.onLocaleChanged!(
                              Locale(isEnglish ? 'en' : 'de'),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          title: Text(loc.theme),
                          subtitle: Text(loc.lightdark),
                        ),
                      ),
                      Switch(
                        value: appSettings.isDarkMode,
                        onChanged: (val) {
                          setState(() {
                            appSettings.setDarkMode(val);
                          });
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          title: Text(loc.calendar),
                          subtitle: Text(loc.showCalendarTab),
                        ),
                      ),
                      Switch(
                        value: appSettings.showCalendar,
                        onChanged: (val) {
                          appSettings.setShowCalendar(val);
                        },
                      ),
                    ],
                  ),
                  if (appSettings.showDevSwitch)
                    Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            title: Text(loc.developerMode),
                            subtitle: Text(loc.enableDevPage),
                          ),
                        ),
                        Switch(
                          value: appSettings.devMode,
                          onChanged: (val) {
                            setState(() {
                              appSettings.setDevMode(val);
                            });
                          },
                        ),
                      ],
                    ),
                  Divider(height: 32),
                  Text('About', style: Theme.of(context).textTheme.titleLarge),
                  SizedBox(height: 8),
                  ListTile(
                    title: Text(loc.developer),
                    subtitle: Text('Nikolas Palm'),
                  ),
                  ListTile(
                    title: Text('Support'),
                    subtitle: GestureDetector(
                      onTap: () async {
                        final Uri emailLaunchUri = Uri(
                          scheme: 'mailto',
                          path: 'deckelmouck@gmail.com',
                        );
                        await launchUrl(emailLaunchUri);
                      },
                      child: Text(
                        'deckelmouck@gmail.com',
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: Text('Homepage'),
                    subtitle: GestureDetector(
                      onTap: () async {
                        final Uri url = Uri.parse('https://www.deckelmouck.de');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      child: Text(
                        'deckelmouck.de',
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: Text(loc.privacyPolicy),
                    subtitle: GestureDetector(
                      onTap: () async {
                        final Uri url = Uri.parse(
                          'https://www.deckelmouck.de/Hoowlib/Privacy',
                        );
                        if (await canLaunchUrl(url)) {
                          await launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      child: Text(
                        loc.viewPrivacyPolicy,
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _versionTapCount++;
                        if (_versionTapCount >= 10) {
                          appSettings.setShowDevSwitch(true);
                        }
                      });
                    },
                    child: ListTile(
                      title: Text('Version'),
                      subtitle: Text(_appVersion ?? 'Loading...'),
                    ),
                  ),
                  ListTile(
                    title: Text(loc.licenses),
                    subtitle: Text(loc.viewLicenses),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const LicensePage(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    title: Text('Copyright'),
                    subtitle: Text('© 2025-2026 Nikolas Palm'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

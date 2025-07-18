import 'package:flutter/material.dart';
import '../../core/services/localization_service.dart';
import '../../core/l10n/app_localizations.dart';

/// Widget for changing the app language
class LanguageSelectorWidget extends StatelessWidget {
  final bool showTitle;
  final bool isDialog;
  
  const LanguageSelectorWidget({
    super.key,
    this.showTitle = true,
    this.isDialog = false,
  });
  
  @override
  Widget build(BuildContext context) {
    final localizationService = LocalizationService.instance;
    
    return LocalizationBuilder(
      builder: (context, currentLocale) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showTitle) ...[
              Text(
                'Idioma / Language',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            ...localizationService.availableLanguages.entries.map(
              (entry) => _LanguageOption(
                languageCode: entry.key,
                displayName: entry.value,
                isSelected: currentLocale.languageCode == entry.key,
                onTap: () async {
                  await localizationService.changeLanguage(entry.key);
                  if (isDialog && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
            
            const Divider(),
            
            _LanguageOption(
              languageCode: 'system',
              displayName: 'Sistema / System',
              isSelected: false,
              onTap: () async {
                await localizationService.useSystemLanguage();
                if (isDialog && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              isSystemOption: true,
            ),
          ],
        );
      },
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String languageCode;
  final String displayName;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSystemOption;
  
  const _LanguageOption({
    required this.languageCode,
    required this.displayName,
    required this.isSelected,
    required this.onTap,
    this.isSystemOption = false,
  });
  
  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: isSystemOption 
        ? const Icon(Icons.smartphone)
        : _getLanguageFlag(languageCode),
      title: Text(displayName),
      trailing: isSelected 
        ? Icon(
            Icons.check_circle,
            color: Theme.of(context).primaryColor,
          )
        : null,
      onTap: onTap,
      selected: isSelected,
    );
  }
  
  Widget _getLanguageFlag(String languageCode) {
    switch (languageCode) {
      case 'en':
        return const Text('🇺🇸', style: TextStyle(fontSize: 24));
      case 'es':
        return const Text('🇪🇸', style: TextStyle(fontSize: 24));
      default:
        return const Icon(Icons.language);
    }
  }
}

/// Language selector dropdown button
class LanguageDropdownButton extends StatelessWidget {
  const LanguageDropdownButton({super.key});
  
  @override
  Widget build(BuildContext context) {
    final localizationService = LocalizationService.instance;
    
    return LocalizationBuilder(
      builder: (context, currentLocale) {
        return DropdownButton<String>(
          value: currentLocale.languageCode,
          icon: const Icon(Icons.language),
          elevation: 16,
          style: Theme.of(context).textTheme.bodyMedium,
          underline: Container(
            height: 2,
            color: Theme.of(context).primaryColor,
          ),
          onChanged: (String? newValue) async {
            if (newValue != null) {
              await localizationService.changeLanguage(newValue);
            }
          },
          items: localizationService.availableLanguages.entries
              .map<DropdownMenuItem<String>>((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _getLanguageFlag(entry.key),
                  const SizedBox(width: 8),
                  Text(entry.value),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
  
  Widget _getLanguageFlag(String languageCode) {
    switch (languageCode) {
      case 'en':
        return const Text('🇺🇸', style: TextStyle(fontSize: 20));
      case 'es':
        return const Text('🇪🇸', style: TextStyle(fontSize: 20));
      default:
        return const Icon(Icons.language, size: 20);
    }
  }
}

/// Language selector dialog
class LanguageSelectorDialog extends StatelessWidget {
  const LanguageSelectorDialog({super.key});
  
  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return const LanguageSelectorDialog();
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.language),
          SizedBox(width: 8),
          Text('Idioma / Language'),
        ],
      ),
      content: const SingleChildScrollView(
        child: LanguageSelectorWidget(
          showTitle: false,
          isDialog: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
      ],
    );
  }
}

/// Bottom sheet language selector
class LanguageSelectorBottomSheet extends StatelessWidget {
  const LanguageSelectorBottomSheet({super.key});
  
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return const LanguageSelectorBottomSheet();
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          const LanguageSelectorWidget(isDialog: true),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

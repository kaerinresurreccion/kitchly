import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final String selectedTheme;
  final String displayName;
  final bool notificationsEnabled;
  final int reminderDays;

  final int inventoryCount;
  final int wasteCount;
  final int shoppingCount;

  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<String> onThemeChanged;
  final ValueChanged<String> onDisplayNameChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<int> onReminderDaysChanged;
  final VoidCallback onClearData;

  const SettingsScreen({
    super.key,
    required this.onThemeModeChanged,
    required this.onThemeChanged,
    required this.onDisplayNameChanged,
    required this.onNotificationsChanged,
    required this.onReminderDaysChanged,
    required this.onClearData,
    this.themeMode = ThemeMode.light,
    this.selectedTheme = 'garden',
    this.displayName = 'Karin',
    this.notificationsEnabled = true,
    this.reminderDays = 3,
    this.inventoryCount = 0,
    this.wasteCount = 0,
    this.shoppingCount = 0,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;
  late ThemeMode _themeMode;
  late String _selectedTheme;
  late bool _notificationsEnabled;
  late int _reminderDays;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.displayName);

    _themeMode = widget.themeMode;
    _selectedTheme = widget.selectedTheme;
    _notificationsEnabled = widget.notificationsEnabled;
    _reminderDays = widget.reminderDays;
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.displayName != widget.displayName) {
      _nameController.text = widget.displayName;
    }

    _themeMode = widget.themeMode;
    _selectedTheme = widget.selectedTheme;
    _notificationsEnabled = widget.notificationsEnabled;
    _reminderDays = widget.reminderDays;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Color get _background => Theme.of(context).scaffoldBackgroundColor;
  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _primary => Theme.of(context).colorScheme.primary;
  Color get _text => Theme.of(context).colorScheme.onSurface;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _border => Theme.of(context).dividerColor;

  final Map<String, Map<String, Color>> _themePreviews = {
    'garden': {
      'primary': const Color(0xFF2F5D50),
      'accent': const Color(0xFFD9875B),
      'background': const Color(0xFFF7F4EE),
    },
    'espresso': {
      'primary': const Color(0xFF5A3B2A),
      'accent': const Color(0xFFD9962A),
      'background': const Color(0xFFFAF6F0),
    },
    'charcoal': {
      'primary': const Color(0xFF1F4E79),
      'accent': const Color(0xFFE0735A),
      'background': const Color(0xFFF2F6FA),
    },
  };

  String _themeName(String value) {
    switch (value) {
      case 'espresso':
        return 'Espresso and Saffron';
      case 'charcoal':
        return 'Ocean and Coral';
      default:
        return 'Kitchly Herb';
    }
  }

  void _saveName() {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a display name.')),
      );
      return;
    }

    widget.onDisplayNameChanged(name);

    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Display name updated.')));
  }

  Future<void> _confirmClearData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface,
          title: const Text('Clear All App Data?'),
          content: const Text(
            'This will permanently delete your inventory items, '
            'waste records, and shopping list items. '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Clear Data'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      widget.onClearData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            _buildHeader(),
            const SizedBox(height: 28),

            _buildSectionTitle('Appearance'),
            const SizedBox(height: 12),
            _buildAppearanceCard(),

            const SizedBox(height: 28),
            _buildSectionTitle('Personalization'),
            const SizedBox(height: 12),
            _buildPersonalizationCard(),

            const SizedBox(height: 28),
            _buildSectionTitle('Food Reminders'),
            const SizedBox(height: 12),
            _buildReminderCard(),

            const SizedBox(height: 28),
            _buildSectionTitle('Data Management'),
            const SizedBox(height: 12),
            _buildDataCard(),

            const SizedBox(height: 28),
            _buildSectionTitle('About'),
            const SizedBox(height: 12),
            _buildAboutCard(),

            const SizedBox(height: 24),
            Center(
              child: Text(
                'Kitchly • Your kitchen, thoughtfully organized.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.settings_outlined, color: _primary, size: 27),
            const SizedBox(width: 10),
            Text(
              'Settings',
              style: TextStyle(
                color: _text,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Personalize your Kitchly experience.',
          style: TextStyle(color: _muted, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w700),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border.withValues(alpha: 0.5)),
      ),
      child: child,
    );
  }

  Widget _buildAppearanceCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _themeMode == ThemeMode.dark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                color: _primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dark Mode',
                      style: TextStyle(
                        color: _text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Switch between light and dark appearance.',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _themeMode == ThemeMode.dark,
                activeColor: _primary,
                onChanged: (value) {
                  setState(() {
                    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
                  });
                  widget.onThemeModeChanged(_themeMode);
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: _border),
          const SizedBox(height: 12),
          Text(
            'Color Theme',
            style: TextStyle(color: _text, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ..._themePreviews.entries.map((entry) {
            final selected = _selectedTheme == entry.key;
            final colors = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    _selectedTheme = entry.key;
                  });
                  widget.onThemeChanged(entry.key);
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? _primary : _border,
                      width: selected ? 1.7 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Row(
                        children: [
                          _colorCircle(colors['primary']!),
                          _colorCircle(colors['accent']!),
                          _colorCircle(colors['background']!),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _themeName(entry.key),
                          style: TextStyle(
                            color: _text,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Icon(
                        selected ? Icons.check_circle : Icons.circle_outlined,
                        color: selected ? _primary : _muted,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _colorCircle(Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 5),
      width: 23,
      height: 23,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: _border),
      ),
    );
  }

  Widget _buildPersonalizationCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Display Name',
            style: TextStyle(color: _text, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            'This name will appear in your Home greeting.',
            style: TextStyle(color: _muted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Enter your name',
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _border),
              ),
            ),
            onSubmitted: (_) => _saveName(),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: _saveName,
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              child: const Text('Save Name'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard() {
    return _buildCard(
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.notifications_none, color: _primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expiration Reminders',
                      style: TextStyle(
                        color: _text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Get a phone notification before your food expires '
                      'and on the day it expires. Reminders also appear '
                      'in the bell on the Home screen.',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _notificationsEnabled,
                activeColor: _primary,
                onChanged: (value) {
                  setState(() => _notificationsEnabled = value);
                  widget.onNotificationsChanged(value);
                },
              ),
            ],
          ),
          if (_notificationsEnabled) ...[
            const SizedBox(height: 14),
            Divider(color: _border),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Remind me before expiration',
                  style: TextStyle(color: _text, fontSize: 12),
                ),
                DropdownButton<int>(
                  value: _reminderDays,
                  dropdownColor: _surface,
                  items: [1, 2, 3, 5, 7].map((days) {
                    return DropdownMenuItem(
                      value: days,
                      child: Text('$days ${days == 1 ? 'day' : 'days'}'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _reminderDays = value);
                    widget.onReminderDaysChanged(value);
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDataCard() {
    return _buildCard(
      child: Column(
        children: [
          _buildCountRow(
            Icons.inventory_2_outlined,
            'Inventory Items',
            widget.inventoryCount,
          ),
          const SizedBox(height: 14),
          _buildCountRow(
            Icons.delete_outline,
            'Waste Records',
            widget.wasteCount,
          ),
          const SizedBox(height: 14),
          _buildCountRow(
            Icons.shopping_basket_outlined,
            'Shopping List Items',
            widget.shoppingCount,
          ),
          const SizedBox(height: 18),
          Divider(color: _border),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _confirmClearData,
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Clear All App Data'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                side: BorderSide(color: Colors.red.shade300),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountRow(IconData icon, String label, int count) {
    return Row(
      children: [
        Icon(icon, color: _primary, size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TextStyle(color: _text, fontSize: 13)),
        ),
        Text(
          '$count',
          style: TextStyle(color: _text, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _buildAboutCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.restaurant_menu, color: _primary, size: 25),
              const SizedBox(width: 10),
              Text(
                'Kitchly',
                style: TextStyle(
                  color: _text,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _aboutLabel('Created By'),
          const SizedBox(height: 5),
          Text(
            'Karin Resurreccion',
            style: TextStyle(color: _text, fontWeight: FontWeight.w600),
          ),
          Text(
            'Bachelor of Science in Computer Engineering',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          _aboutLabel('Built With'),
          const SizedBox(height: 5),
          Text(
            'Flutter  •  Dart  •  SQLite  •  Visual Studio Code',
            style: TextStyle(color: _text, fontSize: 12),
          ),
          const SizedBox(height: 16),
          _aboutLabel('Project Details'),
          const SizedBox(height: 5),
          Text(
            'Kitchly is a household grocery inventory and food '
            'management application designed to help users organize '
            'groceries, monitor food quantities and expiration dates, '
            'prioritize items that should be consumed first, discover '
            'recipes using available ingredients, and manage shopping '
            'lists while reducing unnecessary food waste.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _aboutLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: _primary,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ),
    );
  }
}

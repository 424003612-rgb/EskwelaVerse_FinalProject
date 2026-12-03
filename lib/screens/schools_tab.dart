// File overview: Screens/Schools Tab. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../data/schools_data.dart';
import '../models/school.dart';
import '../theme/app_theme.dart';
import '../widgets/school_widgets.dart';

const String _allCategories = 'All Categories';
const String _allLocations = 'All Locations';
const String _allTypes = 'All Types';

/// Schools tab: title, search field, 3 filters and a 2-column grid.
///
/// [searchText] comes from the Home search. Every time [searchVersion]
/// changes, the text is copied into the search field and the filters are
/// reset (so the same search typed twice still works).
class SchoolsTab extends StatefulWidget {
  const SchoolsTab({
    super.key,
    this.searchText = '',
    this.searchVersion = 0,
    required this.onOpenSchool,
  });

  final String searchText;
  final int searchVersion;

  /// Called when a school card is tapped (opens School Details).
  final ValueChanged<School> onOpenSchool;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<SchoolsTab> createState() => _SchoolsTabState();
}

// _SchoolsTabState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _SchoolsTabState extends State<SchoolsTab> {
  late final TextEditingController _search;
  String _category = _allCategories;
  String _location = _allLocations;
  String _type = _allTypes;

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.searchText);
  }

  @override
  // Responds to changed parent inputs so this screen can synchronize its local state.
  void didUpdateWidget(SchoolsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchVersion != oldWidget.searchVersion) {
      _search.text = widget.searchText;
      _category = _allCategories;
      _location = _allLocations;
      _type = _allTypes;
    }
  }

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Schools that match the search text and all three filters.
  List<School> get _results {
    final String query = _search.text.trim().toLowerCase();

    return sampleSchools.where((School school) {
      if (_category != _allCategories && school.category != _category) {
        return false;
      }
      if (_location != _allLocations && school.city != _location) {
        return false;
      }
      if (_type != _allTypes && school.sector != _type) {
        return false;
      }
      if (query.isNotEmpty) {
        final String text = '${school.name} ${school.city} ${school.initials}'
            .toLowerCase();
        if (!text.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  // Clears the list after a confirmation dialog and updates the screen.
  void _clearAll() {
    setState(() {
      _search.clear();
      _category = _allCategories;
      _location = _allLocations;
      _type = _allTypes;
    });
  }

  // Calls the screen’s supplied handler to open details for the selected school.
  void _openDetails(School school) => widget.onOpenSchool(school);

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final List<School> results = _results;
    final int count = results.length;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All Schools',
                    style: TextStyle(
                      color: p.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Explore schools',
                    style: TextStyle(color: p.muted, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    style: TextStyle(color: p.text, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search schools...',
                      prefixIcon: Icon(Icons.search, color: p.muted),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              icon: Icon(Icons.close, color: p.muted),
                              onPressed: () => setState(_search.clear),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _FilterDropdown(
                    icon: Icons.school_outlined,
                    value: _category,
                    options: [_allCategories, ...schoolCategories],
                    onChanged: (value) => setState(() => _category = value),
                  ),
                  const SizedBox(height: 10),
                  _FilterDropdown(
                    icon: Icons.location_on_outlined,
                    value: _location,
                    options: [_allLocations, ...schoolCities],
                    onChanged: (value) => setState(() => _location = value),
                  ),
                  const SizedBox(height: 10),
                  _FilterDropdown(
                    icon: Icons.apartment_outlined,
                    value: _type,
                    options: const [_allTypes, 'Public', 'Private'],
                    onChanged: (value) => setState(() => _type = value),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    count == 1 ? '1 school found' : '$count schools found',
                    style: TextStyle(color: p.muted, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          if (count == 0)
            SliverToBoxAdapter(child: _EmptyResults(onClear: _clearAll))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: 250,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final School school = results[index];
                  return SchoolCard(
                    school: school,
                    onView: () => _openDetails(school),
                  );
                }, childCount: count),
              ),
            ),
        ],
      ),
    );
  }
}

/// Icon on the left + a rounded dropdown field.
class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.icon,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final IconData icon;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Row(
      children: [
        Icon(icon, size: 22, color: p.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                dropdownColor: p.surface,
                borderRadius: BorderRadius.circular(14),
                icon: Icon(Icons.keyboard_arrow_down, color: p.muted),
                style: TextStyle(color: p.text, fontSize: 15),
                items: [
                  for (final String option in options)
                    DropdownMenuItem<String>(
                      value: option,
                      child: Text(option),
                    ),
                ],
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    onChanged(newValue);
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shown when no school matches the search + filters.
class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.onClear});

  final VoidCallback onClear;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 32),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 56, color: p.muted),
          const SizedBox(height: 12),
          Text(
            'No schools found',
            style: TextStyle(
              color: p.text,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try a different search or change the filters.',
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted, fontSize: 14),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onClear,
            style: OutlinedButton.styleFrom(
              foregroundColor: p.primary,
              side: BorderSide(color: p.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Clear search & filters'),
          ),
        ],
      ),
    );
  }
}

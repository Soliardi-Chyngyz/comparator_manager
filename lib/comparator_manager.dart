import 'package:diacritic/diacritic.dart';

mixin ComparatorManager {
  List<T>? sortByCharacters<T>({
    required List<T> locList,
    String? input,
    String Function(T item)? nameSelector,
  }) {
    if (input == null || input.isEmpty) return locList;

    final list = List<T>.of(locList);
    final prefix = input.toUpperCase();

    if (_isNumericOrDots(input)) {
      return _sortByNumbers(list, prefix, nameSelector);
    } else {
      return _sortByLetters(list, prefix, nameSelector);
    }
  }

  List<T> _sortByLetters<T>(
    List<T> locList,
    String prefix,
    String Function(T item)? nameSelector,
  ) {
    locList.sort((a, b) {
      final aName = removeDiacritics(_nameOf(a, nameSelector)).toUpperCase();
      final bName = removeDiacritics(_nameOf(b, nameSelector)).toUpperCase();

      final aStarts = aName.startsWith(prefix);
      final bStarts = bName.startsWith(prefix);

      final aContains = !aStarts && aName.contains(prefix);
      final bContains = !bStarts && bName.contains(prefix);

      if (aStarts && !bStarts) return -1;
      if (!aStarts && bStarts) return 1;

      if (aContains && !bContains) return -1;
      if (!aContains && bContains) return 1;

      return aName.compareTo(bName);
    });

    return locList;
  }

  List<T> _sortByNumbers<T>(
    List<T> locList,
    String prefix,
    String Function(T item)? nameSelector,
  ) {
    locList.sort((a, b) {
      final aName = _nameOf(a, nameSelector).toUpperCase();
      final bName = _nameOf(b, nameSelector).toUpperCase();

      final aStarts = aName.startsWith(prefix);
      final bStarts = bName.startsWith(prefix);

      final aContains = !aStarts && aName.contains(prefix);
      final bContains = !bStarts && bName.contains(prefix);

      if (aStarts && !bStarts) return -1;
      if (!aStarts && bStarts) return 1;

      if (aContains && !bContains) return -1;
      if (!aContains && bContains) return 1;

      return _compareAlphaNumeric(
        _nameOf(a, nameSelector),
        _nameOf(b, nameSelector),
      );
    });

    return locList;
  }

  String _nameOf<T>(T item, String Function(T item)? nameSelector) {
    if (nameSelector != null) return nameSelector(item);

    final Object? value;
    try {
      // ignore: avoid_dynamic
      final dynamic dynamicItem = item;
      value = dynamicItem.name;
    } catch (_) {
      throw ArgumentError.value(
        item,
        'item',
        'Item must expose a String name or provide nameSelector.',
      );
    }

    if (value is String) return value;

    throw ArgumentError.value(
      item,
      'item',
      'Item must expose a String name or provide nameSelector.',
    );
  }

  int _compareAlphaNumeric(String a, String b) {
    final aComponents = _splitAlphaNumeric(a);
    final bComponents = _splitAlphaNumeric(b);

    for (var i = 0; i < aComponents.length && i < bComponents.length; i++) {
      final aPart = aComponents[i];
      final bPart = bComponents[i];

      if (_isNumeric(aPart) && _isNumeric(bPart)) {
        final comparison = int.parse(aPart).compareTo(int.parse(bPart));
        if (comparison != 0) return comparison;
      } else if (!_isNumeric(aPart) && !_isNumeric(bPart)) {
        final comparison = aPart.compareTo(bPart);
        if (comparison != 0) return comparison;
      } else {
        return _isNumeric(aPart) ? -1 : 1;
      }
    }

    return aComponents.length.compareTo(bComponents.length);
  }

  List<String> _splitAlphaNumeric(String input) {
    return RegExp(
      r'(\d+|[^\d]+)',
    ).allMatches(input).map((match) => match.group(0)!.trim()).toList();
  }

  bool _isNumericOrDots(String input) {
    return RegExp(r'^[\d.]+').hasMatch(input);
  }

  bool _isNumeric(String input) {
    return RegExp(r'^\d+$').hasMatch(input);
  }
}

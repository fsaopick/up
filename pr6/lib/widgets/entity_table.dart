import 'package:flutter/material.dart';

class TableColumnSpec<T> {
  final String label;
  final String? sortField;
  final bool numeric;
  final Widget Function(T) build;
  const TableColumnSpec({
    required this.label,
    required this.build,
    this.sortField,
    this.numeric = false,
  });
}

class EntityTable<T> extends StatelessWidget {
  final List<TableColumnSpec<T>> columns;
  final List<T> items;
  final int Function(T) idOf;
  final Set<int> selected;
  final ValueChanged<int>? onToggle;
  final String? sortField;
  final bool ascending;
  final void Function(String)? onSort;
  final Widget Function(T)? actions;
  const EntityTable({
    super.key,
    required this.columns,
    required this.items,
    required this.idOf,
    this.selected = const {},
    this.onToggle,
    this.sortField,
    this.ascending = true,
    this.onSort,
    this.actions,
  });
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      headingRowColor: WidgetStatePropertyAll(
        Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      columns: [
        if (onToggle != null) const DataColumn(label: SizedBox(width: 32)),
        ...columns.map(
          (c) => DataColumn(
            numeric: c.numeric,
            label: InkWell(
              onTap: c.sortField == null
                  ? null
                  : () => onSort?.call(c.sortField!),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    c.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (sortField == c.sortField)
                    Icon(
                      ascending ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 15,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (actions != null) const DataColumn(label: Text('Действия')),
      ],
      rows: items
          .map(
            (item) => DataRow(
              cells: [
                if (onToggle != null)
                  DataCell(
                    Checkbox(
                      value: selected.contains(idOf(item)),
                      onChanged: (_) => onToggle!(idOf(item)),
                    ),
                  ),
                ...columns.map((c) => DataCell(c.build(item))),
                if (actions != null) DataCell(actions!(item)),
              ],
            ),
          )
          .toList(),
    ),
  );
}

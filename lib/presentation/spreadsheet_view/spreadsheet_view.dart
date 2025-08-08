import 'package:flutter/material.dart';

import '../../models/sheet.dart';
import '../../models/sheet_column.dart';
import '../../models/sheet_row.dart';
import '../../services/sheet_service.dart';
import '../../services/auth_service.dart';
import '../../routes/app_routes.dart';
import './widgets/bottom_toolbar_widget.dart';
import './widgets/column_header_widget.dart';
import './widgets/floating_action_menu_widget.dart';
import './widgets/formula_bar_widget.dart';
import './widgets/row_actions_widget.dart';
import './widgets/spreadsheet_cell_widget.dart';
import './widgets/spreadsheet_header_widget.dart';

class SpreadsheetView extends StatefulWidget {
  final String? sheetId;

  const SpreadsheetView({Key? key, this.sheetId}) : super(key: key);

  @override
  State<SpreadsheetView> createState() => _SpreadsheetViewState();
}

class _SpreadsheetViewState extends State<SpreadsheetView> {
  Sheet? _currentSheet;
  List<SheetColumn> _columns = [];
  List<SheetRow> _rows = [];
  bool _isLoading = true;
  String? _error;
  bool _hideMarkedColumns = false;
  String? _selectedCellId;
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _verticalController = ScrollController();

  @override
  void initState() {
    super.initState();
    _checkAuthenticationAndLoad();
  }

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthenticationAndLoad() async {
    // Check authentication before proceeding
    if (!AuthService.instance.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      });
      return;
    }

    if (widget.sheetId != null) {
      _loadSheet();
    } else {
      _createNewSheet();
    }
  }

  Future<void> _loadSheet() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Load sheet details
      final sheet = await SheetService.instance.getSheet(widget.sheetId!);
      final columns =
          await SheetService.instance.getSheetColumns(widget.sheetId!);
      final rows = await SheetService.instance.getSheetRows(widget.sheetId!);

      setState(() {
        _currentSheet = sheet;
        _columns = columns;
        _rows = rows;
        _isLoading = false;
      });

      // Subscribe to real-time changes
      _subscribeToChanges();
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _createNewSheet() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Create new sheet
      final sheet = await SheetService.instance.createSheet(
          name: 'Untitled Sheet',
          description: 'New Hello Kitty Bookkeeper sheet');

      // Create default columns
      await _createDefaultColumns(sheet.id);

      // Reload the sheet
      final columns = await SheetService.instance.getSheetColumns(sheet.id);
      final rows = await SheetService.instance.getSheetRows(sheet.id);

      setState(() {
        _currentSheet = sheet;
        _columns = columns;
        _rows = rows;
        _isLoading = false;
      });

      _subscribeToChanges();
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _createDefaultColumns(String sheetId) async {
    final defaultColumns = [
      {'name': 'Date', 'type': 'text', 'position': 1},
      {'name': 'Description', 'type': 'text', 'position': 2},
      {
        'name': 'Amount',
        'type': 'currency',
        'position': 3,
        'settings': {'currency': 'USD', 'symbol': '\$'}
      },
      {
        'name': 'Category',
        'type': 'dropdown',
        'position': 4,
        'settings': {
          'options': ['Income', 'Expense', 'Transfer']
        }
      },
      {
        'name': 'Status',
        'type': 'status',
        'position': 5,
        'settings': {
          'options': ['Pending', 'Paid', 'Cancelled']
        }
      },
    ];

    for (final col in defaultColumns) {
      await SheetService.instance.createColumn(
          sheetId: sheetId,
          name: col['name'] as String,
          columnType: col['type'] as String,
          position: col['position'] as int,
          settings: col['settings'] as Map<String, dynamic>? ?? {});
    }
  }

  void _subscribeToChanges() {
    if (_currentSheet == null) return;

    SheetService.instance.subscribeToSheetChanges(_currentSheet!.id,
        onRowInsert: (payload) {
      // Fixed PostgresChangePayload access
      final payloadData = payload as Map<String, dynamic>;
      final newRow = SheetRow.fromJson(payloadData['new']);
      setState(() {
        _rows.add(newRow);
        _rows.sort((a, b) => a.position.compareTo(b.position));
      });
    }, onRowUpdate: (payload) {
      // Fixed PostgresChangePayload access
      final payloadData = payload as Map<String, dynamic>;
      final updatedRow = SheetRow.fromJson(payloadData['new']);
      setState(() {
        final index = _rows.indexWhere((row) => row.id == updatedRow.id);
        if (index != -1) {
          _rows[index] = updatedRow;
        }
      });
    }, onRowDelete: (payload) {
      // Fixed PostgresChangePayload access
      final payloadData = payload as Map<String, dynamic>;
      final deletedRowId = payloadData['old']['id'];
      setState(() {
        _rows.removeWhere((row) => row.id == deletedRowId);
      });
    }, onColumnUpdate: (payload) {
      // Fixed PostgresChangePayload access
      final payloadData = payload as Map<String, dynamic>;
      final updatedColumn = SheetColumn.fromJson(payloadData['new']);
      setState(() {
        final index = _columns.indexWhere((col) => col.id == updatedColumn.id);
        if (index != -1) {
          _columns[index] = updatedColumn;
        }
      });
    });
  }

  List<SheetColumn> get _visibleColumns {
    if (_hideMarkedColumns) {
      return _columns.where((col) => col.isVisible).toList();
    }
    return _columns;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: _isLoading
            ? _buildLoadingView()
            : _error != null
                ? _buildErrorView()
                : _buildSpreadsheetView(),
        floatingActionButton: _currentSheet != null
            ? FloatingActionMenuWidget(
                onAddRow: _addNewRow,
                onAddColumn: _showAddColumnDialog,
                onFormulaHelper: () {})
            : null);
  }

  Widget _buildLoadingView() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      // Hello Kitty loading animation placeholder
      Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(50)),
          child: Icon(Icons.pets, size: 50)),
      SizedBox(height: 16),
      Text('Loading your spreadsheet...'),
    ]));
  }

  Widget _buildErrorView() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 64),
      SizedBox(height: 16),
      Text('Something went wrong'),
      SizedBox(height: 8),
      Text(_error ?? 'Unknown error occurred', textAlign: TextAlign.center),
      SizedBox(height: 24),
      ElevatedButton(
          onPressed: () {
            if (widget.sheetId != null) {
              _loadSheet();
            } else {
              _createNewSheet();
            }
          },
          style: ElevatedButton.styleFrom(foregroundColor: Colors.white),
          child: Text('Try Again')),
    ]));
  }

  Widget _buildSpreadsheetView() {
    return Column(children: [
      // Header with sheet name and controls
      SpreadsheetHeaderWidget(
          sheetName: _currentSheet?.name ?? 'Untitled Sheet',
          onBackPressed: () => Navigator.pop(context),
          onMenuPressed: () {}),

      // Formula bar
      FormulaBarWidget(
          onApply: () => _updateSelectedCell(_getSelectedCellValue()),
          onCancel: () {},
          onFormulaChanged: (value) {}),

      // Spreadsheet grid
      Expanded(child: _buildSpreadsheetGrid()),

      // Bottom toolbar
      BottomToolbarWidget(
          onAddColumn: _showAddColumnDialog,
          onAddRow: _addNewRow,
          onShare: () {},
          onToggleView: () {}),
    ]);
  }

  Widget _buildSpreadsheetGrid() {
    return Container(
        decoration: BoxDecoration(
            border: Border.all(), borderRadius: BorderRadius.circular(8)),
        child: Column(children: [
          // Column headers
          _buildColumnHeaders(),

          // Data rows
          Expanded(child: _buildDataRows()),
        ]));
  }

  Widget _buildColumnHeaders() {
    return Container(
        height: 50,
        decoration: BoxDecoration(border: Border(bottom: BorderSide())),
        child: Row(children: [
          // Row number header
          Container(
              width: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(border: Border(right: BorderSide())),
              child: Icon(Icons.pets, size: 20)),

          // Column headers
          Expanded(
              child: Scrollbar(
                  controller: _horizontalController,
                  scrollbarOrientation: ScrollbarOrientation.bottom,
                  child: SingleChildScrollView(
                      controller: _horizontalController,
                      scrollDirection: Axis.horizontal,
                      child: Row(
                          children: _visibleColumns.map((column) {
                        return ColumnHeaderWidget(
                            columns: _visibleColumns
                                .map((col) => {
                                      'id': col.id,
                                      'name': col.name,
                                      'columnType': col.columnType,
                                      'isVisible': col.isVisible,
                                      'position': col.position,
                                    })
                                .toList(),
                            scrollController: _horizontalController);
                      }).toList())))),
        ]));
  }

  Widget _buildDataRows() {
    return Scrollbar(
        controller: _verticalController,
        child: SingleChildScrollView(
            controller: _verticalController,
            child: Column(
                children: _rows.asMap().entries.map((entry) {
              final index = entry.key;
              final row = entry.value;

              return Container(
                  height: 50,
                  decoration: BoxDecoration(
                      color: index % 2 == 0
                          ? Colors.transparent
                          : Colors.pink.withAlpha(13),
                      border: Border(bottom: BorderSide())),
                  child: Row(children: [
                    // Row number and actions
                    Container(
                        width: 60,
                        child: RowActionsWidget(
                            rowIndex: index,
                            onAddNote: () {},
                            onClose: () {},
                            onSetDeadline: () {},
                            onDuplicate: () => _duplicateRow(row.id),
                            onDelete: () => _deleteRow(row.id))),

                    // Data cells
                    Expanded(
                        child: SingleChildScrollView(
                            controller: _horizontalController,
                            scrollDirection: Axis.horizontal,
                            child: Row(
                                children: _visibleColumns.map((column) {
                              final cellValue = row.data[column.id] ?? '';
                              final cellId = '${row.id}_${column.id}';

                              return SpreadsheetCellWidget(
                                  value: cellValue,
                                  columnType: column.columnType,
                                  isEditing: false,
                                  isSelected: _selectedCellId == cellId,
                                  onTap: () {
                                    setState(() {
                                      _selectedCellId = cellId;
                                    });
                                  },
                                  onChanged: (newValue) => _updateCellValue(
                                      row.id, column.id, newValue));
                            }).toList()))),
                  ]));
            }).toList())));
  }

  String _getSelectedCellValue() {
    if (_selectedCellId == null) return '';

    final parts = _selectedCellId!.split('_');
    if (parts.length != 2) return '';

    final rowId = parts[0];
    final columnId = parts[1];

    final row =
        _rows.firstWhere((r) => r.id == rowId, orElse: () => _rows.first);
    return row.data[columnId]?.toString() ?? '';
  }

  Future<void> _updateSelectedCell(String value) async {
    if (_selectedCellId == null) return;

    final parts = _selectedCellId!.split('_');
    if (parts.length != 2) return;

    final rowId = parts[0];
    final columnId = parts[1];

    await _updateCellValue(rowId, columnId, value);
  }

  Future<void> _updateCellValue(
      String rowId, String columnId, String value) async {
    try {
      final rowIndex = _rows.indexWhere((r) => r.id == rowId);
      if (rowIndex == -1) return;

      final updatedData = Map<String, dynamic>.from(_rows[rowIndex].data);
      updatedData[columnId] = value;

      await SheetService.instance.updateRow(rowId, data: updatedData);

      setState(() {
        _rows[rowIndex] = _rows[rowIndex].copyWith(data: updatedData);
      });
    } catch (error) {
      // Handle error
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update cell: $error')));
    }
  }

  Future<void> _addNewRow() async {
    if (_currentSheet == null) return;

    try {
      final nextPosition = _rows.isNotEmpty
          ? _rows.map((r) => r.position).reduce((a, b) => a > b ? a : b) + 1
          : 1;

      final newRow = await SheetService.instance.createRow(
          sheetId: _currentSheet!.id, position: nextPosition, data: {});

      setState(() {
        _rows.add(newRow);
        _rows.sort((a, b) => a.position.compareTo(b.position));
      });
    } catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to add row: $error')));
    }
  }

  Future<void> _duplicateRow(String rowId) async {
    try {
      final duplicatedRow = await SheetService.instance.duplicateRow(rowId);
      setState(() {
        _rows.add(duplicatedRow);
        _rows.sort((a, b) => a.position.compareTo(b.position));
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to duplicate row: $error')));
    }
  }

  Future<void> _deleteRow(String rowId) async {
    try {
      await SheetService.instance.deleteRow(rowId);
      setState(() {
        _rows.removeWhere((row) => row.id == rowId);
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete row: $error')));
    }
  }

  Future<void> _toggleRowExpansion(String rowId) async {
    try {
      final rowIndex = _rows.indexWhere((r) => r.id == rowId);
      if (rowIndex == -1) return;

      final currentRow = _rows[rowIndex];
      final updatedRow = await SheetService.instance
          .updateRow(rowId, isExpanded: !currentRow.isExpanded);

      setState(() {
        _rows[rowIndex] = updatedRow;
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to toggle row expansion: $error')));
    }
  }

  void _showAddColumnDialog() {
    // Navigator.pushNamed(context, AppRoutes.columnConfiguration);
  }

  Future<void> _editColumn(SheetColumn column) async {
    // Navigator.pushNamed(context, AppRoutes.columnConfiguration, arguments: column);
  }

  Future<void> _deleteColumn(String columnId) async {
    try {
      await SheetService.instance.deleteColumn(columnId);
      setState(() {
        _columns.removeWhere((col) => col.id == columnId);
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete column: $error')));
    }
  }

  Future<void> _toggleColumnVisibility(String columnId) async {
    try {
      final columnIndex = _columns.indexWhere((c) => c.id == columnId);
      if (columnIndex == -1) return;

      final currentColumn = _columns[columnIndex];
      final updatedColumn = await SheetService.instance
          .updateColumn(columnId, isVisible: !currentColumn.isVisible);

      setState(() {
        _columns[columnIndex] = updatedColumn;
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to toggle column visibility: $error')));
    }
  }

  Future<void> _updateSheetName(String newName) async {
    if (_currentSheet == null) return;

    try {
      final updatedSheet = await SheetService.instance
          .updateSheet(_currentSheet!.id, name: newName);

      setState(() {
        _currentSheet = updatedSheet;
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update sheet name: $error')));
    }
  }

  Future<void> _saveSheet() async {
    // Auto-save is handled by real-time updates
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Sheet saved automatically! 💕')));
  }

  Future<void> _exportSheet() async {
    // Navigator.pushNamed(context, AppRoutes.exportOptions, arguments: _currentSheet);
  }
}
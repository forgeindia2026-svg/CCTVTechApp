import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../bloc/expenses_bloc.dart';
import '../bloc/expenses_event.dart';
import '../bloc/expenses_state.dart';

class ClaimExpenseScreen extends StatefulWidget {
  const ClaimExpenseScreen({super.key});

  @override
  State<ClaimExpenseScreen> createState() => _ClaimExpenseScreenState();
}

class _ClaimExpenseScreenState extends State<ClaimExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _refIdController = TextEditingController();
  final TextEditingController _customCategoryController = TextEditingController();
  final ApiClient _apiClient = sl<ApiClient>();
  final SecureStorageService _secureStorage = sl<SecureStorageService>();

  // Fund Account / Source Options
  // 1. Branch 1 Soolagiri (Petty Cash)
  // 2. Branch 2 Palacode (Petty Cash)
  // 3. Current Account (UPI / NetBank)
  String _selectedFundSource = 'Branch 1 Soolagiri Petty Cash';

  // Current Account Payment Methods
  final List<String> _bankPaymentModes = [
    'UPI - PhonePe',
    'UPI - GPay',
    'UPI - Paytm',
    'Net Banking',
    'Cash',
    'Petty Cash',
  ];
  String _selectedPaymentMode = 'Petty Cash';

  // Expense Beneficiary
  // 'TECHNICIAN' | 'OFFICE'
  String _expenseType = 'TECHNICIAN';
  String _technicianName = 'Technician';

  // Categories
  final List<String> _techCategories = [
    'Petrol / Fuel',
    'Food / Refreshment',
    'Materials / Hardware',
    'Site Tools',
    'Courier Charge',
    'RECHARGE',
    'Travel & Toll',
    'Miscellaneous',
  ];

  final List<String> _officeCategories = [
    'Pooja / Flowers',
    'Office Refreshment / Tea',
    'Office Cleaning & Supplies',
    'Office Maintenance & Repairs',
    'Stationery & Printing',
    'Miscellaneous Office',
  ];

  final List<String> _purchaseCategories = [
    'CCTV Cameras',
    'DVR / NVR',
    'Cables & Connectors',
    'Hard Disk / Storage',
    'Power Supply / SMPS',
    'Tools & Hardware',
    'Other Purchase',
  ];

  late String _selectedCategory;
  late DateTime _selectedDate;
  Uint8List? _receiptBytes;
  bool _isUploadingPhoto = false;
  bool _isSubmitting = false;
  bool _isAddingCustomCategory = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = _techCategories.first;
    _selectedDate = DateTime.now();
    _loadTechnicianName();
  }

  Future<void> _loadTechnicianName() async {
    final name = await _secureStorage.read(key: AppConstants.userNameKey) ??
        await _secureStorage.read(key: 'user_name') ??
        '';
    if (mounted && name.isNotEmpty) {
      setState(() {
        _technicianName = name;
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    _refIdController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  void _onFundSourceChanged(String source) {
    setState(() {
      _selectedFundSource = source;
      if (source.contains('Current Account')) {
        _selectedPaymentMode = 'UPI - PhonePe';
      } else {
        _selectedPaymentMode = 'Petty Cash';
      }
    });
  }

  void _onExpenseTypeChanged(String type) {
    setState(() {
      _expenseType = type;
      if (type == 'OFFICE') {
        _selectedCategory = _officeCategories.first;
      } else {
        _selectedCategory = _techCategories.first;
      }
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 75,
      );
      if (photo != null) {
        final bytes = await photo.readAsBytes();
        setState(() {
          _receiptBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick photo: $e')),
        );
      }
    }
  }

  Future<String?> _uploadReceiptPhoto(Uint8List bytes) async {
    try {
      final fileName = 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: MediaType('image', 'jpeg'),
        ),
      });

      final response = await _apiClient.post('/upload/file', data: formData);
      if (response.data != null && response.data['success'] == true) {
        return response.data['fileUrl'] ?? response.data['url'];
      }
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    } catch (e) {
      debugPrint('Receipt upload error, fallback: $e');
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    }
  }

  Future<void> _submitClaim() async {
    if (!_formKey.currentState!.validate()) return;

    final double? amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid expense amount')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    String? receiptUrl;
    if (_receiptBytes != null) {
      setState(() => _isUploadingPhoto = true);
      receiptUrl = await _uploadReceiptPhoto(_receiptBytes!);
      setState(() => _isUploadingPhoto = false);
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final timeStr = DateFormat('hh:mm a').format(DateTime.now());

    if (mounted) {
      context.read<ExpensesBloc>().add(
            SubmitExpenseClaimEvent(
              amount: amount,
              category: _selectedCategory,
              date: dateStr,
              time: timeStr,
              notes: _notesController.text.trim(),
              receiptPhoto: receiptUrl ?? '',
              paymentMode: _selectedPaymentMode,
              fundSource: _selectedFundSource,
              referenceId: _refIdController.text.trim(),
              expenseType: _expenseType,
              employeeName: _expenseType == 'OFFICE' ? _technicianName : '',
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCurrentAccount = _selectedFundSource.contains('Current Account');
    final activeCategories = _expenseType == 'PURCHASE'
        ? _purchaseCategories
        : (_expenseType == 'OFFICE' ? _officeCategories : _techCategories);

    return BlocListener<ExpensesBloc, ExpensesState>(
      listener: (context, state) {
        if (state is ExpenseClaimSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF10B981),
              content: Text('Expense claim recorded successfully!'),
            ),
          );
          Navigator.of(context).pop();
        } else if (state is ExpensesError) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.redAccent),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Record Daily Field Expense',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Record technician site claims or office daily expenses',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11),
              ),
            ],
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              // 0. ENTRY MODE TOGGLE: EXPENSE vs PURCHASE
              Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            if (_expenseType == 'PURCHASE') {
                              _expenseType = 'TECHNICIAN';
                              _selectedCategory = _techCategories.first;
                            }
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: _expenseType != 'PURCHASE' ? const Color(0xFF2563EB) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              'Expense',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _expenseType = 'PURCHASE';
                            _selectedCategory = _purchaseCategories.first;
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: _expenseType == 'PURCHASE' ? const Color(0xFF059669) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              'Purchase',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 1. FUND ACCOUNT / SOURCE SELECTION CARDS
              _buildSectionLabel('Fund Account / Source *'),
              Row(
                children: [
                  // Branch 1 Soolagiri
                  Expanded(
                    child: _buildFundSourceCard(
                      title: 'Branch 1',
                      subtitle: 'Soolagiri Petty Cash',
                      value: 'Branch 1 Soolagiri Petty Cash',
                      isSelected: _selectedFundSource == 'Branch 1 Soolagiri Petty Cash',
                      accentColor: const Color(0xFF38BDF8),
                      activeBgColor: const Color(0xFF0284C7).withValues(alpha: 0.18),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Branch 2 Palacode
                  Expanded(
                    child: _buildFundSourceCard(
                      title: 'Branch 2',
                      subtitle: 'Palacode Petty Cash',
                      value: 'Branch 2 Palacode Petty Cash',
                      isSelected: _selectedFundSource == 'Branch 2 Palacode Petty Cash',
                      accentColor: const Color(0xFFA855F7),
                      activeBgColor: const Color(0xFF9333EA).withValues(alpha: 0.18),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Current Account
                  Expanded(
                    child: _buildFundSourceCard(
                      title: 'Current Acc...',
                      subtitle: 'UPI / NetBank',
                      value: 'Current Account',
                      isSelected: isCurrentAccount,
                      accentColor: const Color(0xFF10B981),
                      activeBgColor: const Color(0xFF059669).withValues(alpha: 0.18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. CONDITIONAL PAYMENT METHOD & REFERENCE ID (Only when Current Account is selected)
              if (isCurrentAccount) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Payment Method',
                                  style: TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E293B),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.white12),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedPaymentMode,
                                      isExpanded: true,
                                      dropdownColor: const Color(0xFF1E293B),
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 18),
                                      items: _bankPaymentModes.map((m) {
                                        return DropdownMenuItem<String>(
                                          value: m,
                                          child: Text(m, style: const TextStyle(color: Colors.white, fontSize: 12)),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setState(() => _selectedPaymentMode = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Txn / UTR / Ref (Opt)',
                                  style: TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _refIdController,
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace'),
                                  decoration: InputDecoration(
                                    hintText: 'e.g. UPI Ref / UTR',
                                    hintStyle: const TextStyle(color: Colors.white30, fontSize: 11),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                    filled: true,
                                    fillColor: const Color(0xFF1E293B),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white12)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white12)),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF34D399))),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // 3. EXPENSE BENEFICIARY TOGGLE
              if (_expenseType != 'PURCHASE') ...[
              _buildSectionLabel('Expense Beneficiary *'),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _onExpenseTypeChanged('TECHNICIAN'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _expenseType == 'TECHNICIAN' ? const Color(0xFF2563EB) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_outline_rounded, size: 16, color: _expenseType == 'TECHNICIAN' ? Colors.white : Colors.white60),
                              const SizedBox(width: 6),
                              Text(
                                'Technician Claim',
                                style: TextStyle(
                                  color: _expenseType == 'TECHNICIAN' ? Colors.white : Colors.white60,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => _onExpenseTypeChanged('OFFICE'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _expenseType == 'OFFICE' ? const Color(0xFF2563EB) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.home_work_outlined, size: 16, color: _expenseType == 'OFFICE' ? Colors.white : Colors.white60),
                              const SizedBox(width: 6),
                              Text(
                                'Office Purpose',
                                style: TextStyle(
                                  color: _expenseType == 'OFFICE' ? Colors.white : Colors.white60,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ],

              // 4. BENEFICIARY / TECHNICIAN NAME
              _buildSectionLabel(_expenseType == 'PURCHASE' ? 'Vendor / Supplier / Staff Name *' : (_expenseType == 'TECHNICIAN' ? 'Technician Name *' : 'Employee / Disbursed To *')),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _expenseType == 'TECHNICIAN' ? Icons.badge_outlined : Icons.business_center_outlined,
                      color: const Color(0xFF38BDF8),
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _technicianName,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 5. DATE & CATEGORY ROW
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date Picker
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionLabel('Date *'),
                        InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime(2026, 1, 1),
                              lastDate: DateTime.now(),
                              builder: (context, child) => Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: Color(0xFF38BDF8),
                                    surface: Color(0xFF1E293B),
                                  ),
                                ),
                                child: child!,
                              ),
                            );
                            if (picked != null) {
                              setState(() => _selectedDate = picked);
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  DateFormat('dd/MM/yyyy').format(_selectedDate),
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                const Icon(Icons.calendar_today_rounded, color: Colors.white54, size: 15),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Category Dropdown
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildSectionLabel('Category *'),
                            GestureDetector(
                              onTap: () => setState(() => _isAddingCustomCategory = !_isAddingCustomCategory),
                              child: const Padding(
                                padding: EdgeInsets.only(bottom: 6),
                                child: Text(
                                  '+ Add',
                                  style: TextStyle(color: Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: activeCategories.contains(_selectedCategory) ? _selectedCategory : activeCategories.first,
                              isExpanded: true,
                              dropdownColor: const Color(0xFF1E293B),
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 18),
                              items: activeCategories.map((cat) {
                                return DropdownMenuItem<String>(
                                  value: cat,
                                  child: Text(cat, style: const TextStyle(color: Colors.white, fontSize: 12), overflow: TextOverflow.ellipsis),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedCategory = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Custom Category Add Input
              if (_isAddingCustomCategory) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _customCategoryController,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                        decoration: InputDecoration(
                          hintText: 'Enter new category name',
                          hintStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          filled: true,
                          fillColor: const Color(0xFF1E293B),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final val = _customCategoryController.text.trim();
                        if (val.isNotEmpty) {
                          setState(() {
                            if (_expenseType == 'OFFICE') {
                              if (!_officeCategories.contains(val)) _officeCategories.add(val);
                            } else {
                              if (!_techCategories.contains(val)) _techCategories.add(val);
                            }
                            _selectedCategory = val;
                            _customCategoryController.clear();
                            _isAddingCustomCategory = false;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF38BDF8),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),

              // 6. AMOUNT INPUT CARD
              _buildSectionLabel('Amount (₹) *'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Text('₹', style: TextStyle(color: Color(0xFF38BDF8), fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: 'e.g. 500',
                          hintStyle: TextStyle(color: Colors.white24, fontSize: 20),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Please enter amount';
                          if (double.tryParse(val.trim()) == null) return 'Invalid number';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 7. PURPOSE / DETAILS
              _buildSectionLabel('Purpose / Details'),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'e.g. Petrol for site visit in Denkanikottai / Emergency PVC conduits',
                  hintStyle: const TextStyle(color: Colors.white30, fontSize: 11),
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white12)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF38BDF8))),
                ),
              ),
              const SizedBox(height: 16),

              // 8. BILL / RECEIPT PHOTO UPLOAD (Optional)
              _buildSectionLabel('Attach Bill / Receipt Photo (Optional)'),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _receiptBytes != null ? const Color(0xFF10B981) : Colors.white12,
                  ),
                ),
                child: _receiptBytes != null
                    ? Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(
                              _receiptBytes!,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              TextButton.icon(
                                onPressed: () => _pickImage(ImageSource.camera),
                                icon: const Icon(Icons.camera_alt_rounded, size: 15),
                                label: const Text('Retake', style: TextStyle(fontSize: 12)),
                                style: TextButton.styleFrom(foregroundColor: const Color(0xFF38BDF8)),
                              ),
                              TextButton.icon(
                                onPressed: () => setState(() => _receiptBytes = null),
                                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                                label: const Text('Remove', style: TextStyle(fontSize: 12)),
                                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_rounded, size: 16),
                              label: const Text('Camera', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF38BDF8),
                                side: const BorderSide(color: Color(0xFF38BDF8)),
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_rounded, size: 16),
                              label: const Text('Gallery', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white70,
                                side: const BorderSide(color: Colors.white24),
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 24),

              // 9. SUBMIT BUTTON
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitClaim,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.white12,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                child: _isSubmitting
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _isUploadingPhoto ? 'Uploading Photo...' : 'Submitting Claim...',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Submit Claim', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ],
                      ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildFundSourceCard({
    required String title,
    required String subtitle,
    required String value,
    required bool isSelected,
    required Color accentColor,
    required Color activeBgColor,
  }) {
    return InkWell(
      onTap: () => _onFundSourceChanged(value),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeBgColor : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? accentColor : Colors.white12,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: isSelected ? accentColor : Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

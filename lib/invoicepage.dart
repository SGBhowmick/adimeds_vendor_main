import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path_lib;

class OrderApiService {
  static Future<Map<String, dynamic>> updateOrderInvoice({
    required int orderId,
    required double invoiceTotal,
    required List<File> imageFiles,
  }) async {
    const String apiUrl = 'https://adhimeds.in/api/v2/order/invoiceupdate';
    final uri = Uri.parse(apiUrl);

    var request = http.MultipartRequest('POST', uri);

    request.fields['order_id'] = orderId.toString();
    request.fields['invoice_total'] = invoiceTotal.toStringAsFixed(2);

    for (var file in imageFiles) {
      if (!await file.exists()) {
        debugPrint("File does not exist, skipping: ${file.path}");
        continue;
      }

      // Note: We are sending PDFs as 'image[]' based on your previous code.
      // Ensure your backend supports PDF MIME types in this array.
      request.files.add(
        await http.MultipartFile.fromPath(
          'image[]',
          file.path,
          filename: path_lib.basename(file.path),
        ),
      );
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
          'Server Error ${response.statusCode}: ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Connection failed: $e');
    }
  }
}

// =============================================================================
// 2. MAIN WIDGET
// =============================================================================

class InvoiceUploadWidget extends StatefulWidget {
  final String code;
  final double total;
  final int orderId;

  const InvoiceUploadWidget({
    Key? key,
    required this.orderId,
    required this.total,
    required this.code,
  }) : super(key: key);

  @override
  State<InvoiceUploadWidget> createState() => _InvoiceUploadWidgetState();
}

class _InvoiceUploadWidgetState extends State<InvoiceUploadWidget> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;

  // State variables
  final List<File> _files = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.total.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String getCodeType(String code) {
    if (RegExp(r'^[a-zA-Z]+[0-9]+$').hasMatch(code))
      return 'Prescription Order';
    if (RegExp(r'^[0-9]+-[0-9]+$').hasMatch(code)) return 'Normal Order';
    return 'Unknown Order';
  }

  // --- File Picking Logic ---

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        allowMultiple: true,
      );

      if (result != null) {
        setState(() {
          _files.addAll(
            result.paths
                .where((path) => path != null)
                .map((path) => File(path!)),
          );
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick files: $e');
    }
  }

  Future<void> _takePhoto() async {
    // Set loading only if we want to block UI, otherwise just open scanner
    // Blocking UI here might be distracting, but safe practice.

    try {
      // Cunning Document Scanner returns a List<String> of paths
      List<String>? pictures = await CunningDocumentScanner.getPictures(
        isGalleryImportAllowed: false, // Force camera usage
      );

      if (!mounted) return;

      if (pictures != null && pictures.isNotEmpty) {
        setState(() {
          _files.addAll(pictures.map((path) => File(path)));
        });
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar("Scanner Error: $e");
    }
  }

  void _showAttachmentPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.document_scanner),
                title: const Text('Scan Document (Camera)'),
                onTap: () {
                  Navigator.of(context).pop();
                  _takePhoto();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery / PDF'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickFiles();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _removeFile(int index) {
    setState(() {
      _files.removeAt(index);
    });
  }

  // --- Submission Logic ---

  double _getInvoiceTotal() {
    return double.tryParse(_amountController.text) ?? 0.0;
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.redAccent, content: Text(message)),
    );
  }

  Future<void> _submitInvoice() async {
    if (!_formKey.currentState!.validate()) return;

    if (_files.isEmpty) {
      _showErrorSnackBar('Please select at least one file.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await OrderApiService.updateOrderInvoice(
        orderId: widget.orderId,
        invoiceTotal: _getInvoiceTotal(),
        imageFiles: _files,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Success: ${response['message'] ?? 'Invoice updated successfully!'}',
          ),
        ),
      );
      Navigator.of(context).pop(true); // Return success to previous screen
    } catch (e) {
      _showErrorSnackBar('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- UI Build ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Upload Invoice'),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _OrderDetailsCard(orderType: getCodeType(widget.code)),
                const SizedBox(height: 24),

                Text(
                  'Enter Invoice Total',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Total Amount',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Color(0xFFF5F5F5),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Please enter an amount';
                    final numValue = double.tryParse(value);
                    if (numValue == null) return 'Please enter a valid number';
                    if (numValue <= 0)
                      return 'Amount must be greater than zero';
                    return null;
                  },
                ),

                const SizedBox(height: 24),
                Text(
                  'Invoice Files',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),

                OutlinedButton.icon(
                  onPressed: () => _showAttachmentPicker(context),
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Add Invoice Files (Scan/Upload)'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),

                const SizedBox(height: 16),
                _FileListView(files: _files, onRemove: _removeFile),

                const SizedBox(height: 32),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Icon(Icons.cloud_upload_outlined),
                    label: Text(_isLoading ? 'Uploading...' : 'Upload Invoice'),
                    onPressed: _isLoading ? null : _submitInvoice,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 3. HELPER WIDGETS
// =============================================================================

class _OrderDetailsCard extends StatelessWidget {
  const _OrderDetailsCard({required this.orderType});

  final String orderType;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: const Color(0xFFC9FBE3), // Light Green
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order Summary', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order Type', style: textTheme.bodyMedium),
                Text(
                  orderType,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FileListView extends StatelessWidget {
  const _FileListView({required this.files, required this.onRemove});

  final List<File> files;
  final void Function(int) onRemove;

  IconData _getIconForFile(String path) {
    if (path.toLowerCase().endsWith('.pdf')) {
      return Icons.picture_as_pdf_rounded;
    }
    return Icons.image_rounded;
  }

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) {
      return const Center(
        child: Text('No files selected.', style: TextStyle(color: Colors.grey)),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: files.length,
      itemBuilder: (context, index) {
        final file = files[index];
        return Card(
          color: const Color(0xFFFFE0A6),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(_getIconForFile(file.path), color: Colors.black87),
            title: Text(
              path_lib.basename(file.path),
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => onRemove(index),
            ),
          ),
        );
      },
    );
  }
}

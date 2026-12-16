import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/main_shell_controller.dart';
import '../../controllers/ml_scan_controller.dart';
import '../../models/category_item.dart';
import '../../models/ml_scan_record.dart';
import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../services/mock_product_service.dart';
import '../../widgets/product_image.dart';

/// Smart Listing GetX MVC view (`Jual Barang`) with Google ML Kit object scan.
class SellPage extends StatefulWidget {
  const SellPage({super.key});

  @override
  State<SellPage> createState() => _SellPageState();
}

class _SellPageState extends State<SellPage> {
  static const List<String> _sampleAssets = <String>[
    'assets/images/headphones.jpg',
    'assets/images/camera.jpg',
    'assets/images/folding_bike.jpg',
    'assets/images/office_chair.jpg',
    'assets/images/denim_jacket.jpg',
    'assets/images/keyboard.jpg',
  ];

  static const List<String> _conditions = <String>[
    'Like New',
    'Very Good',
    'Good',
    'Fair',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _brandModelController = TextEditingController();
  final _descriptionController = TextEditingController();

  HomeController get _homeController => Get.find<HomeController>();
  MlScanController get _mlController => Get.find<MlScanController>();
  AuthController get _authController => Get.find<AuthController>();
  MainShellController get _shellController => Get.find<MainShellController>();

  String _selectedAsset = _sampleAssets.first;
  Uint8List? _pickedImageBytes;
  String? _pickedImagePath;
  bool _isAnalyzing = false;
  bool _suggestionApplied = false;
  String _selectedCategoryId = 'elektronik';
  String _selectedCondition = 'Like New';
  String _selectedCity = AppConstants.defaultCity;
  MlSuggestion? _suggestion;
  PriceSuggestionData? _serverPriceStats;
  List<String> _tags = <String>[];

  @override
  void initState() {
    super.initState();
    _selectedCity = _homeController.selectedCity.value;
    _suggestion = _mlController.analyzePhotoAsset(_selectedAsset);
    unawaited(_refreshServerPriceStats(_selectedCategoryId));
  }

  Future<void> _refreshServerPriceStats(
    String categoryId, {
    String brand = '',
  }) async {
    final stats = await _mlController.fetchPriceSuggestion(
      categoryId: categoryId,
      brand: brand,
      condition: _selectedCondition,
    );
    if (!mounted) {
      return;
    }
    setState(() => _serverPriceStats = stats);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _brandModelController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _priceController.clear();
    _brandModelController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedAsset = _sampleAssets.first;
      _pickedImageBytes = null;
      _pickedImagePath = null;
      _suggestionApplied = false;
      _selectedCategoryId = 'elektronik';
      _selectedCondition = 'Like New';
      _selectedCity = _homeController.selectedCity.value;
      _tags = <String>[];
      _suggestion = _mlController.analyzePhotoAsset(_selectedAsset);
    });
    unawaited(_refreshServerPriceStats(_selectedCategoryId));
  }

  void _runMlAnalysisForAsset(String asset) {
    final suggestion = _mlController.analyzePhotoAsset(asset);
    setState(() {
      _selectedAsset = asset;
      _pickedImageBytes = null;
      _pickedImagePath = null;
      _suggestionApplied = false;
      _suggestion = suggestion;
    });
    unawaited(
      _refreshServerPriceStats(
        suggestion.categoryId,
        brand: suggestion.brand,
      ),
    );
  }

  Future<void> _pickAndAnalyzePhoto({required bool fromCamera}) async {
    final image = await _mlController.pickDeviceImage(fromCamera: fromCamera);
    if (image == null || !mounted) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _pickedImageBytes = image.bytes;
      _pickedImagePath = image.path;
      _suggestionApplied = false;
    });

    final suggestion = await _mlController.analyzeDeviceImage(image);
    if (!mounted) {
      return;
    }
    setState(() {
      _isAnalyzing = false;
      _suggestion = suggestion;
      _serverPriceStats = _mlController.latestPriceSuggestion.value;
    });
    _applyMlSuggestion(isAutoScan: true);
  }

  void _applyMlSuggestion({bool isAutoScan = false}) {
    final suggestion = _suggestion;
    if (suggestion == null) {
      return;
    }

    final minPrice = _serverPriceStats?.p25Price ?? suggestion.suggestedPriceMin;
    final maxPrice = _serverPriceStats?.p75Price ?? suggestion.suggestedPriceMax;
    final midPrice = _serverPriceStats?.medianPrice ?? ((minPrice + maxPrice) ~/ 2);
    final autoTitle = suggestion.suggestedTitle.trim().isNotEmpty
        ? suggestion.suggestedTitle.trim()
        : (suggestion.brand.toLowerCase() != 'generic'
                ? '${suggestion.brand} ${suggestion.model}'
                : suggestion.detectedObjectName)
            .trim();

    setState(() {
      _selectedCategoryId = suggestion.categoryId;
      _brandModelController.text = suggestion.brand.toLowerCase() == 'generic'
          ? suggestion.model
          : '${suggestion.brand} ${suggestion.model}'.trim();
      _tags = suggestion.tags;
      _suggestionApplied = true;
      if (isAutoScan || _titleController.text.trim().isEmpty) {
        _titleController.text = autoTitle;
      }
      if (isAutoScan || _priceController.text.trim().isEmpty) {
        _priceController.text = midPrice.toString();
      }
      if ((isAutoScan || _descriptionController.text.trim().isEmpty) &&
          suggestion.extractedSpecs.isNotEmpty) {
        _descriptionController.text =
            'Spesifikasi terdeteksi: ${suggestion.extractedSpecs}';
      }
    });

    final recordId = suggestion.lastScanRecordId;
    if (recordId != null) {
      unawaited(
        _mlController.submitScanFeedback(
          scanRecordId: recordId,
          accepted: true,
        ),
      );
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isAutoScan
                ? 'Benda terdeteksi: "$autoTitle" (${suggestion.categoryName}). Data barang terisi otomatis!'
                : 'Saran benda, kategori, tag, & harga diterapkan.',
          ),
        ),
      );
  }

  Future<void> _showScanObjectDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Scan Benda Baru (ML Kit)'),
          content: const Text(
            'Arahkan kamera atau pilih foto benda dari galeri. Revora akan mendeteksi objek, menentukan kategori, membaca teks spesifikasi, dan mengisi form tambah barang otomatis.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _pickAndAnalyzePhoto(fromCamera: false);
              },
              icon: const Icon(Icons.photo_library_outlined, size: 17),
              label: const Text('Pilih Galeri'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _pickAndAnalyzePhoto(fromCamera: true);
              },
              icon: const Icon(Icons.camera_alt_outlined, size: 17),
              label: const Text('Scan Kamera'),
            ),
          ],
        );
      },
    );
  }

  void _publishListing() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final parsedPrice = int.tryParse(
          _priceController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;

    final brandModelParts = _brandModelController.text.trim().split(' ');
    final brand = brandModelParts.isEmpty ? '' : brandModelParts.first;
    final model = brandModelParts.length > 1
        ? brandModelParts.sublist(1).join(' ')
        : '';

    final sellerName =
        _authController.currentUser.value?.name ?? 'Pengguna Revora';

    final flags = <String>[
      if (_suggestion?.hasContactWarning == true) 'contact_in_image',
    ];

    final newProduct = Product(
      id: 'prod-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      price: parsedPrice,
      condition: _selectedCondition,
      location: _selectedCity,
      categoryId: _selectedCategoryId,
      imageAsset: _pickedImageBytes != null
          ? (_pickedImagePath ?? 'picked_image')
          : _selectedAsset,
      imageBytes: _pickedImageBytes,
      isRecommended: false,
      isLatest: true,
      brand: brand,
      model: model,
      description: _descriptionController.text.trim(),
      tags: _tags.isEmpty ? <String>['#revora', '#barangbekas'] : _tags,
      sellerName: sellerName,
      isOwnedByCurrentUser: true,
      flags: flags,
    );

    final scanRecordId = _suggestion?.lastScanRecordId;
    if (scanRecordId != null && _suggestion != null) {
      final matchedSuggested =
          _selectedCategoryId == _suggestion!.categoryId;
      unawaited(
        _mlController.submitScanFeedback(
          scanRecordId: scanRecordId,
          accepted: _suggestionApplied && matchedSuggested,
          correctedCategorySlug:
              matchedSuggested ? null : _selectedCategoryId,
        ),
      );
    }

    _homeController.addProduct(
      newProduct,
      imageBytes: _pickedImageBytes,
      localImagePath: _pickedImagePath,
      scanRecordId: scanRecordId,
    );
    _authController.incrementSellingCount();
    _resetForm();
    _shellController.selectTab(0);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${newProduct.title} berhasil diterbitkan!'),
          action: SnackBarAction(
            label: 'Barang Saya',
            onPressed: () => Get.toNamed<void>(AppRoutes.myListings),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _homeController.categories
        .where((cat) => cat.id != MockProductService.allCategoryId)
        .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Jual Barang',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Scan Benda · Google ML Kit',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey<String>('sell-scan-object-button'),
                    onPressed: _isAnalyzing ? null : _showScanObjectDialog,
                    icon: const Icon(
                      Icons.center_focus_strong_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    label: const Text(
                      'Scan Benda',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Scan benda dengan kamera/galeri atau pilih sampel:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey<String>('sell-camera-button'),
                      onPressed: _isAnalyzing
                          ? null
                          : () => _pickAndAnalyzePhoto(fromCamera: true),
                      icon: const Icon(Icons.camera_alt_outlined, size: 17),
                      label: const Text('Scan Kamera'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey<String>('sell-gallery-button'),
                      onPressed: _isAnalyzing
                          ? null
                          : () => _pickAndAnalyzePhoto(fromCamera: false),
                      icon: const Icon(Icons.photo_library_outlined, size: 17),
                      label: const Text('Pilih Galeri'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              if (_pickedImageBytes != null) ...<Widget>[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ProductImage(
                    source: _selectedAsset,
                    bytes: _pickedImageBytes,
                    width: double.infinity,
                    height: 150,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _sampleAssets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final asset = _sampleAssets[index];
                    final isSelected =
                        _pickedImageBytes == null && asset == _selectedAsset;

                    return GestureDetector(
                      onTap: () => _runMlAnalysisForAsset(asset),
                      child: Container(
                        width: 76,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 2.2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            ProductImage(source: asset),
                            if (isSelected)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_isAnalyzing) ...<Widget>[
                const SizedBox(height: 12),
                const LinearProgressIndicator(color: AppColors.primary),
              ],
              if (_suggestion != null) ...<Widget>[
                const SizedBox(height: 14),
                _MlSuggestionCard(
                  suggestion: _suggestion!,
                  priceStats: _serverPriceStats,
                  onApply: _applyMlSuggestion,
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey<String>('sell-title-field'),
                controller: _titleController,
                decoration: _inputDecoration(
                  label: 'Judul barang',
                  hint: 'Contoh: Sony WH-1000XM4 Wireless',
                ),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Judul barang wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue:
                          categories.any((c) => c.id == _selectedCategoryId)
                              ? _selectedCategoryId
                              : categories.first.id,
                      decoration: _inputDecoration(label: 'Kategori'),
                      items: categories
                          .map(
                            (CategoryItem cat) => DropdownMenuItem<String>(
                              value: cat.id,
                              child: Text(
                                cat.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCategoryId = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey<String>('sell-price-field'),
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration(
                        label: 'Harga (Rp)',
                        hint: '2150000',
                      ),
                      validator: (value) {
                        final raw =
                            (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                        final price = int.tryParse(raw) ?? 0;
                        if (price <= 0) {
                          return 'Harga harus > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Kondisi barang',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _conditions.map((cond) {
                  final selected = _selectedCondition == cond;
                  return ChoiceChip(
                    label: Text(cond),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (_) => setState(() => _selectedCondition = cond),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _brandModelController,
                      decoration: _inputDecoration(
                        label: 'Merek & Model',
                        hint: 'Sony WH-1000XM4',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue:
                          AppConstants.availableCities.contains(_selectedCity)
                              ? _selectedCity
                              : AppConstants.defaultCity,
                      decoration: _inputDecoration(label: 'Lokasi'),
                      items: AppConstants.availableCities
                          .map(
                            (city) => DropdownMenuItem<String>(
                              value: city,
                              child: Text(
                                city,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCity = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: _inputDecoration(
                  label: 'Deskripsi',
                  hint: 'Ceritakan kondisi fisik, kelengkapan, dan opsi COD...',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _publishListing,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  'Terbitkan Barang',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String label, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}

class _MlSuggestionCard extends StatelessWidget {
  const _MlSuggestionCard({
    required this.suggestion,
    required this.onApply,
    this.priceStats,
  });

  final MlSuggestion suggestion;
  final PriceSuggestionData? priceStats;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final confidencePct = (suggestion.confidence * 100).round();
    final minP = priceStats?.p25Price ?? suggestion.suggestedPriceMin;
    final maxP = priceStats?.p75Price ?? suggestion.suggestedPriceMax;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${suggestion.featureLabel} · $confidencePct%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              FilledButton(
                onPressed: onApply,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Terapkan Saran',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Benda terdeteksi: ${suggestion.detectedObjectName}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Kategori: ${suggestion.categoryName}'
            '${suggestion.isPrimaryMatch ? '' : ' (Perlu konfirmasi)'}'
            '${suggestion.brand.toLowerCase() != 'generic' && suggestion.brand.isNotEmpty ? ' · Merek: ${suggestion.brand} ${suggestion.model}'.trim() : ''}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          if (suggestion.detectedLabels.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: suggestion.detectedLabels
                  .take(4)
                  .map(
                    (lbl) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.subtleSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        lbl,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (suggestion.diagnosticNote.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              suggestion.diagnosticNote,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFFB45309),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            'Saran harga pasar: ${formatRupiah(minP)} - ${formatRupiah(maxP)}'
            '${priceStats != null ? ' (${priceStats!.sampleCount} pembanding)' : ''}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (suggestion.objectValidationMessage.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Icon(
                  suggestion.objectValidationValid
                      ? Icons.check_circle_outline_rounded
                      : Icons.info_outline_rounded,
                  size: 14,
                  color: suggestion.objectValidationValid
                      ? const Color(0xFF15803D)
                      : const Color(0xFFB45309),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    suggestion.objectValidationMessage,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: suggestion.objectValidationValid
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (suggestion.extractedSpecs.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              'OCR Spesifikasi: ${suggestion.extractedSpecs}',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (suggestion.hasContactWarning) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFED7AA)),
              ),
              child: Text(
                'Peringatan OCR: terdeteksi info kontak (${suggestion.detectedContacts.join(", ")}). Listing akan ditandai untuk moderasi.',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF9A3412),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: suggestion.tags
                .map(
                  (tag) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

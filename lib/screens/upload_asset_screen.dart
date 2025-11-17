// lib/screens/upload_asset_screen.dart
import 'dart:io'; // For File type
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/models/product_model.dart'; // For ProductModel
import 'package:digisphere_app/services/api_service.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:digisphere_app/utils/helpers.dart'; // For formatIDR
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p; // For getting file extension
import 'package:cached_network_image/cached_network_image.dart';

class UploadAssetScreen extends StatefulWidget {
  final String currentCreatorId;
  final ProductModel? existingProduct; // Optional: for editing

  const UploadAssetScreen({
    super.key,
    required this.currentCreatorId,
    this.existingProduct,
  });

  @override
  State<UploadAssetScreen> createState() => _UploadAssetScreenState();
}

class _UploadAssetScreenState extends State<UploadAssetScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  bool get _isEditing => widget.existingProduct != null;

  String? _selectedCategory;
  final List<String> _categories = ["Graphics", "Music", "Videos", "Templates", "Photos", "3D Models", "Sound FX", "LUTs"];
  final List<String> _tags = [];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  final TextEditingController _includedItemsController = TextEditingController();
  final TextEditingController _compatibilityController = TextEditingController();

  File? _previewImageFile;
  String? _existingPreviewImageUrl; // To store URL if editing and not changing image
  File? _assetZipFile;
  String? _existingAssetFileUrl; // To store URL if editing and not changing asset file

  bool _isFeatured = false;
  bool _isPublished = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    if (_isEditing && widget.existingProduct != null) {
      final product = widget.existingProduct!;
      _titleController.text = product.name;
      _descriptionController.text = product.description;
      _priceController.text = product.price.toStringAsFixed(0); // Assuming price doesn't have decimals in DB for this field
      _selectedCategory = product.category;
      _tags.addAll(product.tags);
      _includedItemsController.text = product.details.included.join(', ');
      _compatibilityController.text = product.details.compatibility;
      _isFeatured = product.isFeatured;
      _isPublished = product.isPublished;
      if (product.images.isNotEmpty) {
        _existingPreviewImageUrl = product.images[0];
      }
      _existingAssetFileUrl = product.assetFileUrl;
    }
  }


  Future<void> _pickPreviewImage() async {
    if (_isUploading) return;
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image != null) {
        setState(() {
          _previewImageFile = File(image.path);
          _existingPreviewImageUrl = null; // Clear existing URL if new file is picked
        });
      }
    } catch (e) {
      print('Error picking image: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error picking image: $e'), backgroundColor: AppColors.priceRed));
    }
  }

  Future<void> _pickAssetFile() async {
    if (_isUploading) return;
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip', 'rar', 'psd', 'fig', 'sketch', 'wav', 'mp3', 'mp4', 'mov', 'jpg', 'png', 'pdf', 'glb', 'gltf'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _assetZipFile = File(result.files.single.path!);
          _existingAssetFileUrl = null; // Clear existing URL if new file is picked
        });
      }
    } catch (e) {
      print('Error picking file: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error picking file: $e'), backgroundColor: AppColors.priceRed));
    }
  }

  void _addTag() {
    if (_tagsController.text.isNotEmpty && !_tags.contains(_tagsController.text.trim().toLowerCase())) {
      setState(() {
        _tags.add(_tagsController.text.trim().toLowerCase());
        _tagsController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  String _formatBytes(int bytes, int decimals) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    var i = (bytes.abs() / 1024).floor();
    if (i >= suffixes.length) i = suffixes.length -1;
    if (i == 0) return '$bytes ${suffixes[i]}';
    return '${(bytes / (1024 * (i > 0 ? List.generate(i, (index) => 1024).reduce((a,b) => a*b) : 1 ))).toStringAsFixed(decimals)} ${suffixes[i]}';
  }


  void _submitForm() async {
    if (_isUploading) return;
    if (_formKey.currentState!.validate()) {
      // For creating, preview image is mandatory. For editing, it's optional if one already exists.
      if (!_isEditing && _previewImageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a preview image.'), backgroundColor: AppColors.priceRed));
        return;
      }
      // For creating, asset file is mandatory. For editing, it's optional if one already exists.
      if (!_isEditing && _assetZipFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an asset file.'), backgroundColor: AppColors.priceRed));
        return;
      }


      _formKey.currentState!.save();
      setState(() => _isUploading = true);

      // --- File URL Handling (Placeholders for now) ---
      // In a real app, if _previewImageFile or _assetZipFile is not null,
      // you would upload them here and get back actual URLs.
      // If editing and files are not changed, use _existing...Url.

      String finalPreviewImageUrl;
      if (_previewImageFile != null) {
        // Simulate upload and get URL
        finalPreviewImageUrl = "https://placehold.co/600x400/NEWIMG/FFFFFF?text=${Uri.encodeComponent(_titleController.text)}_new";
        print("New preview image selected, using placeholder: $finalPreviewImageUrl");
      } else if (_isEditing && _existingPreviewImageUrl != null) {
        finalPreviewImageUrl = _existingPreviewImageUrl!;
        print("Existing preview image retained: $finalPreviewImageUrl");
      } else {
        // This case should be caught by validation for create mode
        finalPreviewImageUrl = "https://placehold.co/600x400/NOIMG/000000?text=Error";
      }

      String? finalAssetFileUrl;
      String autoFileTypes = widget.existingProduct?.details.fileTypes ?? "N/A";
      String autoFileSize = widget.existingProduct?.details.fileSize ?? "N/A";

      if (_assetZipFile != null) {
        // Simulate upload and get URL
        finalAssetFileUrl = "https://example.com/assets/new_${_assetZipFile!.path.split('/').last}";
        print("New asset file selected, using placeholder: $finalAssetFileUrl");
        try {
          autoFileSize = _formatBytes(_assetZipFile!.lengthSync(), 2);
          String extension = p.extension(_assetZipFile!.path).replaceFirst('.', '').toUpperCase();
          autoFileTypes = extension.isNotEmpty ? extension : "File";
        } catch (e) { print("Error getting new asset file details: $e"); }
      } else if (_isEditing && _existingAssetFileUrl != null) {
        finalAssetFileUrl = _existingAssetFileUrl;
        print("Existing asset file retained: $finalAssetFileUrl");
        // File type and size would be from existingProduct.details
      }
      // If creating, _assetZipFile is mandatory by validation above.

      final List<String> includedItemsList = _includedItemsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

      final Map<String, dynamic> productDetails = {
        'included': includedItemsList.isNotEmpty ? includedItemsList : (widget.existingProduct?.details.included ?? ["Main asset file"]),
        'fileTypes': autoFileTypes,
        'fileSize': autoFileSize,
        'compatibility': _compatibilityController.text.trim().isNotEmpty ? _compatibilityController.text.trim() : (widget.existingProduct?.details.compatibility ?? "N/A"),
      };

      try {
        ProductModel? resultProduct;
        if (_isEditing) {
          // Construct updates map - only send fields that can be changed
          Map<String, dynamic> updates = {
            'name': _titleController.text.trim(),
            'description': _descriptionController.text.trim(),
            'price': double.parse(_priceController.text.trim()),
            'category': _selectedCategory!,
            'tags': _tags,
            'images': [finalPreviewImageUrl], // Send new/existing URL
            'details': productDetails,
            'isFeatured': _isFeatured,
            'isPublished': _isPublished,
          };
          if (finalAssetFileUrl != null) { // Only include if it's set (new or existing)
            updates['assetFileUrl'] = finalAssetFileUrl;
          }
          // Original price might be updatable too if you add the field back
          // if (_originalPriceController.text.trim().isNotEmpty) {
          //   updates['originalPrice'] = double.tryParse(_originalPriceController.text.trim());
          // }


          resultProduct = await _apiService.updateProduct(widget.existingProduct!.id, updates);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('"${resultProduct?.name ?? "Product"}" updated successfully!'), backgroundColor: Colors.green),
            );
            Navigator.of(context).pop(resultProduct ?? true); // Pop with updated product or true for success
          }

        } else { // Creating new product
          resultProduct = await _apiService.createProduct(
            name: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            price: double.parse(_priceController.text.trim()),
            // originalPrice: _originalPriceController.text.trim().isNotEmpty
            //     ? double.tryParse(_originalPriceController.text.trim())
            //     : null,
            category: _selectedCategory!,
            tags: _tags,
            creatorId: widget.currentCreatorId,
            imageUrls: [finalPreviewImageUrl],
            assetFileUrl: finalAssetFileUrl, // Can be null if optional
            details: productDetails,
            isFeatured: _isFeatured,
            isPublished: _isPublished,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('"${resultProduct?.name ?? "Product"}" created successfully!'), backgroundColor: Colors.green),
            );
            Navigator.of(context).pop(resultProduct ?? true);
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to ${_isEditing ? "update" : "create"} product: ${e.toString().replaceFirst("Exception: ","")}'), backgroundColor: AppColors.priceRed),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isUploading = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _tagsController.dispose();
    _includedItemsController.dispose();
    _compatibilityController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    String? prefixText,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixText: prefixText,
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5)
          ),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300)
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(fontSize: 15),
        readOnly: _isUploading,
      ),
    );
  }

  Widget _buildFilePickerRow({
    required String label,
    required IconData icon,
    File? selectedFile, // Made optional
    String? existingFileUrl, // To display if no new file is picked
    required VoidCallback onPickFile,
    bool isImage = false,
  }) {
    String displayFileName = "No file selected";
    bool hasFile = false;
    if (selectedFile != null) {
      displayFileName = selectedFile.path.split('/').last;
      hasFile = true;
    } else if (existingFileUrl != null && existingFileUrl.isNotEmpty) {
      displayFileName = "Current: ${existingFileUrl.split('/').last}";
      hasFile = true;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.primaryText)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.iconGrey, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  displayFileName,
                  style: TextStyle(
                    color: hasFile ? AppColors.primaryText : AppColors.secondaryText,
                    fontStyle: !hasFile ? FontStyle.italic : FontStyle.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: _isUploading ? null : onPickFile,
                child: Text(selectedFile != null ? 'Change' : (existingFileUrl != null && existingFileUrl.isNotEmpty ? 'Change' : 'Choose File')),
              ),
            ],
          ),
        ),
        if (isImage && (selectedFile != null || (existingFileUrl != null && existingFileUrl.isNotEmpty)))
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: selectedFile != null
                  ? Image.file(
                selectedFile, width: 100, height: 100, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 100, height: 100, color: Colors.grey.shade200,
                  child: const Center(child: Text('Preview N/A', textAlign: TextAlign.center, style: TextStyle(fontSize: 10))),
                ),
              )
                  : (existingFileUrl != null && existingFileUrl.isNotEmpty ? CachedNetworkImage(
                imageUrl: existingFileUrl, width: 100, height: 100, fit: BoxFit.cover,
                placeholder: (context, url) => Container(width:100, height:100, color: Colors.grey.shade200, child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                errorWidget: (context, url, error) => Container(width:100, height:100, color: Colors.grey.shade200, child: const Icon(FontAwesomeIcons.image, color: AppColors.iconGrey)),
              ) : Container(width: 100, height: 100, color: Colors.grey.shade200, child: const Center(child: Text('No Image')))),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Asset' : 'Create New Asset'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
        ),
      ),
      body: AbsorbPointer(
        absorbing: _isUploading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildTextField(
                  controller: _titleController,
                  label: 'Asset Title*',
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required.' : null,
                ),
                _buildTextField(
                  controller: _descriptionController,
                  label: 'Description*',
                  maxLines: 4,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Description is required.' : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Category*',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    value: _selectedCategory,
                    hint: const Text('Select category'),
                    items: _categories.map((c) => DropdownMenuItem<String>(value: c, child: Text(c))).toList(),
                    onChanged: _isUploading ? null : (v) => setState(() => _selectedCategory = v),
                    validator: (v) => v == null ? 'Category is required.' : null,
                  ),
                ),
                _buildTextField(
                  controller: _priceController,
                  label: 'Price (IDR)*',
                  prefixText: 'Rp ',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Price is required.';
                    if (double.tryParse(v.trim()) == null || double.parse(v.trim()) < 0) return 'Invalid price.';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                _buildTextField(
                  controller: _tagsController,
                  label: 'Add Tag (e.g., minimal, ui kit)',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: AppColors.accent),
                    onPressed: _isUploading ? null : _addTag,
                  ),
                ),
                if (_tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
                    child: Wrap(
                      spacing: 6.0,
                      runSpacing: 6.0,
                      children: _tags.map((tag) => Chip(
                        label: Text(tag, style: const TextStyle(fontSize: 12)),
                        onDeleted: _isUploading ? null : () => _removeTag(tag),
                        deleteIconColor: AppColors.secondaryText,
                        backgroundColor: AppColors.accent.withOpacity(0.1),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      )).toList(),
                    ),
                  ),

                const SizedBox(height: 10),
                Text("Asset Details", style: Theme.of(context).textTheme.titleMedium),
                _buildTextField(controller: _includedItemsController, label: 'What\'s Included? (comma-separated)'),
                _buildTextField(controller: _compatibilityController, label: 'Compatible With (e.g., Figma, PS CS6+)'),

                const SizedBox(height: 16),
                _buildFilePickerRow(
                  label: 'Preview Image*',
                  icon: FontAwesomeIcons.image,
                  selectedFile: _previewImageFile,
                  existingFileUrl: _existingPreviewImageUrl,
                  onPickFile: _pickPreviewImage,
                  isImage: true,
                ),
                const SizedBox(height: 16),
                _buildFilePickerRow(
                  label: 'Asset File' + (_isEditing ? ' (Optional if not changing)' : '*'),
                  icon: FontAwesomeIcons.fileZipper,
                  selectedFile: _assetZipFile,
                  existingFileUrl: _existingAssetFileUrl,
                  onPickFile: _pickAssetFile,
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Feature this asset?'),
                  value: _isFeatured,
                  onChanged: _isUploading ? null : (val) => setState(() => _isFeatured = val),
                  activeColor: AppColors.accent,
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  title: const Text('Publish immediately?'),
                  subtitle: Text(_isEditing ? 'Changes will be live upon update.' : 'If unchecked, it will be saved as a draft.'),
                  value: _isPublished,
                  onChanged: _isUploading ? null : (val) => setState(() => _isPublished = val),
                  activeColor: AppColors.accent,
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: _isUploading ? Container(width: 20, height: 20, child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : Icon(_isEditing ? FontAwesomeIcons.floppyDisk : FontAwesomeIcons.cloudArrowUp, size: 18),
                  label: Text(_isUploading ? 'Submitting...' : (_isEditing ? 'Update Asset' : 'Submit Asset for Review')),
                  onPressed: _isUploading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

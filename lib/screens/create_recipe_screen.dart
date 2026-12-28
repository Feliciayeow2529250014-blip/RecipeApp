import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pantrypick/services/cloudinary_manager.dart';
import 'package:pantrypick/services/database_manager.dart';
import 'package:pantrypick/widgets/error_message.dart';
import 'package:pantrypick/main.dart';

class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({super.key});

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> with SingleTickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cookingTimeController = TextEditingController();

  final _picker = ImagePicker();
  final db = DatabaseManager();
  final cloudinary = CloudinaryManager();

  late final AnimationController _entranceController;

  File? _selectedImageFile;

  String _errorImagePhoto = '';
  String _errorTextName = '';
  String _errorTextDescription = '';
  String _errorSelectCategory = '';
  String _errorTextCookingTime = '';
  String _errorTextIngredients = '';
  String _errorTextInstructions = '';

  final List<_IngredientRowData> _ingredients = [_IngredientRowData()];
  final List<_InstructionStepData> _instructionSteps = [_InstructionStepData()];

  List _categories = const [];
  List _ingredientOptions = const [];
  bool _isLoadingMasterData = true;
  bool _isSubmitting = false;
  bool _isCreateBtnPressed = false;

  String? _selectedCategoryId;
  String? _selectedCategoryName;

  static const List<String> _units = [
    'gram',
    'kg',
    'ml',
    'L',
    'tsp',
    'tbsp',
    'pcs',
    'clove',
    'slice',
    'cup',
    'pinch',
    'to taste',
  ];

  static final List<DropdownMenuItem<String>> _unitItems = _units
      .map(
        (unit) => DropdownMenuItem<String>(
          value: unit,
          child: Text(unit, style: const TextStyle(fontSize: 14)),
        ),
      )
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..forward();
    _loadMasterData();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _cookingTimeController.dispose();
    for (final item in _ingredients) {
      item.dispose();
    }
    for (final step in _instructionSteps) {
      step.dispose();
    }
    super.dispose();
  }

  Future<void> _loadMasterData() async {
    try {
      final results = await Future.wait([
        db.getDataCategorys(),
        db.getDataIngredients(),
      ]);

      if (!mounted) return;
      setState(() {
        _categories = results[0];
        _ingredientOptions = results[1];
        _isLoadingMasterData = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMasterData = false);
      _showSnackBar(
        'Failed to load categories or ingredients.',
        backgroundColor: Colors.redAccent,
      );
    }
  }

  void _showSnackBar(String message, {Color? backgroundColor}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
        backgroundColor: backgroundColor,
      ),
    );
  }

  void _addIngredientRow() {
    setState(() {
      _ingredients.add(_IngredientRowData());
    });
  }

  void _removeIngredientRow(int index) {
    if (_ingredients.length == 1) return;
    final removed = _ingredients[index];
    setState(() {
      _ingredients.removeAt(index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      removed.dispose();
    });
  }

  void _addInstructionStep({bool focusNew = true}) {
    final newStep = _InstructionStepData();
    setState(() {
      _instructionSteps.add(newStep);
    });
    if (focusNew) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) newStep.focusNode.requestFocus();
      });
    }
  }

  void _removeInstructionStep(int index) {
    if (_instructionSteps.length == 1) {
      _instructionSteps[0].controller.clear();
      return;
    }
    final removed = _instructionSteps[index];
    setState(() {
      _instructionSteps.removeAt(index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      removed.dispose();
    });
  }

  String _buildCleanInstructions() {
    final validSteps = <String>[];
    for (final step in _instructionSteps) {
      final text = step.controller.text.trim();
      if (text.isNotEmpty) {
        validSteps.add(text);
      }
    }
    return [
      for (var i = 0; i < validSteps.length; i++) '${i + 1}. ${validSteps[i]}',
    ].join('\n');
  }

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 90,
    );

    if (pickedFile == null) return;

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: pickedFile.path,
      aspectRatio: const CropAspectRatio(ratioX: 4, ratioY: 3),
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Edit Recipe Photo',
          toolbarColor: const Color(0xFF405747),
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: const Color(0xFF405747),
          initAspectRatio: CropAspectRatioPreset.ratio4x3,
          lockAspectRatio: true,
          hideBottomControls: true,
        ),
      ],
    );

    if (croppedFile != null && mounted) {
      setState(() {
        _selectedImageFile = File(croppedFile.path);
        _errorImagePhoto = '';
      });
    }
  }

  void _showPicker() {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Image Source',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252823),
                  ),
                ),
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_library, color: Color(0xFF405747)),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _getImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_camera, color: Color(0xFF405747)),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _getImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showSearchablePicker({
    required String title,
    required List items,
    required String? selectedId,
    required void Function(String id, String name) onSelected,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 500),
        reverseDuration: Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
      ),
      builder: (_) => _SearchablePickerSheet(
        title: title,
        items: items,
        selectedId: selectedId,
        onSelected: onSelected,
      ),
    );
  }

  Future<void> _submitRecipe() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final cleanedInstructions = _buildCleanInstructions();
    final cookingTime = int.tryParse(_cookingTimeController.text.trim());

    final errorImage = _selectedImageFile == null ? ErrorMessageRecipe.imageNoInput : '';
    final errorName = title.isEmpty ? ErrorMessageRecipe.nameNoInput : '';
    final errorDescription = description.isEmpty ? ErrorMessageRecipe.descriptionNoInput : '';
    final errorCategory = _selectedCategoryId == null ? ErrorMessageRecipe.categoryNoSelect : '';
    final errorCookingTime = cookingTime == null ? ErrorMessageRecipe.cookingTimeNoInput : cookingTime <= 0 ? ErrorMessageRecipe.cookingTimeCanNotZero : '';

    String errorIngredient = '';
    final formattedIngredients = [];
    if(_ingredients.isEmpty) {
      errorIngredient = ErrorMessageRecipe.ingredientsNoInput;
    } else {
      for(final item in _ingredients) {
        final qty = int.tryParse(item.quantityController.text.trim());
        if(item.ingredientId == null || item.ingredientId!.isEmpty || qty == null || qty <= 0) {
          errorIngredient = ErrorMessageRecipe.ingredientsInvalid;
          break;
        }
        formattedIngredients.add({
          'idingredients': item.ingredientId,
          'quantity': qty,
          'unit': item.unit,
        });
      }
    }

    final errorInstruction = cleanedInstructions.isEmpty ? ErrorMessageRecipe.instrcuctionNoInput : '';

    setState(() {
      _errorImagePhoto = errorImage;
      _errorTextName = errorName;
      _errorTextDescription = errorDescription;
      _errorSelectCategory = errorCategory;
      _errorTextCookingTime = errorCookingTime;
      _errorTextIngredients = errorIngredient;
      _errorTextInstructions = errorInstruction;
    });

    if (errorImage.isNotEmpty ||
        errorName.isNotEmpty ||
        errorDescription.isNotEmpty ||
        errorCategory.isNotEmpty ||
        errorCookingTime.isNotEmpty ||
        errorIngredient.isNotEmpty ||
        errorInstruction.isNotEmpty) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final imageUrl = await cloudinary.uploadImage(
        _selectedImageFile!,
        uploadPreset: cloudinary.recipesPreset,
      );

      if (imageUrl == null) {
        throw Exception('Failed to upload image to Cloudinary');
      }

      final success = await db.addRecipe(
        title,
        description,
        cleanedInstructions,
        imageUrl,
        cookingTime!,
        formattedIngredients,
        _selectedCategoryId!,
      );

      if (!mounted) return;
      if (success) {
        _resetForm();
        _showSnackBar('Recipe created successfully!');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => MainScreen()),
          (route) => false,
        );
      } else {
        _showSnackBar('Failed to create recipe. Please try again.');
      }
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _resetForm() {
    _titleController.clear();
    _descriptionController.clear();
    _cookingTimeController.clear();
    final oldIngredients = List<_IngredientRowData>.from(_ingredients);
    final oldSteps = List<_InstructionStepData>.from(_instructionSteps);
    setState(() {
      _selectedCategoryId = null;
      _selectedCategoryName = null;
      _selectedImageFile = null;
      _errorImagePhoto = '';
      _errorTextName = '';
      _errorTextDescription = '';
      _errorSelectCategory = '';
      _errorTextCookingTime = '';
      _errorTextIngredients = '';
      _errorTextInstructions = '';
      _ingredients
        ..clear()
        ..add(_IngredientRowData());
      _instructionSteps
        ..clear()
        ..add(_InstructionStepData());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final item in oldIngredients) {
        item.dispose();
      }
      for (final step in oldSteps) {
        step.dispose();
      }
    });
  }

  Widget _easeInSection({required int index, required Widget child}) {
    final start = (index * 0.1).clamp(0.0, 0.5);
    final end = (start + 0.5).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return RepaintBoundary(
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F1),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _easeInSection(index: 0, child: _buildHeader()),
              const SizedBox(height: 22),
              _easeInSection(index: 1, child: _buildPhotoCard()),
              const SizedBox(height: 18),
              _easeInSection(index: 2, child: _buildRecipeCard()),
              const SizedBox(height: 26),
              _easeInSection(index: 3, child: _buildCreateRecipeBUtton()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create recipe',
          style: TextStyle(
            color: Color(0xFF252823),
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Share your favorite homemade dish',
          style: TextStyle(
            color: Color(0xFF666B63),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildCardContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFFE7E4DC)),
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(String title, {String? trailing}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF252823),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: const TextStyle(
              color: Color(0xFF666B63),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }

  Widget _buildErrorText(String message) {
    if (message.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        message,
        style: const TextStyle(
          color: Colors.redAccent,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({ required String hintText, Widget? prefixIcon, String? suffixText, bool hasError = false }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF666B63), fontSize: 14),
      prefixIcon: prefixIcon,
      suffixText: suffixText,
      suffixStyle: const TextStyle(
        color: Color(0xFF666B63),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFFCFBF8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: hasError ? Colors.redAccent : const Color(0xFFE7E4DC),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: hasError ? Colors.redAccent : const Color(0xFF666B63),
          width: 1.2,
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF252823),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSelectField({
    required String hintText,
    required String? valueText,
    required bool hasError,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFFFCFBF8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasError ? Colors.redAccent : const Color(0xFFE7E4DC),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                valueText ?? hintText,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: valueText == null
                      ? const Color(0xFF666B63)
                      : const Color(0xFF252823),
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(
              Icons.search,
              size: 18,
              color: Color(0xFF666B63),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Recipe photo', trailing: '4:3'),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _showPicker,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F5F1),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _errorImagePhoto.isNotEmpty
                        ? Colors.redAccent
                        : const Color(0xFFD8E0D6),
                    width: 1.2,
                  ),
                ),
                child: _selectedImageFile == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 36,
                            color: Color(0xFF526B5B),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Tap to upload recipe photo',
                            style: TextStyle(
                              color: Color(0xFF252823),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'JPG or PNG',
                            style: TextStyle(
                              color: Color(0xFF666B63),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          _selectedImageFile!,
                          width: double.infinity,
                          cacheWidth: 800,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
          ),
          _buildErrorText(_errorImagePhoto),
        ],
      ),
    );
  }

  Widget _buildRecipeCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Recipe details'),
          const SizedBox(height: 14),

          // Input Recipe Name
          _buildFieldLabel('Recipe name'),
          TextField(
            controller: _titleController,
            maxLength: 50,
            onChanged: (_) {
              if (_errorTextName.isNotEmpty) {
                setState(() => _errorTextName = '');
              }
            },
            decoration: _inputDecoration(
              hintText: 'e.g. Roasted Vegetable Bowl',
              hasError: _errorTextName.isNotEmpty,
            ).copyWith(counterText: ''),
          ),
          _buildErrorText(_errorTextName),
          const SizedBox(height: 14),

          // Input Recipe Description
          _buildFieldLabel('Description'),
          TextField(
            controller: _descriptionController,
            minLines: 2,
            maxLines: 4,
            onChanged: (_) {
              if (_errorTextDescription.isNotEmpty) {
                setState(() => _errorTextDescription = '');
              }
            },
            decoration: _inputDecoration(
              hintText: 'Write a short description about this dish...',
              hasError: _errorTextDescription.isNotEmpty,
            ),
          ),
          _buildErrorText(_errorTextDescription),
          const SizedBox(height: 14),

          // Section Recipe Category
          _buildFieldLabel('Category'),
          _buildSelectField(
            hintText: _isLoadingMasterData ? 'Loading...' : 'Select category',
            valueText: _selectedCategoryName,
            hasError: _errorSelectCategory.isNotEmpty,
            onTap: _isLoadingMasterData
                ? null
                : () {
                    _showSearchablePicker(
                      title: 'Category',
                      items: _categories,
                      selectedId: _selectedCategoryId,
                      onSelected: (id, name) {
                        setState(() {
                          _selectedCategoryId = id;
                          _selectedCategoryName = name;
                          _errorSelectCategory = '';
                        });
                      },
                    );
                  },
          ),
          _buildErrorText(_errorSelectCategory),
          const SizedBox(height: 14),

          // Input Recipe Cooking Time
          _buildFieldLabel('Cooking time'),
          TextField(
            controller: _cookingTimeController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) {
              if (_errorTextCookingTime.isNotEmpty) {
                setState(() => _errorTextCookingTime = '');
              }
            },
            decoration: _inputDecoration(
              hintText: '30',
              suffixText: 'min',
              hasError: _errorTextCookingTime.isNotEmpty,
            ),
          ),
          _buildErrorText(_errorTextCookingTime),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1, color: Color(0xFFE7E4DC)),
          ),

          // Section Recipe Ingredients
          _buildSectionTitle(
            'Ingredients',
            trailing:
                '${_ingredients.length} ${_ingredients.length == 1 ? 'item' : 'items'}',
          ),

          const SizedBox(height: 12),

          for(var i = 0; i < _ingredients.length; i++) ...[
            KeyedSubtree(
              key: ObjectKey(_ingredients[i]),
              child: _buildIngredientRow(i, _ingredients[i]),
            ),
            if (i < _ingredients.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: Color(0xFFE7E4DC)),
              ),
          ],

          _buildErrorText(_errorTextIngredients),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: _addIngredientRow,
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Add ingredient',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF405747),
                backgroundColor: const Color(0xFFE8ECE6),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFD8E0D6)),
                ),
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1, color: Color(0xFFE7E4DC)),
          ),

          // Input Recipe Instruction
          _buildSectionTitle(
            'Instructions',
            trailing:
                '${_instructionSteps.length} ${_instructionSteps.length == 1 ? 'step' : 'steps'}',
          ),

          const SizedBox(height: 12),
          for (var i = 0; i < _instructionSteps.length; i++) ...[
            KeyedSubtree(
              key: ObjectKey(_instructionSteps[i]),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: i < _instructionSteps.length - 1 ? 10 : 0,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      margin: const EdgeInsets.only(top: 10, right: 10),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8ECE6),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Color(0xFF405747),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _instructionSteps[i].controller,
                        focusNode: _instructionSteps[i].focusNode,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) {
                          if (i == _instructionSteps.length - 1) {
                            _addInstructionStep(focusNew: true);
                          } else {
                            _instructionSteps[i + 1].focusNode.requestFocus();
                          }
                        },
                        onChanged: (_) {
                          if (_errorTextInstructions.isNotEmpty) {
                            setState(() => _errorTextInstructions = '');
                          }
                        },
                        decoration: _inputDecoration(
                          hintText: 'Write step ${i + 1}...',
                          hasError: _errorTextInstructions.isNotEmpty &&
                              i == 0 &&
                              _instructionSteps[i].controller.text.trim().isEmpty,
                        ),
                      ),
                    ),
                    if (_instructionSteps.length > 1)
                      IconButton(
                        onPressed: () => _removeInstructionStep(i),
                        tooltip: 'Remove step',
                        icon: const Icon(
                          Icons.close,
                          color: Color(0xFF666B63),
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],

          _buildErrorText(_errorTextInstructions),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _addInstructionStep(focusNew: true),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Add step',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF405747),
                backgroundColor: const Color(0xFFE8ECE6),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFD8E0D6)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientRow(int index, _IngredientRowData item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSelectField(
                hintText: _isLoadingMasterData ? 'Loading ingredients...' : 'Select ingredient',
                valueText: item.ingredientName,
                hasError: _errorTextIngredients.isNotEmpty && item.ingredientId == null,
                onTap: _isLoadingMasterData ? null : () {
                        _showSearchablePicker(
                          title: 'Ingredient',
                          items: _ingredientOptions,
                          selectedId: item.ingredientId,
                          onSelected: (id, name) {
                            setState(() {
                              item.ingredientId = id;
                              item.ingredientName = name;
                              _errorTextIngredients = '';
                            });
                          },
                        );
                      },
              ),
            ),

            if (_ingredients.length > 1) ...[
              const SizedBox(width: 6),
              IconButton(
                onPressed: () => _removeIngredientRow(index),
                tooltip: 'Remove ingredient',
                icon: const Icon(
                  Icons.close,
                  color: Color(0xFF666B63),
                  size: 20,
                ),
              ),
            ],
          ],
        ),
  
        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: item.quantityController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) {
                  if (_errorTextIngredients.isNotEmpty) {
                    setState(() => _errorTextIngredients = '');
                  }
                },
                decoration: _inputDecoration(
                  hintText: 'Qty',
                  hasError: _errorTextIngredients.isNotEmpty &&
                      (int.tryParse(item.quantityController.text.trim()) ??
                              0) <=
                          0,
                ),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                initialValue: item.unit,
                isExpanded: true,
                decoration: _inputDecoration(hintText: 'Unit'),
                items: _unitItems,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => item.unit = value);
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Create Recipe Button
  Widget _buildCreateRecipeBUtton() {
    return Listener(
      onPointerDown: (_) {
        if (!_isSubmitting) {
          setState(() => _isCreateBtnPressed = true);
        }
      },
      onPointerUp: (_) => setState(() => _isCreateBtnPressed = false),
      onPointerCancel: (_) => setState(() => _isCreateBtnPressed = false),
      child: AnimatedScale(
        scale: _isCreateBtnPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submitRecipe,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF405747),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFF9EB0A2),
              elevation: _isCreateBtnPressed ? 0 : 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: _isSubmitting ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  ) : const Text(
                    'Create Recipe',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _IngredientRowData {
  String? ingredientId;
  String? ingredientName;
  final TextEditingController quantityController = TextEditingController();
  String unit = 'gram';

  void dispose() {
    quantityController.dispose();
  }
}

class _InstructionStepData {
  final TextEditingController controller = TextEditingController();
  final FocusNode focusNode = FocusNode();

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}

class _SearchablePickerSheet extends StatefulWidget {
  final String title;
  final List items;
  final String? selectedId;
  final void Function(String id, String name) onSelected;

  const _SearchablePickerSheet({
    required this.title,
    required this.items,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  State<_SearchablePickerSheet> createState() => _SearchablePickerSheetState();
}

class _SearchablePickerSheetState extends State<_SearchablePickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.isEmpty ? widget.items : widget.items.where((item) {
                      final name = (item['name'] as String? ?? '').toLowerCase();
                      return name.contains(_query);
                    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, scrollController) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8E0D6),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Text(
                widget.title,
                style: const TextStyle(
                  color: Color(0xFF252823),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search ${widget.title}...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF666B63),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF666B63),
                    size: 20,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFFFCFBF8),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE7E4DC)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFF666B63),
                      width: 1.2,
                    ),
                  ),
                ),
                onChanged: (val) =>
                    setState(() => _query = val.trim().toLowerCase()),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: filtered.isEmpty ? const Center(
                        child: Text(
                          'No matching items found.',
                          style: TextStyle(color: Color(0xFF666B63)),
                        ),
                      ) : ListView.separated(
                        controller: scrollController,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(
                          height: 1,
                          color: Color(0xFFE7E4DC),
                        ),
                        itemBuilder: (_, index) {
                          final item = filtered[index];
                          final id = item['id'] as String;
                          final name = item['name'] as String? ?? '';
                          final isSelected = id == widget.selectedId;

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            title: Text(
                              name,
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF405747)
                                    : const Color(0xFF252823),
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                fontSize: 15,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    Icons.check_circle,
                                    color: Color(0xFF405747),
                                    size: 20,
                                  )
                                : null,
                            onTap: () {
                              widget.onSelected(id, name);
                              Navigator.of(context).pop();
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
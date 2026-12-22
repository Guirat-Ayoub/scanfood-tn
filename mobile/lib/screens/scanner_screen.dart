import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';
import '../services/scan_history_service.dart';
import '../theme/app_colors.dart';
import 'add_expense_screen.dart';
import 'product_details_screen.dart';

class ScannerScreen extends StatefulWidget {
  final bool isActive;

  const ScannerScreen({super.key, this.isActive = true});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  final ProductService productService = ProductService();
  final ScanHistoryService scanHistoryService = ScanHistoryService();

  late final MobileScannerController _controller;
  late final AnimationController _scanLineController;
  late final Animation<double> _scanLineAnimation;

  String? scannedCode;
  ProductModel? product;
  bool isLoading = false;
  bool _torchEnabled = false;
  bool _cameraError = false;
  String? errorMessage;

  bool get _productNotFound =>
      errorMessage?.contains('Product not found') ?? false;

  @override
  void initState() {
    super.initState();

    _controller = MobileScannerController(
      autoStart: false,
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
    );

    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanLineAnimation = Tween<double>(begin: 8, end: 172).animate(
      CurvedAnimation(parent: _scanLineController, curve: Curves.easeInOut),
    );

    if (widget.isActive) {
      unawaited(_startCamera());
    }
  }

  @override
  void didUpdateWidget(covariant ScannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        unawaited(_startCamera());
      } else {
        unawaited(_stopCamera());
      }
    }
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startCamera() async {
    if (!mounted || !widget.isActive || scannedCode != null || isLoading) {
      return;
    }

    try {
      await _controller.start();

      if (!mounted) return;

      setState(() {
        _cameraError = false;
        _torchEnabled = false;
        errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _cameraError = true;
        errorMessage =
            'Impossible d’accéder à la caméra. Vérifiez les autorisations de votre appareil.';
      });
    }
  }

  Future<void> _stopCamera() async {
    try {
      await _controller.stop();
    } catch (_) {}

    if (mounted) {
      setState(() {
        _torchEnabled = false;
      });
    }
  }

  Future<void> _toggleTorch() async {
    if (!_controller.value.isRunning || !widget.isActive) return;

    try {
      await _controller.toggleTorch();

      if (!mounted) return;

      setState(() {
        _torchEnabled = !_torchEnabled;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de contrôler le flash.')),
      );
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (!widget.isActive || scannedCode != null || isLoading) return;
    if (capture.barcodes.isEmpty) return;

    final code = capture.barcodes.first.rawValue;

    if (code == null || code.isEmpty) return;

    setState(() {
      scannedCode = code;
      isLoading = true;
      errorMessage = null;
      product = null;
    });

    await _stopCamera();

    if (!mounted) return;

    try {
      final result = await productService.getProductByBarcode(code);

      try {
        await scanHistoryService.recordScan(code);
      } catch (_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produit ouvert, mais historique non enregistré.'),
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        product = result;
        isLoading = false;
      });

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductDetailsScreen(product: result),
        ),
      );

      if (!mounted) return;

      await _scanAgain();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  Future<void> _openManualExpense() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
    );

    if (!mounted) return;

    await _scanAgain();
  }

  Future<void> _scanAgain() async {
    if (!mounted) return;

    setState(() {
      scannedCode = null;
      product = null;
      errorMessage = null;
      isLoading = false;
      _cameraError = false;
    });

    if (widget.isActive) {
      await _startCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101713),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (!_cameraError)
            MobileScanner(controller: _controller, onDetect: _onDetect),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xAA07130D),
                  Colors.transparent,
                  Color(0x22000000),
                  Color(0xDD07130D),
                ],
                stops: [0, 0.28, 0.55, 1],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                const Spacer(),
                if (scannedCode == null && !_cameraError) _buildScannerFrame(),
                const Spacer(),
                _buildBottomPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ScanFood TN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'PRODUCT SCANNER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color:
                _torchEnabled
                    ? AppColors.orange
                    : Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: scannedCode == null && !_cameraError ? _toggleTorch : null,
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  _torchEnabled ? Icons.flash_on : Icons.flash_off,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerFrame() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Scan your product',
          style: TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Position the barcode inside the frame',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 25),
        SizedBox(
          width: 290,
          height: 190,
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.035),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                      width: 1,
                    ),
                  ),
                ),
              ),
              _buildCorner(top: 0, left: 0),
              _buildCorner(top: 0, right: 0),
              _buildCorner(bottom: 0, left: 0),
              _buildCorner(bottom: 0, right: 0),
              AnimatedBuilder(
                animation: _scanLineAnimation,
                builder: (context, child) {
                  return Positioned(
                    top: _scanLineAnimation.value,
                    left: 13,
                    right: 13,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.orange.withValues(alpha: 0.65),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF64D98B),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Camera ready · Searching for barcode',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCorner({
    double? top,
    double? bottom,
    double? left,
    double? right,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: SizedBox(
        width: 30,
        height: 30,
        child: CustomPaint(
          painter: _ScannerCornerPainter(
            flipHorizontal: right != null,
            flipVertical: bottom != null,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F7F1),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child:
          scannedCode == null
              ? _buildScannerInstructions()
              : _buildProductResult(),
    );
  }

  Widget _buildScannerInstructions() {
    if (_cameraError) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.camera_alt_outlined, color: Colors.red, size: 35),
          const SizedBox(height: 10),
          const Text(
            'Caméra indisponible',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage ?? 'Une erreur est survenue.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 15),
          _buildScanAgainButton(),
        ],
      );
    }

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.center_focus_strong_rounded,
            color: AppColors.darkGreen,
            size: 25,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ready to scan?',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Place the barcode inside the frame. '
                'We will identify your product automatically.',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductResult() {
    if (isLoading) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppColors.darkGreen),
          SizedBox(height: 12),
          Text(
            'Recherche du produit...',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    if (errorMessage != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _productNotFound ? Icons.inventory_2_outlined : Icons.error_outline,
            color: _productNotFound ? AppColors.orange : Colors.red,
            size: 35,
          ),
          const SizedBox(height: 10),
          Text(
            _productNotFound ? 'Produit non référencé' : 'Erreur de recherche',
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _productNotFound
                ? 'Ce produit n’existe pas dans notre base de données. '
                    'Vous pouvez tout de même enregistrer votre achat manuellement.'
                : errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          if (_productNotFound) ...[
            const SizedBox(height: 8),
            Text(
              'Code-barres : $scannedCode',
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openManualExpense,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Ajouter la dépense manuellement'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          _buildScanAgainButton(),
        ],
      );
    }

    if (product != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: AppColors.darkGreen, size: 35),
          const SizedBox(height: 10),
          Text(
            product!.productName ?? 'Nom inconnu',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          if (product!.brands != null)
            Text(
              product!.brands!,
              style: const TextStyle(color: Colors.black54),
            ),
          const SizedBox(height: 8),
          Text('Code-barres : ${product!.barcode}'),
          const SizedBox(height: 12),
          if (product!.sugars100g != null)
            Text('Sucres : ${product!.sugars100g} g / 100 g'),
          if (product!.proteins100g != null)
            Text('Protéines : ${product!.proteins100g} g / 100 g'),
          if (product!.fat100g != null)
            Text('Matières grasses : ${product!.fat100g} g / 100 g'),
          const SizedBox(height: 15),
          _buildScanAgainButton(),
        ],
      );
    }

    return _buildScanAgainButton();
  }

  Widget _buildScanAgainButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _scanAgain,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'Scanner à nouveau',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _ScannerCornerPainter extends CustomPainter {
  final bool flipHorizontal;
  final bool flipVertical;

  const _ScannerCornerPainter({
    this.flipHorizontal = false,
    this.flipVertical = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = AppColors.orange
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    const cornerLength = 22.0;

    canvas.save();

    canvas.translate(
      flipHorizontal ? size.width : 0,
      flipVertical ? size.height : 0,
    );

    canvas.scale(flipHorizontal ? -1 : 1, flipVertical ? -1 : 1);

    final path =
        Path()
          ..moveTo(0, cornerLength)
          ..lineTo(0, 0)
          ..lineTo(cornerLength, 0);

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScannerCornerPainter oldDelegate) {
    return oldDelegate.flipHorizontal != flipHorizontal ||
        oldDelegate.flipVertical != flipVertical;
  }
}

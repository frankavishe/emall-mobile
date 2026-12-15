import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../domain/product_detail.dart';
import 'product_providers.dart';
import 'product_screen.dart';
import 'widgets/catalog_image.dart';

/// Full-screen product images with pinch zoom from 1× to 4× (FR-007,
/// research R6). Swipe between images; "n / N" shows the position.
class ImageViewer extends StatefulWidget {
  const ImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.fallbackPath = Routes.shopHome,
  });

  final List<ProductImage> images;
  final int initialIndex;

  /// Where Close goes when there is no page to pop back to.
  final String fallbackPath;

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer> {
  late int _index = widget.images.isEmpty
      ? 0
      : widget.initialIndex.clamp(0, widget.images.length - 1);
  late final _pages = PageController(initialPage: _index);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(widget.fallbackPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return Theme(
      data: ThemeData.dark(useMaterial3: true),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Close',
            onPressed: _close,
          ),
          title: images.isNotEmpty
              ? Text('${_index + 1} / ${images.length}')
              : null,
          centerTitle: true,
        ),
        body: images.isEmpty
            ? const Center(
                child: SizedBox.square(
                  dimension: 200,
                  child: CatalogImagePlaceholder(),
                ),
              )
            : PageView.builder(
                controller: _pages,
                itemCount: images.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: Semantics(
                      label: 'Image ${i + 1} of ${images.length}',
                      image: true,
                      child: CatalogImage(
                        url: images[i].url,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// The `/products/:id/images?i=` route. It reads the product page's data
/// (already loaded when opened from the page; fetched on a deep link), and
/// shows the product's not-found state when the product is gone.
class ProductImagesRoute extends ConsumerWidget {
  const ProductImagesRoute({super.key, required this.id, this.index = 0});

  final int? id;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) return const ProductScreen(id: null);
    final async = ref.watch(productDetailProvider(id));
    final product = async.value;
    if (product != null) {
      return ImageViewer(
        images: product.images,
        initialIndex: index,
        fallbackPath: Routes.productPath(id),
      );
    }
    if (async.hasError) return ProductScreen(id: id);
    return const ColoredBox(
      color: Colors.black,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

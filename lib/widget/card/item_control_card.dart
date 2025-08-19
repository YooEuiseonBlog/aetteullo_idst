import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ItemControlCard extends StatefulWidget {
  final String itemNm;
  final double qty;
  final double price;
  final bool isSelected;
  final String like;
  final String image;
  final String mnfct;
  final String industNm;
  final String supplyType;
  final ValueChanged<String>? onLikeChanged;
  final VoidCallback? onTap;
  final ValueChanged<double>? onQuantityChanged;
  final bool resetToggle;

  const ItemControlCard({
    super.key,
    this.onLikeChanged,
    this.onTap,
    this.onQuantityChanged,
    required this.price,
    this.like = 'N',
    this.image = '',
    this.mnfct = '-',
    required this.itemNm,
    this.industNm = '-',
    required this.supplyType,
    this.qty = 0.0,
    this.isSelected = false,
    this.resetToggle = false,
  });

  @override
  State<ItemControlCard> createState() => _ItemControlCardState();
}

class _ItemControlCardState extends State<ItemControlCard> {
  late double _quantity;
  late bool _showQuantityController;

  @override
  void initState() {
    super.initState();
    _quantity = widget.qty;
    _showQuantityController = widget.isSelected;
  }

  @override
  void didUpdateWidget(covariant ItemControlCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // whenever the parent flips resetToggle, re-sync to the new props:
    if (widget.resetToggle != oldWidget.resetToggle) {
      setState(() {
        _quantity = widget.qty;
        _showQuantityController = widget.isSelected;
      });
    }
  }

  void _increment() {
    setState(() {
      _quantity++;
      if (!_showQuantityController) _showQuantityController = true;
    });
    widget.onQuantityChanged?.call(_quantity);
  }

  void _decrement() {
    if (_quantity > 0) {
      setState(() => _quantity--);
      widget.onQuantityChanged?.call(_quantity);
      if (_quantity == 0) {
        setState(() => _showQuantityController = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedPrice = formatCurrency(widget.price);
    final like = widget.like;
    // 1) 계약(virtual=N & open=N) → 2) 가상(virtual=Y) → 3) 공개(open=Y)
    late final String badgeLabel;
    late final Color badgeColor;

    switch (widget.supplyType) {
      case 'C':
        badgeLabel = '견적'; // 계약 업체
        badgeColor = Colors.blue;
        break;
      case 'O':
        badgeLabel = '일반'; // 공개 업체
        badgeColor = Colors.green;
        break;
      default:
        badgeLabel = ''; // 그 외 (-1 등)
        badgeColor = Colors.transparent;
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: Card(
        color: Colors.white,
        elevation: 1.3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CachedNetworkImage(
                      imageUrl: widget.image,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.broken_image),
                      ),
                    ),
                  ),
                  if (widget.onLikeChanged != null)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: LikeButton(
                        like: like,
                        onChanged: widget.onLikeChanged,
                      ),
                    ),

                  // 기존 + 버튼
                  if (!_showQuantityController)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: IconButton.filled(
                        onPressed: _increment,
                        icon: const Icon(Icons.add, color: Colors.white),
                        tooltip: 'Add',
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all(
                            Colors.green,
                          ),
                          shape: WidgetStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          padding: WidgetStateProperty.all(
                            const EdgeInsets.all(4),
                          ),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),

                  // QuantityController 사용
                  if (_showQuantityController)
                    Positioned(
                      bottom: 8,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: QuantityController(
                          quantity: _quantity.toInt(),
                          onIncrement: _increment,
                          onDecrement: _decrement,
                          minWidth: 160,
                        ),
                      ),
                    ),

                  Positioned(
                    left: 8,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        badgeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.industNm,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.itemNm,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.mnfct,
                        style: const TextStyle(
                          fontWeight: FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$formattedPrice원',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LikeButton extends StatelessWidget {
  final String? like;
  final ValueChanged<String>? onChanged;
  const LikeButton({super.key, this.like = 'N', this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (onChanged != null) {
          final newValue = like == 'Y' ? 'N' : 'Y';
          onChanged!.call(newValue);
        }
      },
      child: like == 'Y'
          ? const Icon(Icons.favorite, size: 25, color: Colors.red)
          : const Icon(Icons.favorite_border, size: 25, color: Colors.white),
    );
  }
}

class QuantityController extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final double minWidth;
  final double? height;

  const QuantityController({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.minWidth = 140,
    this.height = 40,
  });

  Widget _actionButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Icon(icon, size: 20, color: Colors.black54),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      constraints: BoxConstraints(minWidth: minWidth),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _actionButton(Icons.remove, onDecrement),
          Text(
            '$quantity',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black54,
              fontSize: 16,
            ),
          ),
          _actionButton(Icons.add, onIncrement),
        ],
      ),
    );
  }
}

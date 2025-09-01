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
  });

  @override
  State<ItemControlCard> createState() => ItemControlCardState();
}

class ItemControlCardState extends State<ItemControlCard> {
  late ValueNotifier<double> _qtyNotifier;
  late bool _showQuantityController;
  late TextEditingController _textController;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _qtyNotifier = ValueNotifier(widget.qty);
    _showQuantityController = widget.isSelected;
    _textController = TextEditingController(
      text: widget.qty.toInt().toString(),
    );
    _focusNode = FocusNode();

    // 변경 이벤트 리스너 등록
    _qtyNotifier.addListener(_onQtyChanged);

    // 포커스에 벗어날 때 유효성 검사
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        _validateAndUpdateQuantity();
      }
    });
  }

  @override
  void dispose() {
    _qtyNotifier.removeListener(_onQtyChanged);
    _qtyNotifier.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQtyChanged() {
    // qty가 변경될 때마다 실행
    widget.onQuantityChanged?.call(_qtyNotifier.value);

    // TextField 동기화
    _textController.text = _qtyNotifier.value.toInt().toString();

    if (_qtyNotifier.value == 0) {
      setState(() => _showQuantityController = false);
    }
  }

  void _validateAndUpdateQuantity() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      _updateQuantity(0);
      return;
    }

    final quantity = double.tryParse(text);
    if (quantity == null || quantity < 0) {
      // 잘못된 입력 시 현재 값으로 복원
      _textController.text = _qtyNotifier.value.toInt().toString();
      return;
    }

    // 유효한 값이면 업데이트
    if (quantity != _qtyNotifier.value) {
      _updateQuantity(quantity);
    }
  }

  // 부모에서 호출할 수 있는 완전 리셋 메서드 (0으로 초기화)
  void resetQuantity() {
    setState(() {
      _qtyNotifier.value = 0;
      _showQuantityController = false;
      _textController.text = '0';
      _focusNode.unfocus();
    });
  }

  void _updateQuantity(double newQty) {
    setState(() {
      _qtyNotifier.value = newQty;
      if (newQty > 0 && !_showQuantityController) {
        _showQuantityController = true;
      }
    });
  }

  void _increment() {
    double baseValue;

    // TextField에 포커스가 있으면 현재 입력된 텍스트를 기준으로 처리
    if (_focusNode.hasFocus) {
      final text = _textController.text.trim();
      baseValue = double.tryParse(text) ?? _qtyNotifier.value;
    } else {
      baseValue = _qtyNotifier.value;
    }

    _updateQuantity(baseValue + 1);
  }

  void _decrement() {
    double baseValue;

    // TextField에 포커스가 있으면 현재 입력된 텍스트를 기준으로 처리
    if (_focusNode.hasFocus) {
      final text = _textController.text.trim();
      baseValue = double.tryParse(text) ?? _qtyNotifier.value;
    } else {
      baseValue = _qtyNotifier.value;
    }

    if (baseValue > 0) {
      _updateQuantity(baseValue - 1);
    }
  }

  // QuantityController를 위젯 메서드로 구현
  Widget _buildQuantityController() {
    return Container(
      height: 40,
      constraints: const BoxConstraints(minWidth: 160),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildActionButton(Icons.remove, _decrement),
          Expanded(
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black54,
                fontSize: 16,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              onSubmitted: (value) {
                _validateAndUpdateQuantity();
                _focusNode.unfocus();
              },
            ),
          ),
          _buildActionButton(Icons.add, _increment),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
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
    final formattedPrice = formatCurrency(widget.price);
    final like = widget.like;
    // 1) 계약(virtual=N & open=N) → 2) 가상(virtual=Y) → 3) 공개(open=Y)
    late final String badgeLabel;
    late final Color badgeColor;

    switch (widget.supplyType) {
      case 'C':
        badgeLabel = '할인'; // 계약 업체
        badgeColor = Colors.blue;
        break;
      case 'O':
        badgeLabel = '정가'; // 공개 업체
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

                  // QuantityController를 위젯 메서드로 사용
                  if (_showQuantityController)
                    Positioned(
                      bottom: 8,
                      left: 0,
                      right: 0,
                      child: Center(child: _buildQuantityController()),
                    ),

                  if (widget.supplyType != 'O')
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

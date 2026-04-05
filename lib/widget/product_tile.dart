import 'package:flutter/material.dart';
import '../model/product_model.dart';
import 'package:intl/intl.dart';


class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductTile({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    //Format cho don vi tien te viet nam
    final vnCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'vnd');
    //The cho cac san pham
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(12),
        //1, Icon dai dien (Co the thay doi theo loai linh kien)
        leading: CircleAvatar(
          child: Icon(
            IconData(product.iconCode, fontFamily:'MaterialIcons'),
          ),
        ),
        //2.ten linh kien
        title: Text(
          product.name,
          style: Theme.of(context).textTheme.bodyLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        //Thong tin phu(S/N va ten hang)
        subtitle: Padding(
          padding: EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('S/N: ${product.serialNumber}', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(
                'Hãng: ${product.brandName ?? 'Không rõ'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          )
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                 Text(
                  vnCurrency.format(product.price),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'SL: ${product.quantity}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 25, color: Colors.grey),
          ]
        )
      ),
    );
  }

}
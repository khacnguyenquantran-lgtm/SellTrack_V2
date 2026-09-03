import 'package:flutter/material.dart';

import '../../services/home/home_kpi_model.dart';

class UnsoldSkuScreen extends StatelessWidget {
  final List<UnsoldSkuModel> items;
  const UnsoldSkuScreen({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      appBar: AppBar(
        title: const Text('Danh mục chưa phát sinh'),
        backgroundColor: const Color(0xff1565C0),
        foregroundColor: Colors.white,
      ),
      body: items.isEmpty
          ? const Center(child: Text('Không còn SKU chưa phát sinh'))
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16,16,16,8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Text('${items.length} SKU chưa phát sinh trong 30 ngày', style: const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16,4,16,20),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height:8),
                    itemBuilder: (context,index) {
                      final item=items[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14)),
                        child: Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                          Container(width:34,height:34,alignment:Alignment.center,decoration:BoxDecoration(color:Colors.pink.withValues(alpha:0.08),borderRadius:BorderRadius.circular(10)),child:Text('${index+1}',style:const TextStyle(color:Colors.pink,fontWeight:FontWeight.bold))),
                          const SizedBox(width:12),
                          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                            Text(item.productName.isNotEmpty?item.productName:'SKU chưa có tên',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:14)),
                            const SizedBox(height:4),
                            Text('Barcode: ${item.barcode}',style:TextStyle(color:Colors.grey.shade700,fontSize:12)),
                            if(item.skuCode.isNotEmpty) Text('SKU: ${item.skuCode}',style:TextStyle(color:Colors.grey.shade600,fontSize:12)),
                          ])),
                          const SizedBox(width:8),
                          Text('Tồn ${item.openingQty}',style:TextStyle(color:Colors.grey.shade700,fontSize:11,fontWeight:FontWeight.w600)),
                        ]),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

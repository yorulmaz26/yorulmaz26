// GEÇİCİ İSKELET: özellik uygulaması bu dosyayı değiştirecek.
import 'package:material_ui/material_ui.dart';

class WardrobeScreen extends StatelessWidget {
  const WardrobeScreen({super.key});
  
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class GarmentAddScreen extends StatelessWidget {
  const GarmentAddScreen({super.key, this.fromShoppingId, this.categoryId});
  final String? fromShoppingId; final String? categoryId;
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class BatchAddScreen extends StatelessWidget {
  const BatchAddScreen({super.key});
  
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class GarmentDetailScreen extends StatelessWidget {
  const GarmentDetailScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class GarmentEditScreen extends StatelessWidget {
  const GarmentEditScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class WardrobeFilterScreen extends StatelessWidget {
  const WardrobeFilterScreen({super.key});
  
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class CareBasicScreen extends StatelessWidget {
  const CareBasicScreen({super.key});
  
  @override
  Widget build(BuildContext context) => const Placeholder();
}

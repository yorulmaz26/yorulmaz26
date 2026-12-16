// GEÇİCİ İSKELET: özellik uygulaması bu dosyayı değiştirecek.
import 'package:material_ui/material_ui.dart';

class OutfitsScreen extends StatelessWidget {
  const OutfitsScreen({super.key});
  
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class OutfitEditorScreen extends StatelessWidget {
  const OutfitEditorScreen({super.key, this.id, this.copyFromId, this.withGarmentId});
  final String? id; final String? copyFromId; final String? withGarmentId;
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class OutfitDetailScreen extends StatelessWidget {
  const OutfitDetailScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class SuggestBasicScreen extends StatelessWidget {
  const SuggestBasicScreen({super.key, this.anchorGarmentId});
  final String? anchorGarmentId;
  @override
  Widget build(BuildContext context) => const Placeholder();
}

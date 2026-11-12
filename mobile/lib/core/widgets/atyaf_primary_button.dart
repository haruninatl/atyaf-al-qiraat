import 'package:material_ui/material_ui.dart';

class AtyafPrimaryButton extends StatelessWidget {
  const AtyafPrimaryButton({required this.label, required this.onPressed, super.key});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text(label), const SizedBox(width: 10), const Icon(Icons.arrow_forward_rounded, size: 19)],
          ),
        ),
      );
}

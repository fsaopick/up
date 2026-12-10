import 'package:flutter/widgets.dart';

class RoleAction extends StatelessWidget {
  final bool allowed;
  final Widget child;
  const RoleAction({super.key, required this.allowed, required this.child});
  @override
  Widget build(BuildContext context) =>
      allowed ? child : const SizedBox.shrink();
}

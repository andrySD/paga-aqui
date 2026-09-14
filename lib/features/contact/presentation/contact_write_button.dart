import 'package:flutter/material.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/features/contact/presentation/contact_message_sheet.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

class ContactWriteButton extends StatelessWidget {
  const ContactWriteButton({required this.source, this.repository, super.key});

  final ContactMessageSource source;
  final ContactMessageRepository? repository;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final accent = colors.inputFocusedBorder;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        key: Key('contact-write-${source.name}'),
        onPressed: () => ContactMessageSheet.show(
          context,
          source: source,
          repository: repository,
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          side: BorderSide(color: accent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          minimumSize: const Size(double.infinity, 40),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                context.l10n.contactMessageWriteToUs,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            ExcludeSemantics(
              child: AppSvgIcon(
                key: const Key('contact-write-trailing-icon'),
                asset: Assets.icons.contactUs,
                color: accent,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

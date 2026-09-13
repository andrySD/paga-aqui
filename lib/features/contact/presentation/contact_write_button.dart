import 'package:flutter/material.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/contact/presentation/contact_message_sheet.dart';

class ContactWriteButton extends StatelessWidget {
  const ContactWriteButton({required this.source, this.repository, super.key});

  final ContactMessageSource source;
  final ContactMessageRepository? repository;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      key: Key('contact-write-${source.name}'),
      onPressed: () => ContactMessageSheet.show(
        context,
        source: source,
        repository: repository,
      ),
      child: Text(context.l10n.contactMessageWriteToUs),
    );
  }
}

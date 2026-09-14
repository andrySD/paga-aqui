import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/features/contact/contact_message_validation.dart';

part 'contact_message_bloc.freezed.dart';
part 'contact_message_event.dart';
part 'contact_message_state.dart';

class ContactMessageBloc
    extends Bloc<ContactMessageEvent, ContactMessageState> {
  ContactMessageBloc({
    required ContactMessageRepository repository,
    required ContactMessageSource source,
  }) : _repository = repository,
       _source = source,
       super(const ContactMessageState()) {
    on<_ContactMessageEventMessageChanged>(_onMessageChanged);
    on<_ContactMessageEventPhoneChanged>(_onPhoneChanged);
    on<_ContactMessageEventEmailChanged>(_onEmailChanged);
    on<_ContactMessageEventSubmitted>(_onSubmitted);
    on<_ContactMessageEventFailureHandled>(_onFailureHandled);
  }

  final ContactMessageRepository _repository;
  final ContactMessageSource _source;

  void _onMessageChanged(
    _ContactMessageEventMessageChanged event,
    Emitter<ContactMessageState> emit,
  ) {
    emit(
      state.copyWith(message: event.value, errorCode: null, didSucceed: false),
    );
  }

  void _onPhoneChanged(
    _ContactMessageEventPhoneChanged event,
    Emitter<ContactMessageState> emit,
  ) {
    emit(
      state.copyWith(
        phone: event.value,
        phoneInvalid: false,
        errorCode: null,
        didSucceed: false,
      ),
    );
  }

  void _onEmailChanged(
    _ContactMessageEventEmailChanged event,
    Emitter<ContactMessageState> emit,
  ) {
    emit(
      state.copyWith(
        email: event.value,
        emailInvalid: false,
        errorCode: null,
        didSucceed: false,
      ),
    );
  }

  Future<void> _onSubmitted(
    _ContactMessageEventSubmitted event,
    Emitter<ContactMessageState> emit,
  ) async {
    if (!state.canSubmit) return;

    final emailInvalid = !isOptionalContactEmailValid(state.email);
    final phoneInvalid = !isOptionalContactPhoneValid(state.phone);
    if (emailInvalid || phoneInvalid) {
      emit(
        state.copyWith(
          isSubmitting: false,
          emailInvalid: emailInvalid,
          phoneInvalid: phoneInvalid,
          errorCode: null,
          didSucceed: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        emailInvalid: false,
        phoneInvalid: false,
        errorCode: null,
        didSucceed: false,
      ),
    );
    try {
      await _repository.submit(
        message: state.message,
        phone: state.phone,
        email: state.email,
        source: _source,
      );
      if (isClosed) return;
      emit(state.copyWith(isSubmitting: false, didSucceed: true));
    } on AppError catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isSubmitting: false, errorCode: error.code));
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          errorCode: appErrorFromObject(error).code,
        ),
      );
    }
  }

  void _onFailureHandled(
    _ContactMessageEventFailureHandled event,
    Emitter<ContactMessageState> emit,
  ) {
    if (state.errorCode == null) return;
    emit(state.copyWith(errorCode: null));
  }
}

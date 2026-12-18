import 'package:contact_manager/domain/entity/contact.dart';

class ContactState {
  final List<Contact> contacts;
  final bool isLoading;
  final bool hasMore;
  final int skip;
  final String? error;

  const ContactState({
    this.contacts = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.skip = 0,
    this.error,
  });
  ContactState copyWith({
    List<Contact>? contacts,
    bool? isLoading,
    bool? hasMore,
    int? skip,
    String? error,
    bool clearError = false,
  }) {
    return ContactState(
      contacts: contacts ?? this.contacts,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      skip: skip ?? this.skip,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

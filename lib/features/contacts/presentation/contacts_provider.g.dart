// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contacts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$contactRepositoryHash() => r'f23fb77a32c1820482164c86bfe3ccb65ce6475a';

/// See also [contactRepository].
@ProviderFor(contactRepository)
final contactRepositoryProvider =
    AutoDisposeProvider<ContactRepository>.internal(
      contactRepository,
      name: r'contactRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$contactRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ContactRepositoryRef = AutoDisposeProviderRef<ContactRepository>;
String _$contactsHash() => r'5a967e2437b3adf57334a32fd9621581c4b93add';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [contacts].
@ProviderFor(contacts)
const contactsProvider = ContactsFamily();

/// See also [contacts].
class ContactsFamily extends Family<AsyncValue<List<Contact>>> {
  /// See also [contacts].
  const ContactsFamily();

  /// See also [contacts].
  ContactsProvider call({String? query}) {
    return ContactsProvider(query: query);
  }

  @override
  ContactsProvider getProviderOverride(covariant ContactsProvider provider) {
    return call(query: provider.query);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'contactsProvider';
}

/// See also [contacts].
class ContactsProvider extends AutoDisposeFutureProvider<List<Contact>> {
  /// See also [contacts].
  ContactsProvider({String? query})
    : this._internal(
        (ref) => contacts(ref as ContactsRef, query: query),
        from: contactsProvider,
        name: r'contactsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$contactsHash,
        dependencies: ContactsFamily._dependencies,
        allTransitiveDependencies: ContactsFamily._allTransitiveDependencies,
        query: query,
      );

  ContactsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String? query;

  @override
  Override overrideWith(
    FutureOr<List<Contact>> Function(ContactsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ContactsProvider._internal(
        (ref) => create(ref as ContactsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Contact>> createElement() {
    return _ContactsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ContactsProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ContactsRef on AutoDisposeFutureProviderRef<List<Contact>> {
  /// The parameter `query` of this provider.
  String? get query;
}

class _ContactsProviderElement
    extends AutoDisposeFutureProviderElement<List<Contact>>
    with ContactsRef {
  _ContactsProviderElement(super.provider);

  @override
  String? get query => (origin as ContactsProvider).query;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package

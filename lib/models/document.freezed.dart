// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

StoredDocument _$StoredDocumentFromJson(Map<String, dynamic> json) {
  return _StoredDocument.fromJson(json);
}

/// @nodoc
mixin _$StoredDocument {
  String get id => throw _privateConstructorUsedError;

  /// What the user sees: the file's original name when they attached it.
  String get name => throw _privateConstructorUsedError;
  DocumentType get type => throw _privateConstructorUsedError;

  /// The file's name inside the app's own documents directory, never an
  /// absolute path — see `DocumentStore` for why the container path is
  /// resolved fresh at launch instead of being stored.
  String get storedFileName => throw _privateConstructorUsedError;
  DateTime get uploadedAt => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  DateTime? get eventDate => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;

  /// Serializes this StoredDocument to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StoredDocument
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoredDocumentCopyWith<StoredDocument> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoredDocumentCopyWith<$Res> {
  factory $StoredDocumentCopyWith(
    StoredDocument value,
    $Res Function(StoredDocument) then,
  ) = _$StoredDocumentCopyWithImpl<$Res, StoredDocument>;
  @useResult
  $Res call({
    String id,
    String name,
    DocumentType type,
    String storedFileName,
    DateTime uploadedAt,
    String? notes,
    DateTime? eventDate,
    List<String> tags,
  });
}

/// @nodoc
class _$StoredDocumentCopyWithImpl<$Res, $Val extends StoredDocument>
    implements $StoredDocumentCopyWith<$Res> {
  _$StoredDocumentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoredDocument
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? storedFileName = null,
    Object? uploadedAt = null,
    Object? notes = freezed,
    Object? eventDate = freezed,
    Object? tags = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as DocumentType,
            storedFileName: null == storedFileName
                ? _value.storedFileName
                : storedFileName // ignore: cast_nullable_to_non_nullable
                      as String,
            uploadedAt: null == uploadedAt
                ? _value.uploadedAt
                : uploadedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            eventDate: freezed == eventDate
                ? _value.eventDate
                : eventDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            tags: null == tags
                ? _value.tags
                : tags // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StoredDocumentImplCopyWith<$Res>
    implements $StoredDocumentCopyWith<$Res> {
  factory _$$StoredDocumentImplCopyWith(
    _$StoredDocumentImpl value,
    $Res Function(_$StoredDocumentImpl) then,
  ) = __$$StoredDocumentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    DocumentType type,
    String storedFileName,
    DateTime uploadedAt,
    String? notes,
    DateTime? eventDate,
    List<String> tags,
  });
}

/// @nodoc
class __$$StoredDocumentImplCopyWithImpl<$Res>
    extends _$StoredDocumentCopyWithImpl<$Res, _$StoredDocumentImpl>
    implements _$$StoredDocumentImplCopyWith<$Res> {
  __$$StoredDocumentImplCopyWithImpl(
    _$StoredDocumentImpl _value,
    $Res Function(_$StoredDocumentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoredDocument
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? storedFileName = null,
    Object? uploadedAt = null,
    Object? notes = freezed,
    Object? eventDate = freezed,
    Object? tags = null,
  }) {
    return _then(
      _$StoredDocumentImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as DocumentType,
        storedFileName: null == storedFileName
            ? _value.storedFileName
            : storedFileName // ignore: cast_nullable_to_non_nullable
                  as String,
        uploadedAt: null == uploadedAt
            ? _value.uploadedAt
            : uploadedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        eventDate: freezed == eventDate
            ? _value.eventDate
            : eventDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        tags: null == tags
            ? _value._tags
            : tags // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$StoredDocumentImpl implements _StoredDocument {
  const _$StoredDocumentImpl({
    required this.id,
    required this.name,
    required this.type,
    required this.storedFileName,
    required this.uploadedAt,
    this.notes,
    this.eventDate,
    final List<String> tags = const [],
  }) : _tags = tags;

  factory _$StoredDocumentImpl.fromJson(Map<String, dynamic> json) =>
      _$$StoredDocumentImplFromJson(json);

  @override
  final String id;

  /// What the user sees: the file's original name when they attached it.
  @override
  final String name;
  @override
  final DocumentType type;

  /// The file's name inside the app's own documents directory, never an
  /// absolute path — see `DocumentStore` for why the container path is
  /// resolved fresh at launch instead of being stored.
  @override
  final String storedFileName;
  @override
  final DateTime uploadedAt;
  @override
  final String? notes;
  @override
  final DateTime? eventDate;
  final List<String> _tags;
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  String toString() {
    return 'StoredDocument(id: $id, name: $name, type: $type, storedFileName: $storedFileName, uploadedAt: $uploadedAt, notes: $notes, eventDate: $eventDate, tags: $tags)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoredDocumentImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.storedFileName, storedFileName) ||
                other.storedFileName == storedFileName) &&
            (identical(other.uploadedAt, uploadedAt) ||
                other.uploadedAt == uploadedAt) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.eventDate, eventDate) ||
                other.eventDate == eventDate) &&
            const DeepCollectionEquality().equals(other._tags, _tags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    type,
    storedFileName,
    uploadedAt,
    notes,
    eventDate,
    const DeepCollectionEquality().hash(_tags),
  );

  /// Create a copy of StoredDocument
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoredDocumentImplCopyWith<_$StoredDocumentImpl> get copyWith =>
      __$$StoredDocumentImplCopyWithImpl<_$StoredDocumentImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$StoredDocumentImplToJson(this);
  }
}

abstract class _StoredDocument implements StoredDocument {
  const factory _StoredDocument({
    required final String id,
    required final String name,
    required final DocumentType type,
    required final String storedFileName,
    required final DateTime uploadedAt,
    final String? notes,
    final DateTime? eventDate,
    final List<String> tags,
  }) = _$StoredDocumentImpl;

  factory _StoredDocument.fromJson(Map<String, dynamic> json) =
      _$StoredDocumentImpl.fromJson;

  @override
  String get id;

  /// What the user sees: the file's original name when they attached it.
  @override
  String get name;
  @override
  DocumentType get type;

  /// The file's name inside the app's own documents directory, never an
  /// absolute path — see `DocumentStore` for why the container path is
  /// resolved fresh at launch instead of being stored.
  @override
  String get storedFileName;
  @override
  DateTime get uploadedAt;
  @override
  String? get notes;
  @override
  DateTime? get eventDate;
  @override
  List<String> get tags;

  /// Create a copy of StoredDocument
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoredDocumentImplCopyWith<_$StoredDocumentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

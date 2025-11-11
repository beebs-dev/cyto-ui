// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alignment_types.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AlignmentSequence {
  String get id;
  int get start;
  int get end;
  int get offset;
  String get data;

  /// Create a copy of AlignmentSequence
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AlignmentSequenceCopyWith<AlignmentSequence> get copyWith =>
      _$AlignmentSequenceCopyWithImpl<AlignmentSequence>(
          this as AlignmentSequence, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AlignmentSequence &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.start, start) || other.start == start) &&
            (identical(other.end, end) || other.end == end) &&
            (identical(other.offset, offset) || other.offset == offset) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, start, end, offset, data);

  @override
  String toString() {
    return 'AlignmentSequence(id: $id, start: $start, end: $end, offset: $offset, data: $data)';
  }
}

/// @nodoc
abstract mixin class $AlignmentSequenceCopyWith<$Res> {
  factory $AlignmentSequenceCopyWith(
          AlignmentSequence value, $Res Function(AlignmentSequence) _then) =
      _$AlignmentSequenceCopyWithImpl;
  @useResult
  $Res call({String id, int start, int end, int offset, String data});
}

/// @nodoc
class _$AlignmentSequenceCopyWithImpl<$Res>
    implements $AlignmentSequenceCopyWith<$Res> {
  _$AlignmentSequenceCopyWithImpl(this._self, this._then);

  final AlignmentSequence _self;
  final $Res Function(AlignmentSequence) _then;

  /// Create a copy of AlignmentSequence
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? start = null,
    Object? end = null,
    Object? offset = null,
    Object? data = null,
  }) {
    return _then(AlignmentSequence(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      start: null == start
          ? _self.start
          : start // ignore: cast_nullable_to_non_nullable
              as int,
      end: null == end
          ? _self.end
          : end // ignore: cast_nullable_to_non_nullable
              as int,
      offset: null == offset
          ? _self.offset
          : offset // ignore: cast_nullable_to_non_nullable
              as int,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [AlignmentSequence].
extension AlignmentSequencePatterns on AlignmentSequence {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        return null;
    }
  }
}

/// @nodoc
mixin _$AlignmentResult {
  AlignmentSequence get a;
  AlignmentSequence get b;
  int get identity;
  int get similarity;
  int get gaps;
  double get score;
  String get data;
  int get dataOffset;
  bool get forward;

  /// Create a copy of AlignmentResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AlignmentResultCopyWith<AlignmentResult> get copyWith =>
      _$AlignmentResultCopyWithImpl<AlignmentResult>(
          this as AlignmentResult, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AlignmentResult &&
            (identical(other.a, a) || other.a == a) &&
            (identical(other.b, b) || other.b == b) &&
            (identical(other.identity, identity) ||
                other.identity == identity) &&
            (identical(other.similarity, similarity) ||
                other.similarity == similarity) &&
            (identical(other.gaps, gaps) || other.gaps == gaps) &&
            (identical(other.score, score) || other.score == score) &&
            (identical(other.data, data) || other.data == data) &&
            (identical(other.dataOffset, dataOffset) ||
                other.dataOffset == dataOffset) &&
            (identical(other.forward, forward) || other.forward == forward));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, a, b, identity, similarity, gaps,
      score, data, dataOffset, forward);

  @override
  String toString() {
    return 'AlignmentResult(a: $a, b: $b, identity: $identity, similarity: $similarity, gaps: $gaps, score: $score, data: $data, dataOffset: $dataOffset, forward: $forward)';
  }
}

/// @nodoc
abstract mixin class $AlignmentResultCopyWith<$Res> {
  factory $AlignmentResultCopyWith(
          AlignmentResult value, $Res Function(AlignmentResult) _then) =
      _$AlignmentResultCopyWithImpl;
  @useResult
  $Res call(
      {AlignmentSequence a,
      AlignmentSequence b,
      int identity,
      int similarity,
      int gaps,
      double score,
      String data,
      int dataOffset,
      bool forward});
}

/// @nodoc
class _$AlignmentResultCopyWithImpl<$Res>
    implements $AlignmentResultCopyWith<$Res> {
  _$AlignmentResultCopyWithImpl(this._self, this._then);

  final AlignmentResult _self;
  final $Res Function(AlignmentResult) _then;

  /// Create a copy of AlignmentResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? a = null,
    Object? b = null,
    Object? identity = null,
    Object? similarity = null,
    Object? gaps = null,
    Object? score = null,
    Object? data = null,
    Object? dataOffset = null,
    Object? forward = null,
  }) {
    return _then(AlignmentResult(
      a: null == a
          ? _self.a
          : a // ignore: cast_nullable_to_non_nullable
              as AlignmentSequence,
      b: null == b
          ? _self.b
          : b // ignore: cast_nullable_to_non_nullable
              as AlignmentSequence,
      identity: null == identity
          ? _self.identity
          : identity // ignore: cast_nullable_to_non_nullable
              as int,
      similarity: null == similarity
          ? _self.similarity
          : similarity // ignore: cast_nullable_to_non_nullable
              as int,
      gaps: null == gaps
          ? _self.gaps
          : gaps // ignore: cast_nullable_to_non_nullable
              as int,
      score: null == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as String,
      dataOffset: null == dataOffset
          ? _self.dataOffset
          : dataOffset // ignore: cast_nullable_to_non_nullable
              as int,
      forward: null == forward
          ? _self.forward
          : forward // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [AlignmentResult].
extension AlignmentResultPatterns on AlignmentResult {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        return null;
    }
  }
}

/// @nodoc
mixin _$NeedleResult {
  Map<String, Map<String, AlignmentResult>> get alignments;
  String? get stdout;
  String? get stderr;

  /// Create a copy of NeedleResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NeedleResultCopyWith<NeedleResult> get copyWith =>
      _$NeedleResultCopyWithImpl<NeedleResult>(
          this as NeedleResult, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NeedleResult &&
            const DeepCollectionEquality()
                .equals(other.alignments, alignments) &&
            (identical(other.stdout, stdout) || other.stdout == stdout) &&
            (identical(other.stderr, stderr) || other.stderr == stderr));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(alignments), stdout, stderr);

  @override
  String toString() {
    return 'NeedleResult(alignments: $alignments, stdout: $stdout, stderr: $stderr)';
  }
}

/// @nodoc
abstract mixin class $NeedleResultCopyWith<$Res> {
  factory $NeedleResultCopyWith(
          NeedleResult value, $Res Function(NeedleResult) _then) =
      _$NeedleResultCopyWithImpl;
  @useResult
  $Res call(
      {Map<String, Map<String, AlignmentResult>> alignments,
      String? stdout,
      String? stderr});
}

/// @nodoc
class _$NeedleResultCopyWithImpl<$Res> implements $NeedleResultCopyWith<$Res> {
  _$NeedleResultCopyWithImpl(this._self, this._then);

  final NeedleResult _self;
  final $Res Function(NeedleResult) _then;

  /// Create a copy of NeedleResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? alignments = null,
    Object? stdout = freezed,
    Object? stderr = freezed,
  }) {
    return _then(NeedleResult(
      alignments: null == alignments
          ? _self.alignments
          : alignments // ignore: cast_nullable_to_non_nullable
              as Map<String, Map<String, AlignmentResult>>,
      stdout: freezed == stdout
          ? _self.stdout
          : stdout // ignore: cast_nullable_to_non_nullable
              as String?,
      stderr: freezed == stderr
          ? _self.stderr
          : stderr // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [NeedleResult].
extension NeedleResultPatterns on NeedleResult {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        return null;
    }
  }
}

/// @nodoc
mixin _$NeedleOutput {
  List<String> get args;
  List<NeedleResult>? get forward;
  List<NeedleResult>? get backward;

  /// Create a copy of NeedleOutput
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NeedleOutputCopyWith<NeedleOutput> get copyWith =>
      _$NeedleOutputCopyWithImpl<NeedleOutput>(
          this as NeedleOutput, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NeedleOutput &&
            const DeepCollectionEquality().equals(other.args, args) &&
            const DeepCollectionEquality().equals(other.forward, forward) &&
            const DeepCollectionEquality().equals(other.backward, backward));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(args),
      const DeepCollectionEquality().hash(forward),
      const DeepCollectionEquality().hash(backward));

  @override
  String toString() {
    return 'NeedleOutput(args: $args, forward: $forward, backward: $backward)';
  }
}

/// @nodoc
abstract mixin class $NeedleOutputCopyWith<$Res> {
  factory $NeedleOutputCopyWith(
          NeedleOutput value, $Res Function(NeedleOutput) _then) =
      _$NeedleOutputCopyWithImpl;
  @useResult
  $Res call(
      {List<String> args,
      List<NeedleResult>? forward,
      List<NeedleResult>? backward});
}

/// @nodoc
class _$NeedleOutputCopyWithImpl<$Res> implements $NeedleOutputCopyWith<$Res> {
  _$NeedleOutputCopyWithImpl(this._self, this._then);

  final NeedleOutput _self;
  final $Res Function(NeedleOutput) _then;

  /// Create a copy of NeedleOutput
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? args = null,
    Object? forward = freezed,
    Object? backward = freezed,
  }) {
    return _then(NeedleOutput(
      args: null == args
          ? _self.args
          : args // ignore: cast_nullable_to_non_nullable
              as List<String>,
      forward: freezed == forward
          ? _self.forward
          : forward // ignore: cast_nullable_to_non_nullable
              as List<NeedleResult>?,
      backward: freezed == backward
          ? _self.backward
          : backward // ignore: cast_nullable_to_non_nullable
              as List<NeedleResult>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [NeedleOutput].
extension NeedleOutputPatterns on NeedleOutput {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>() {
    final _that = this;
    switch (_that) {
      case _:
        return null;
    }
  }
}

// dart format on

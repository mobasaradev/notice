// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesState {

 List<Notice> get items; NoticeFilter get filter;/// The card that is currently open (only one at a time).
 String? get expandedId;/// Ids with a save in flight. Used to ignore double taps.
 Set<String> get pendingIds;/// Ids that stay on screen in the Unread filter after being read, so a
/// card does not vanish under the user's finger.
 Set<String> get stickyIds; bool get isMarkingAll; NoticeEvent? get event;
/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesStateCopyWith<NoticesState> get copyWith => _$NoticesStateCopyWithImpl<NoticesState>(this as NoticesState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesState&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId)&&const DeepCollectionEquality().equals(other.pendingIds, pendingIds)&&const DeepCollectionEquality().equals(other.stickyIds, stickyIds)&&(identical(other.isMarkingAll, isMarkingAll) || other.isMarkingAll == isMarkingAll)&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),filter,expandedId,const DeepCollectionEquality().hash(pendingIds),const DeepCollectionEquality().hash(stickyIds),isMarkingAll,event);

@override
String toString() {
  return 'NoticesState(items: $items, filter: $filter, expandedId: $expandedId, pendingIds: $pendingIds, stickyIds: $stickyIds, isMarkingAll: $isMarkingAll, event: $event)';
}


}

/// @nodoc
abstract mixin class $NoticesStateCopyWith<$Res>  {
  factory $NoticesStateCopyWith(NoticesState value, $Res Function(NoticesState) _then) = _$NoticesStateCopyWithImpl;
@useResult
$Res call({
 List<Notice> items, NoticeFilter filter, String? expandedId, Set<String> pendingIds, Set<String> stickyIds, bool isMarkingAll, NoticeEvent? event
});




}
/// @nodoc
class _$NoticesStateCopyWithImpl<$Res>
    implements $NoticesStateCopyWith<$Res> {
  _$NoticesStateCopyWithImpl(this._self, this._then);

  final NoticesState _self;
  final $Res Function(NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? filter = null,Object? expandedId = freezed,Object? pendingIds = null,Object? stickyIds = null,Object? isMarkingAll = null,Object? event = freezed,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Notice>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,pendingIds: null == pendingIds ? _self.pendingIds : pendingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,stickyIds: null == stickyIds ? _self.stickyIds : stickyIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isMarkingAll: null == isMarkingAll ? _self.isMarkingAll : isMarkingAll // ignore: cast_nullable_to_non_nullable
as bool,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as NoticeEvent?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesState].
extension NoticesStatePatterns on NoticesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesState():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Notice> items,  NoticeFilter filter,  String? expandedId,  Set<String> pendingIds,  Set<String> stickyIds,  bool isMarkingAll,  NoticeEvent? event)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.items,_that.filter,_that.expandedId,_that.pendingIds,_that.stickyIds,_that.isMarkingAll,_that.event);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Notice> items,  NoticeFilter filter,  String? expandedId,  Set<String> pendingIds,  Set<String> stickyIds,  bool isMarkingAll,  NoticeEvent? event)  $default,) {final _that = this;
switch (_that) {
case _NoticesState():
return $default(_that.items,_that.filter,_that.expandedId,_that.pendingIds,_that.stickyIds,_that.isMarkingAll,_that.event);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Notice> items,  NoticeFilter filter,  String? expandedId,  Set<String> pendingIds,  Set<String> stickyIds,  bool isMarkingAll,  NoticeEvent? event)?  $default,) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.items,_that.filter,_that.expandedId,_that.pendingIds,_that.stickyIds,_that.isMarkingAll,_that.event);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesState extends NoticesState {
  const _NoticesState({required final  List<Notice> items, this.filter = NoticeFilter.all, this.expandedId, final  Set<String> pendingIds = const <String>{}, final  Set<String> stickyIds = const <String>{}, this.isMarkingAll = false, this.event}): _items = items,_pendingIds = pendingIds,_stickyIds = stickyIds,super._();
  

 final  List<Notice> _items;
@override List<Notice> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  NoticeFilter filter;
/// The card that is currently open (only one at a time).
@override final  String? expandedId;
/// Ids with a save in flight. Used to ignore double taps.
 final  Set<String> _pendingIds;
/// Ids with a save in flight. Used to ignore double taps.
@override@JsonKey() Set<String> get pendingIds {
  if (_pendingIds is EqualUnmodifiableSetView) return _pendingIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingIds);
}

/// Ids that stay on screen in the Unread filter after being read, so a
/// card does not vanish under the user's finger.
 final  Set<String> _stickyIds;
/// Ids that stay on screen in the Unread filter after being read, so a
/// card does not vanish under the user's finger.
@override@JsonKey() Set<String> get stickyIds {
  if (_stickyIds is EqualUnmodifiableSetView) return _stickyIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_stickyIds);
}

@override@JsonKey() final  bool isMarkingAll;
@override final  NoticeEvent? event;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesStateCopyWith<_NoticesState> get copyWith => __$NoticesStateCopyWithImpl<_NoticesState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesState&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId)&&const DeepCollectionEquality().equals(other._pendingIds, _pendingIds)&&const DeepCollectionEquality().equals(other._stickyIds, _stickyIds)&&(identical(other.isMarkingAll, isMarkingAll) || other.isMarkingAll == isMarkingAll)&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),filter,expandedId,const DeepCollectionEquality().hash(_pendingIds),const DeepCollectionEquality().hash(_stickyIds),isMarkingAll,event);

@override
String toString() {
  return 'NoticesState(items: $items, filter: $filter, expandedId: $expandedId, pendingIds: $pendingIds, stickyIds: $stickyIds, isMarkingAll: $isMarkingAll, event: $event)';
}


}

/// @nodoc
abstract mixin class _$NoticesStateCopyWith<$Res> implements $NoticesStateCopyWith<$Res> {
  factory _$NoticesStateCopyWith(_NoticesState value, $Res Function(_NoticesState) _then) = __$NoticesStateCopyWithImpl;
@override @useResult
$Res call({
 List<Notice> items, NoticeFilter filter, String? expandedId, Set<String> pendingIds, Set<String> stickyIds, bool isMarkingAll, NoticeEvent? event
});




}
/// @nodoc
class __$NoticesStateCopyWithImpl<$Res>
    implements _$NoticesStateCopyWith<$Res> {
  __$NoticesStateCopyWithImpl(this._self, this._then);

  final _NoticesState _self;
  final $Res Function(_NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? filter = null,Object? expandedId = freezed,Object? pendingIds = null,Object? stickyIds = null,Object? isMarkingAll = null,Object? event = freezed,}) {
  return _then(_NoticesState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Notice>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,pendingIds: null == pendingIds ? _self._pendingIds : pendingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,stickyIds: null == stickyIds ? _self._stickyIds : stickyIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isMarkingAll: null == isMarkingAll ? _self.isMarkingAll : isMarkingAll // ignore: cast_nullable_to_non_nullable
as bool,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as NoticeEvent?,
  ));
}


}

// dart format on

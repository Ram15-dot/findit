/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:findit_client/src/protocol/greetings/greeting.dart'
    as _io5lubo1;
import 'package:findit_client/src/protocol/lost_found_item.dart' as _i06lfnb3;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Endpoint for creating, listing, updating, and deleting lost & found items.
/// {@category Endpoint}
class EndpointItem extends _isc.EndpointRef {
  EndpointItem(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'item';

  /// Validates and creates a new lost or found item report.
  _ida.Future<_i06lfnb3.LostFoundItem> createItem(
    _i06lfnb3.LostFoundItem item,
  ) => caller.callServerEndpoint<_i06lfnb3.LostFoundItem>(
    'item',
    'createItem',
    {'item': item},
  );

  /// Lists lost & found items ordered newest first with optional filters.
  _ida.Future<List<_i06lfnb3.LostFoundItem>> listItems({
    String? reportType,
    String? status,
    String? searchQuery,
  }) => caller.callServerEndpoint<List<_i06lfnb3.LostFoundItem>>(
    'item',
    'listItems',
    {
      'reportType': reportType,
      'status': status,
      'searchQuery': searchQuery,
    },
  );

  /// Marks an existing item report as recovered with the current UTC time.
  _ida.Future<_i06lfnb3.LostFoundItem> markRecovered(int id) =>
      caller.callServerEndpoint<_i06lfnb3.LostFoundItem>(
        'item',
        'markRecovered',
        {'id': id},
      );

  /// Deletes an item report by [id], returning `true` if deleted or `false` if not found.
  _ida.Future<bool> deleteItem(int id) => caller.callServerEndpoint<bool>(
    'item',
    'deleteItem',
    {'id': id},
  );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_io5lubo1.Greeting> hello(String name) =>
      caller.callServerEndpoint<_io5lubo1.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointItem item = EndpointItem(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'item': item,
    'greeting': greeting,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}

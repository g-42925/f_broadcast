import 'package:hydrated_riverpod/hydrated_riverpod.dart';
import 'package:intl/intl.dart';

// typedef GlobalState = Map<String, Map<String, dynamic>>;

typedef Auth = ({bool loggedIn});

typedef Other = ({
  String uid,
  String name,
  String profilePicture,
  String companyId
});

typedef GlobalState = ({
  Auth auth,
  Other other,
});

final globalStateProvider = StateNotifierProvider<GlobalStateProvider, GlobalState>((ref) {
  return GlobalStateProvider((
    auth: (loggedIn: false),
    other: (uid:'',name:'',profilePicture:'',companyId:''),
  ));
});

class GlobalStateProvider extends HydratedStateNotifier<GlobalState> {
  GlobalStateProvider(super.state);

  login(GlobalState param) {
    state = param;
  }

  @override
  GlobalState? fromJson(Map<String, dynamic> json) {
    final authJson = json['auth'] as Map<String, dynamic>? ?? {};
    final otherJson = json['other'] as Map<String, dynamic>? ?? {};

    return (
      auth: (
        loggedIn: authJson['loggedIn'] as bool? ?? false,
      ),
      other: (
        uid: otherJson['uid'] as String? ?? '',
        name: otherJson['name'] as String? ?? '',
        profilePicture: otherJson['profilePicture'] as String? ?? '',
        companyId: otherJson['companyId'] as String? ?? '',
      ),
    );
  }
  
  @override
  Map<String, dynamic>? toJson(GlobalState state) {
    return {
      'auth': {
        'loggedIn': state.auth.loggedIn, 
      },
      'other': {
        'uid': state.other.uid,
        'name': state.other.name,
        'profilePicture': state.other.profilePicture,
        'companyId': state.other.companyId,
      },
    };
  }
}

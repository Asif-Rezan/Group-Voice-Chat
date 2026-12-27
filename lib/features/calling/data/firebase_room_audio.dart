import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../../core/errors/app_exception.dart';

class VoiceMember {
  const VoiceMember({
    required this.uid,
    required this.name,
    required this.avatar,
    this.seat,
    this.muted = true,
  });
  final String uid, name, avatar;
  final int? seat;
  final bool muted;
}

class VoiceRoomState {
  const VoiceRoomState({
    this.roomId,
    this.members = const [],
    this.locked = const {},
    this.seat,
    this.muted = true,
    this.joining = false,
    this.relayConfigured = false,
    this.connected = 0,
    this.error,
  });
  final String? roomId, error;
  final List<VoiceMember> members;
  final Set<int> locked;
  final int? seat;
  final bool muted, joining, relayConfigured;
  final int connected;
}

final roomAudioProvider = NotifierProvider<RoomAudioController, VoiceRoomState>(
  RoomAudioController.new,
);

class RoomAudioController extends Notifier<VoiceRoomState> {
  late FirebaseRoomAudio audio;
  @override
  VoiceRoomState build() {
    audio = FirebaseRoomAudio((next) {
      if (ref.mounted) state = next;
    });
    ref.onDispose(() => unawaited(audio.close()));
    return const VoiceRoomState();
  }

  Future<void> join(String id) => audio.join(id);
  Future<void> seat(int? index) => audio.selectSeat(index);
  Future<void> mute() => audio.setMuted(!state.muted);
  Future<void> lock(int index) => audio.presence('lock', {'seat': index});
  Future<void> leave() => audio.close();
}

class _Peer {
  _Peer(this.pc, this.signal, this.outgoing, this.other);
  final RTCPeerConnection pc;
  final DocumentReference<Map<String, dynamic>> signal;
  final bool outgoing;
  final String other;
  final subscriptions = <StreamSubscription<dynamic>>[];
  final pending = <RTCIceCandidate>[];
  bool ready = false, closed = false, connected = false;
  Future<void> close() async {
    closed = true;
    await Future.wait(subscriptions.map((s) => s.cancel()));
    await pc.close();
    await pc.dispose();
  }
}

/// Small-room directional audio mesh. Firestore carries signaling only; media
/// goes over WebRTC. Use an SFU instead when scaling to large audiences.
class FirebaseRoomAudio {
  FirebaseRoomAudio(this.notify);
  final void Function(VoiceRoomState) notify;
  final db = FirebaseFirestore.instance, auth = FirebaseAuth.instance;
  final functions = FirebaseFunctions.instanceFor(region: 'asia-south1');
  final peers = <String, _Peer>{};
  final creating = <String>{};
  final subscriptions = <StreamSubscription<dynamic>>[];
  MediaStream? stream;
  Timer? heartbeat;
  String? roomId, error;
  List<VoiceMember> members = [];
  Set<int> locked = {};
  int? seat;
  bool muted = true, joining = false, relayConfigured = false, closing = false;
  int generation = 0, heartbeatFailures = 0;
  Map<String, dynamic> configuration = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
    ],
    'sdpSemantics': 'unified-plan',
  };
  String get uid => auth.currentUser!.uid;
  void emit() => notify(
    VoiceRoomState(
      roomId: roomId,
      members: List.unmodifiable(members),
      locked: Set.unmodifiable(locked),
      seat: seat,
      muted: muted,
      joining: joining,
      relayConfigured: relayConfigured,
      connected: peers.values.where((p) => p.connected).length,
      error: error,
    ),
  );
  Future<void> presence(
    String action, [
    Map<String, dynamic> fields = const {},
  ]) async {
    final id = roomId;
    if (id == null) return;
    try {
      await functions.httpsCallable('roomPresence').call<void>({
        'roomId': id,
        'action': action,
        ...fields,
      });
    } on FirebaseFunctionsException catch (e) {
      throw AppException(e.message ?? 'Room connection failed.');
    }
  }

  Future<void> join(String id) async {
    if (roomId == id && !joining && error == null) return;
    await close();
    closing = false;
    roomId = id;
    joining = true;
    error = null;
    emit();
    final current = ++generation;
    try {
      await presence('join');
      final result = await functions
          .httpsCallable('rtcConfiguration')
          .call<Map<String, dynamic>>({});
      if (current != generation) return;
      configuration = {
        'iceServers': result.data['iceServers'],
        'sdpSemantics': 'unified-plan',
      };
      relayConfigured = result.data['relayConfigured'] == true;
      subscriptions.add(
        db
            .collection('rooms/$id/members')
            .snapshots()
            .listen(
              (snapshot) {
                if (current != generation) return;
                final now = DateTime.now();
                members = snapshot.docs
                    .where((d) {
                      final expiry = d.data()['expiresAt'] as Timestamp?;
                      return expiry != null && expiry.toDate().isAfter(now);
                    })
                    .map((d) {
                      final m = d.data();
                      return VoiceMember(
                        uid: d.id,
                        name: m['name'] as String,
                        avatar: m['avatar'] as String,
                        seat: m['seat'] as int?,
                        muted: m['muted'] as bool? ?? true,
                      );
                    })
                    .toList();
                final me = members.where((m) => m.uid == uid).firstOrNull;
                seat = me?.seat;
                muted = me?.muted ?? true;
                for (final track
                    in stream?.getAudioTracks() ?? <MediaStreamTrack>[]) {
                  track.enabled = seat != null && !muted;
                }
                if (seat == null && stream != null) {
                  unawaited(stopPublishing());
                } else if (stream != null) {
                  unawaited(syncPublishing());
                }
                emit();
              },
              onError: (Object e) {
                error = 'Room updates disconnected. Rejoin to retry.';
                emit();
              },
            ),
      );
      subscriptions.add(
        db
            .doc('rooms/$id')
            .snapshots()
            .listen(
              (doc) {
                if (current != generation) return;
                final seats = doc.data()?['seats'] as List? ?? [];
                locked = {
                  for (var i = 0; i < seats.length; i++)
                    if ((seats[i] as Map)['locked'] == true) i,
                };
                emit();
              },
              onError: (Object e) {
                error = 'Room settings could not be loaded.';
                emit();
              },
            ),
      );
      subscriptions.add(
        db
            .collection('rooms/$id/signals')
            .where('callee', isEqualTo: uid)
            .snapshots()
            .listen(
              (snapshot) {
                if (current != generation) return;
                for (final change in snapshot.docChanges) {
                  final data = change.doc.data();
                  if (data == null) continue;
                  if (change.type == DocumentChangeType.removed ||
                      data['ended'] == true) {
                    unawaited(removePeer(change.doc.id));
                  } else if (!peers.containsKey(change.doc.id) &&
                      !creating.contains(change.doc.id)) {
                    final createdAt = data['createdAt'] as Timestamp?;
                    if (createdAt != null &&
                        DateTime.now()
                                .difference(createdAt.toDate())
                                .inMinutes <
                            3) {
                      unawaited(answer(change.doc.reference, data, current));
                    }
                  }
                }
              },
              onError: (Object e) {
                error = 'Audio signaling disconnected. Rejoin to retry.';
                emit();
              },
            ),
      );
      heartbeat = Timer.periodic(const Duration(seconds: 25), (_) async {
        try {
          await presence('heartbeat');
          heartbeatFailures = 0;
          if (current == generation) {
            error = null;
            emit();
          }
        } catch (_) {
          if (current != generation) return;
          heartbeatFailures++;
          error = 'Connection interrupted. Rejoin if audio does not recover.';
          if (heartbeatFailures >= 3) await stopPublishing();
          emit();
        }
      });
      joining = false;
      emit();
    } catch (_) {
      await close();
      error = 'Could not join voice. Check your connection and try again.';
      emit();
      rethrow;
    }
  }

  Future<void> selectSeat(int? index) async {
    if (roomId == null) throw const AppException('Join the room first.');
    if (index == null) {
      await stopPublishing();
      await presence('seat', {'seat': null});
      seat = null;
      muted = true;
      emit();
      return;
    }
    await presence('seat', {'seat': index});
    try {
      stream ??= await navigator.mediaDevices.getUserMedia({
        'audio': {
          'echoCancellation': true,
          'noiseSuppression': true,
          'autoGainControl': true,
        },
        'video': false,
      });
      for (final track in stream!.getAudioTracks()) {
        track.enabled = false;
      }
      seat = index;
      muted = true;
      await syncPublishing();
      emit();
    } catch (_) {
      await stopPublishing();
      await presence('seat', {'seat': null});
      throw const AppException(
        'Microphone access is needed to take a seat. Enable it in Android settings and try again.',
      );
    }
  }

  Future<void> setMuted(bool value) async {
    if (seat == null || stream == null) {
      throw const AppException('Choose an open seat first.');
    }
    // Disable locally before a mute request; never leave capture audible after a failed request.
    if (value) {
      for (final track in stream!.getAudioTracks()) {
        track.enabled = false;
      }
    }
    await presence('mute', {'muted': value});
    muted = value;
    for (final track in stream!.getAudioTracks()) {
      track.enabled = !value;
    }
    emit();
  }

  Future<void> syncPublishing() async {
    if (stream == null || seat == null || roomId == null || closing) return;
    final active = members.where((m) => m.uid != uid).map((m) => m.uid).toSet();
    for (final peer in peers.values.toList()) {
      if (peer.outgoing && !active.contains(peer.other)) {
        await removePeer(peer.signal.id);
      }
    }
    for (final other in active) {
      if (peers.values.any((p) => p.outgoing && p.other == other) ||
          creating.contains('out:$other')) {
        continue;
      }
      creating.add('out:$other');
      try {
        await offer(other, generation);
      } catch (_) {
        error = 'Could not connect audio to a participant. Rejoin to retry.';
        emit();
      } finally {
        creating.remove('out:$other');
      }
    }
  }

  Future<_Peer> _makePeer(
    DocumentReference<Map<String, dynamic>> ref,
    bool outgoing,
    String other,
    int current,
  ) async {
    final pc = await createPeerConnection(configuration);
    final peer = _Peer(pc, ref, outgoing, other);
    peers[ref.id] = peer;
    pc.onConnectionState = (state) {
      if (current != generation || peer.closed) return;
      peer.connected =
          state == RTCPeerConnectionState.RTCPeerConnectionStateConnected;
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        error = 'Audio connection failed. Rejoin to retry.';
      }
      emit();
    };
    if (!outgoing) _listenCandidates(peer);
    return peer;
  }

  void _listenCandidates(_Peer peer) {
    final side = peer.outgoing ? 'calleeCandidates' : 'callerCandidates';
    final pc = peer.pc;
    peer.subscriptions.add(
      peer.signal
          .collection(side)
          .snapshots()
          .listen(
            (snap) {
              for (final change in snap.docChanges) {
                if (change.type != DocumentChangeType.added) continue;
                final c = change.doc.data();
                if (c == null) continue;
                final candidate = RTCIceCandidate(
                  c['candidate'] as String?,
                  c['sdpMid'] as String?,
                  c['sdpMLineIndex'] as int?,
                );
                if (peer.ready) {
                  unawaited(
                    pc.addCandidate(candidate).catchError((Object e) {}),
                  );
                } else {
                  peer.pending.add(candidate);
                }
              }
            },
            onError: (Object e) {
              error = 'Could not exchange audio connection details.';
              emit();
            },
          ),
    );
  }

  Future<void> offer(String other, int current) async {
    final id = roomId;
    if (id == null || stream == null) return;
    final ref = db.collection('rooms/$id/signals').doc();
    final peer = await _makePeer(ref, true, other, current);
    final candidates = <Map<String, dynamic>>[];
    bool saved = false;
    peer.pc.onIceCandidate = (candidate) {
      if (candidate.candidate == null || peer.closed) return;
      if (!saved) {
        candidates.add(candidate.toMap());
      } else {
        unawaited(
          ref
              .collection('callerCandidates')
              .add(candidate.toMap())
              .then<void>((_) {})
              .catchError((Object e) {
                error = 'Audio candidate upload failed.';
                emit();
              }),
        );
      }
    };
    try {
      for (final track in stream!.getAudioTracks()) {
        await peer.pc.addTrack(track, stream!);
      }
      final offer = await peer.pc.createOffer({
        'offerToReceiveAudio': false,
        'offerToReceiveVideo': false,
      });
      await peer.pc.setLocalDescription(offer);
      if (current != generation || closing) {
        await removePeer(ref.id);
        return;
      }
      await ref.set({
        'caller': uid,
        'callee': other,
        'offer': offer.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'ended': false,
      });
      saved = true;
      _listenCandidates(peer);
      for (final c in candidates) {
        await ref.collection('callerCandidates').add(c);
      }
      peer.subscriptions.add(
        ref.snapshots().listen(
          (snapshot) async {
            if (peer.closed || current != generation) return;
            final data = snapshot.data();
            if (data == null || data['ended'] == true) {
              await removePeer(ref.id);
              return;
            }
            if (!peer.ready && data['answer'] != null) {
              final answer = Map<String, dynamic>.from(data['answer'] as Map);
              await peer.pc.setRemoteDescription(
                RTCSessionDescription(
                  answer['sdp'] as String?,
                  answer['type'] as String?,
                ),
              );
              peer.ready = true;
              for (final candidate in peer.pending) {
                await peer.pc.addCandidate(candidate);
              }
              peer.pending.clear();
            }
          },
          onError: (Object e) {
            error = 'Audio signaling was interrupted.';
            emit();
          },
        ),
      );
    } catch (_) {
      await removePeer(ref.id);
      rethrow;
    }
  }

  Future<void> answer(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, dynamic> data,
    int current,
  ) async {
    creating.add(ref.id);
    try {
      final peer = await _makePeer(
        ref,
        false,
        data['caller'] as String,
        current,
      );
      peer.pc.onIceCandidate = (candidate) {
        if (candidate.candidate != null && !peer.closed) {
          unawaited(
            ref
                .collection('calleeCandidates')
                .add(candidate.toMap())
                .then<void>((_) {})
                .catchError((Object e) {
                  error = 'Audio candidate upload failed.';
                  emit();
                }),
          );
        }
      };
      peer.pc.onTrack = (event) {
        if (current != generation || peer.closed) return;
        for (final track in event.streams.expand((s) => s.getAudioTracks())) {
          track.enabled = true;
        }
      };
      final offer = Map<String, dynamic>.from(data['offer'] as Map);
      await peer.pc.setRemoteDescription(
        RTCSessionDescription(
          offer['sdp'] as String?,
          offer['type'] as String?,
        ),
      );
      peer.ready = true;
      for (final candidate in peer.pending) {
        await peer.pc.addCandidate(candidate);
      }
      peer.pending.clear();
      final answer = await peer.pc.createAnswer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': false,
      });
      await peer.pc.setLocalDescription(answer);
      if (current == generation && !closing) {
        await ref.update({'answer': answer.toMap()});
      } else {
        await removePeer(ref.id);
      }
    } catch (_) {
      await removePeer(ref.id);
      if (current == generation) {
        error = 'Could not receive a participant’s audio.';
        emit();
      }
    } finally {
      creating.remove(ref.id);
    }
  }

  Future<void> removePeer(String id) async {
    final peer = peers.remove(id);
    if (peer == null) return;
    await peer.close();
    if (peer.outgoing) {
      try {
        await peer.signal.update({'ended': true});
      } catch (_) {
        /* Presence expiry also prevents reuse of stale signaling. */
      }
    }
    emit();
  }

  Future<void> stopPublishing() async {
    final old = stream;
    stream = null;
    for (final track in old?.getTracks() ?? <MediaStreamTrack>[]) {
      await track.stop();
    }
    await old?.dispose();
    for (final peer in peers.values.where((p) => p.outgoing).toList()) {
      await removePeer(peer.signal.id);
    }
  }

  Future<void> close() async {
    if (closing) return;
    closing = true;
    generation++;
    heartbeat?.cancel();
    heartbeat = null;
    await Future.wait(subscriptions.map((s) => s.cancel()));
    subscriptions.clear();
    await stopPublishing();
    for (final id in peers.keys.toList()) {
      await removePeer(id);
    }
    if (roomId != null) {
      try {
        await presence('leave');
      } catch (_) {
        /* Server presence expires after 90 seconds. */
      }
    }
    roomId = null;
    seat = null;
    muted = true;
    members = [];
    locked = {};
    joining = false;
    creating.clear();
    emit();
    closing = false;
  }
}

part of 'chat_cubit.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object> get props => [];
}

class ChatInitial extends ChatState {}

class ChatRoomsLoading extends ChatState {}

class ChatRoomsLoaded extends ChatState {
  final List<Result> rooms;
  final bool hasMore;

  const ChatRoomsLoaded({required this.rooms, required this.hasMore});

  @override
  List<Object> get props => [rooms, hasMore];
}

class ChatMessagesLoading extends ChatState {
  final int roomId;

  const ChatMessagesLoading({required this.roomId});

  @override
  List<Object> get props => [roomId];
}

class ChatMessagesLoaded extends ChatState {
  final int roomId;
  final List<MessageResult> messages;
  final bool hasMore;
  final List<Result> rooms;
  final bool hasMoreRooms;

  const ChatMessagesLoaded({
    required this.roomId,
    required this.messages,
    required this.hasMore,
    this.rooms = const [],
    this.hasMoreRooms = false,
  });

  @override
  List<Object> get props => [roomId, messages, hasMore, rooms, hasMoreRooms];
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object> get props => [message];
}

class ChatSocketConnected extends ChatState {}

class ChatSocketDisconnected extends ChatState {}

class ChatPinnedMessagesLoaded extends ChatMessagesLoaded {
  final List<MessageResult> pinnedMessages;

  const ChatPinnedMessagesLoaded({
    required super.roomId,
    required super.messages,
    required super.hasMore,
    required this.pinnedMessages,
    super.rooms,
    super.hasMoreRooms,
  });

  @override
  List<Object> get props => [
    roomId,
    messages,
    hasMore,
    pinnedMessages,
    rooms,
    hasMoreRooms,
  ];
}

class ChatAuthenticationError extends ChatState {
  final String message;

  const ChatAuthenticationError(this.message);

  @override
  List<Object> get props => [message];
}

class ChatRoomGetOrCreateSuccess extends ChatState {
  final Result room;
  final int roomId;

  const ChatRoomGetOrCreateSuccess({required this.room, required this.roomId});

  @override
  List<Object> get props => [room, roomId];
}

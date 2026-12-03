#macro PROTOCOL_VERSION 2
#macro PACKET_BUFFER_SIZE 1024
#macro PACKET_HEADER_SIZE 2

enum PacketType {
	JOIN_REQUEST  = 1,
    JOIN_RESPONSE = 2,
    PLAYER_INPUT  = 3,
    GAME_STATE    = 4,
    DISCONNECT    = 5
}

enum PacketSize {
	JOIN_REQUEST  = 2,
    JOIN_RESPONSE = 4,
    PLAYER_INPUT  = 7,
    GAME_STATE    = 28,
    DISCONNECT    = 2
}

enum MatchStatus {
	WAITING   = 0,
    COUNTDOWN = 1,
    PLAYING   = 2,
    FINISHED  = 3
}

enum JoinResult {
	SUCCESS           = 0,
    SERVER_FULL       = 1,
    MATCH_IN_PROGRESS = 2,
    VERSION_MISMATCH  = 3
}

enum PlayerDirection {
	UP   = -1,
    IDLE = 0,
    DOWN = 1
}

enum HitType {
    NONE        = 0,
    ROOM_TOP    = 1,
    ROOM_BOTTOM = 2,
    PADDLE      = 3
}

function packet_write_header(_buffer, _type) {
    buffer_seek(_buffer, buffer_seek_start, 0);
    
    buffer_write(_buffer, buffer_u8, PROTOCOL_VERSION);
    buffer_write(_buffer, buffer_u8, _type);
}

function packet_read_header(_buffer, _size) {
    if (_size < PACKET_HEADER_SIZE) {
        return undefined;
    }
    
    buffer_seek(_buffer, buffer_seek_start, 0);
    
    var _version = buffer_read(_buffer, buffer_u8);
    var _type = buffer_read(_buffer, buffer_u8);
    
    return {
        version: _version,
        type: _type
    };
}

function sequence_is_newer(_seq, _last_seq) {
    if (_last_seq == -1) {
        return true;
    }
    
    var _diff = (_seq - _last_seq + 4294967296) mod 4294967296;
    return _diff > 0 && _diff < 2147483648;
}
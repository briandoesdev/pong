function encode_join_request(_buffer) {
    packet_write_header(_buffer, PacketType.JOIN_REQUEST);
    
    return buffer_tell(_buffer);
}

function encode_join_response(_buffer, _result, _player) {
    packet_write_header(_buffer, PacketType.JOIN_RESPONSE);
    
    buffer_write(_buffer, buffer_u8, _result);
    buffer_write(_buffer, buffer_u8, _player);
    
    return buffer_tell(_buffer);
}

function encode_player_input(_buffer, _seq, _dir) {
    packet_write_header(_buffer, PacketType.PLAYER_INPUT);
    
    buffer_write(_buffer, buffer_u32, _seq);
    buffer_write(_buffer, buffer_s8, _dir);
    
    return buffer_tell(_buffer);
}

function encode_game_state(_buffer, _state) {
    packet_write_header(_buffer, PacketType.GAME_STATE);
    
    buffer_write(_buffer, buffer_u32, _state.tick);
    buffer_write(_buffer, buffer_u8, _state.status);
    buffer_write(_buffer, buffer_f32, _state.players[0].y);
    buffer_write(_buffer, buffer_f32, _state.players[1].y);
    buffer_write(_buffer, buffer_f32, _state.ball.x);
    buffer_write(_buffer, buffer_f32, _state.ball.y);
    buffer_write(_buffer, buffer_u8, _state.players[0].score);
    buffer_write(_buffer, buffer_u8, _state.players[1].score);
    buffer_write(_buffer, buffer_s8, _state.winner);
    buffer_write(_buffer, buffer_u16, _state.countdown_ticks);
    
    return buffer_tell(_buffer);
}

function encode_disconnect(_buffer) {
    packet_write_header(_buffer, PacketType.DISCONNECT);
    
    return buffer_tell(_buffer);
}